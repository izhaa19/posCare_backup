<?php
/**
 * poscare_reminder_jadwal.php
 * Dijalankan otomatis setiap hari jam 08:00 via Cron Job Hostinger.
 * Fungsi: Kirim notifikasi H-1 untuk jadwal posyandu besok.
 *
 * Cara setup Cron Job di Hostinger:
 * hPanel → Advanced → Cron Jobs → Add Cron Job
 * Command: php /home/u137138991/public_html/api/poscare_reminder_jadwal.php
 * Schedule: 0 8 * * * (setiap hari jam 08:00)
 */

// Koneksi DB langsung tanpa session (dijalankan via CLI/cron)
require_once __DIR__ . '/poscare_config.php';

$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
if ($conn->connect_error) {
    error_log("Reminder: Koneksi DB gagal - " . $conn->connect_error);
    exit;
}
$conn->set_charset("utf8mb4");

// Tanggal besok
$besok = date('Y-m-d', strtotime('+1 day'));

// Ambil semua jadwal yang tanggalnya besok dan statusnya aktif/terjadwal
$result = $conn->query(
    "SELECT id, nama_kegiatan, tanggal, waktu_mulai, lokasi 
     FROM jadwal 
     WHERE tanggal = '$besok' 
     AND status NOT IN ('Dibatalkan', 'Selesai')"
);

if (!$result || $result->num_rows === 0) {
    error_log("Reminder: Tidak ada jadwal untuk besok ($besok)");
    $conn->close();
    exit;
}

$jadwalList = [];
while ($row = $result->fetch_assoc()) {
    $jadwalList[] = $row;
}

error_log("Reminder: Ditemukan " . count($jadwalList) . " jadwal untuk besok");

// Setup FCM
$serviceAccountPath = __DIR__ . '/firebase-service-account.json';
if (!file_exists($serviceAccountPath)) {
    error_log("Reminder: File service account tidak ditemukan");
    $conn->close();
    exit;
}

$sa  = json_decode(file_get_contents($serviceAccountPath), true);
$pid = $sa['project_id'];
$now = time();
$h   = rtrim(strtr(base64_encode(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])), '+/', '-_'), '=');
$p   = rtrim(strtr(base64_encode(json_encode([
    'iss'   => $sa['client_email'],
    'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
    'aud'   => 'https://oauth2.googleapis.com/token',
    'iat'   => $now,
    'exp'   => $now + 3600,
])), '+/', '-_'), '=');
$si  = $h . '.' . $p;
openssl_sign($si, $sig, $sa['private_key'], 'SHA256');
$jwt = $si . '.' . rtrim(strtr(base64_encode($sig), '+/', '-_'), '=');

$ch = curl_init('https://oauth2.googleapis.com/token');
curl_setopt_array($ch, [
    CURLOPT_POST           => true,
    CURLOPT_POSTFIELDS     => http_build_query([
        'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion'  => $jwt,
    ]),
    CURLOPT_RETURNTRANSFER => true,
]);
$at = json_decode(curl_exec($ch), true)['access_token'] ?? null;
curl_close($ch);

if (!$at) {
    error_log("Reminder: Gagal mendapatkan access token Firebase");
    $conn->close();
    exit;
}

// Ambil semua FCM token user orangtua
$tokenResult = $conn->query(
    "SELECT fcm_token FROM users WHERE fcm_token IS NOT NULL AND fcm_token != '' AND role = 'orangtua'"
);
$tokens = [];
while ($row = $tokenResult->fetch_assoc()) {
    $tokens[] = $row['fcm_token'];
}

if (empty($tokens)) {
    error_log("Reminder: Tidak ada device terdaftar");
    $conn->close();
    exit;
}

$fcmUrl      = "https://fcm.googleapis.com/v1/projects/$pid/messages:send";
$totalSent   = 0;
$tglFormatted = date('d/m/Y', strtotime($besok));

// Kirim notifikasi untuk setiap jadwal besok
foreach ($jadwalList as $jadwal) {
    $title = '⏰ Pengingat Jadwal Besok!';
    $body  = "{$jadwal['nama_kegiatan']} - $tglFormatted pukul {$jadwal['waktu_mulai']} di {$jadwal['lokasi']}";

    foreach ($tokens as $token) {
        $fd = ['message' => [
            'token'        => $token,
            'notification' => ['title' => $title, 'body' => $body],
            'data'         => ['type' => 'reminder_jadwal'],
            'android'      => ['priority' => 'high'],
        ]];

        $ch = curl_init($fcmUrl);
        curl_setopt_array($ch, [
            CURLOPT_POST           => true,
            CURLOPT_HTTPHEADER     => [
                'Authorization: Bearer ' . $at,
                'Content-Type: application/json',
            ],
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POSTFIELDS     => json_encode($fd),
        ]);
        $response = curl_exec($ch);
        $code     = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($code === 200) $totalSent++;
    }

    // Simpan ke tabel notifikasi
    $judul_esc = $conn->real_escape_string($title);
    $pesan_esc = $conn->real_escape_string($body);
    $conn->query("INSERT INTO notifikasi (judul, pesan, tipe) VALUES ('$judul_esc', '$pesan_esc', 'jadwal')");
}

error_log("Reminder: Berhasil kirim $totalSent notifikasi untuk " . count($jadwalList) . " jadwal");
$conn->close();
?>
