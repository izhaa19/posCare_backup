<?php
/**
 * poscare_notify_jadwal.php
 * Dipanggil otomatis saat admin menambah jadwal baru.
 * Include file ini di script tambah jadwal admin.
 */

function sendJadwalNotification($namaKegiatan, $tanggal, $waktuMulai, $lokasi, $conn) {
    $serviceAccountPath = __DIR__ . '/firebase-service-account.json';

    if (!file_exists($serviceAccountPath)) return;

    // Format tanggal untuk notifikasi
    $tgl = date('d/m/Y', strtotime($tanggal));

    $title   = '📅 Jadwal Posyandu Baru';
    $message = "$namaKegiatan pada $tgl pukul $waktuMulai di $lokasi";

    // Ambil access token
    $serviceAccount = json_decode(file_get_contents($serviceAccountPath), true);
    $projectId      = $serviceAccount['project_id'];
    $now            = time();

    $header  = rtrim(strtr(base64_encode(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])), '+/', '-_'), '=');
    $payload = rtrim(strtr(base64_encode(json_encode([
        'iss'   => $serviceAccount['client_email'],
        'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
        'aud'   => 'https://oauth2.googleapis.com/token',
        'iat'   => $now,
        'exp'   => $now + 3600,
    ])), '+/', '-_'), '=');

    $signInput  = $header . '.' . $payload;
    openssl_sign($signInput, $signature, $serviceAccount['private_key'], 'SHA256');
    $jwt = $signInput . '.' . rtrim(strtr(base64_encode($signature), '+/', '-_'), '=');

    $ch = curl_init('https://oauth2.googleapis.com/token');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
        'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion'  => $jwt,
    ]));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $tokenResponse = json_decode(curl_exec($ch), true);
    curl_close($ch);

    $accessToken = $tokenResponse['access_token'] ?? null;
    if (!$accessToken) return;

    // Ambil semua FCM token user
    $result = mysqli_query($conn, "SELECT fcm_token FROM users WHERE fcm_token IS NOT NULL AND fcm_token != '' AND role = 'orangtua'");
    $url    = "https://fcm.googleapis.com/v1/projects/$projectId/messages:send";

    while ($row = mysqli_fetch_assoc($result)) {
        $data = [
            'message' => [
                'token'        => $row['fcm_token'],
                'notification' => ['title' => $title, 'body' => $message],
                'data'         => ['type' => 'jadwal', 'tanggal' => $tanggal],
                'android'      => ['priority' => 'high'],
            ],
        ];

        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, [
            'Authorization: Bearer ' . $accessToken,
            'Content-Type: application/json',
        ]);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
        curl_exec($ch);
        curl_close($ch);
    }
}
?>
