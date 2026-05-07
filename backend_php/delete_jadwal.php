<?php
/**
 * API: DELETE JADWAL
 * Endpoint untuk menghapus jadwal (posyandu & imunisasi)
 */
header('Content-Type: application/json');
session_start();

if (!isset($_SESSION['loggedIn']) || $_SESSION['loggedIn'] !== true) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Unauthorized']);
    exit;
}

require_once __DIR__ . '/../config.php';

$input = json_decode(file_get_contents('php://input'), true);
if (!$input || !isset($input['id'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'ID jadwal tidak ditemukan']);
    exit;
}

$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database connection failed']);
    exit;
}
$conn->set_charset("utf8mb4");

$id = intval($input['id']);

try {
    // Ambil data jadwal sebelum dihapus (untuk notifikasi)
    $check_sql = "SELECT id, nama_kegiatan, tanggal, waktu_mulai, lokasi, jenis_kegiatan FROM jadwal WHERE id = $id";
    $result    = $conn->query($check_sql);

    if ($result->num_rows === 0) {
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => 'Jadwal tidak ditemukan']);
        exit;
    }

    $jadwal = $result->fetch_assoc();

    // Hapus jadwal
    $delete_sql = "DELETE FROM jadwal WHERE id = $id";
    if ($conn->query($delete_sql)) {

        // ============================================
        // KIRIM NOTIFIKASI FCM - JADWAL DIHAPUS
        // ============================================
        $serviceAccountPath = __DIR__ . '/../api/firebase-service-account.json';
        if (file_exists($serviceAccountPath)) {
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
                CURLOPT_POSTFIELDS     => http_build_query(['grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer', 'assertion' => $jwt]),
                CURLOPT_RETURNTRANSFER => true,
            ]);
            $at = json_decode(curl_exec($ch), true)['access_token'] ?? null;
            curl_close($ch);

            if ($at) {
                $tgl        = date('d/m/Y', strtotime($jadwal['tanggal']));
                $isImunisasi = strtolower($jadwal['jenis_kegiatan'] ?? '') === 'imunisasi';
                $icon        = $isImunisasi ? '💉' : '📅';
                $notifTitle  = "$icon Jadwal Dibatalkan";
                $notifBody   = "{$jadwal['nama_kegiatan']} - $tgl pukul {$jadwal['waktu_mulai']} di {$jadwal['lokasi']}";

                $tr = $conn->query("SELECT fcm_token FROM users WHERE fcm_token IS NOT NULL AND fcm_token != '' AND role = 'orangtua'");
                while ($row = $tr->fetch_assoc()) {
                    $fd = ['message' => [
                        'token'        => $row['fcm_token'],
                        'notification' => ['title' => $notifTitle, 'body' => $notifBody],
                        'android'      => ['priority' => 'high'],
                    ]];
                    $ch = curl_init("https://fcm.googleapis.com/v1/projects/$pid/messages:send");
                    curl_setopt_array($ch, [
                        CURLOPT_POST           => true,
                        CURLOPT_HTTPHEADER     => ['Authorization: Bearer ' . $at, 'Content-Type: application/json'],
                        CURLOPT_RETURNTRANSFER => true,
                        CURLOPT_POSTFIELDS     => json_encode($fd),
                    ]);
                    curl_exec($ch);
                    curl_close($ch);
                }

                // Simpan ke tabel notifikasi
                $judul_esc = $conn->real_escape_string($notifTitle);
                $pesan_esc = $conn->real_escape_string($notifBody);
                $tipe      = $isImunisasi ? 'imunisasi' : 'jadwal';
                $conn->query("INSERT INTO notifikasi (judul, pesan, tipe) VALUES ('$judul_esc', '$pesan_esc', '$tipe')");
            }
        }
        // ============================================

        echo json_encode([
            'success' => true,
            'message' => 'Jadwal berhasil dihapus',
            'data'    => ['id' => $id],
        ]);
    } else {
        throw new Exception($conn->error);
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
}

$conn->close();
?>
