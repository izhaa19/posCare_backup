<?php
/**
 * ============================================
 * API: SAVE/edit JADWAL HARIAN POSYANDU
 * ============================================
 */
header('Content-Type: application/json');
session_start();

if (!isset($_SESSION['loggedIn']) || $_SESSION['loggedIn'] !== true) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Unauthorized - Anda harus login terlebih dahulu']);
    exit;
}

require_once __DIR__ . '/../config.php';

$input = json_decode(file_get_contents('php://input'), true);
error_log("Save jadwal - Received input: " . json_encode($input));

if (!$input) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid JSON input']);
    exit;
}

$required_fields = ['nama_kegiatan', 'tanggal', 'waktu_mulai', 'lokasi'];
foreach ($required_fields as $field) {
    if (!isset($input[$field]) || trim($input[$field]) === '') {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => "Field '$field' wajib diisi"]);
        exit;
    }
}

$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Koneksi database gagal']);
    exit;
}
$conn->set_charset("utf8mb4");

try {
    $id            = isset($input['id']) && !empty($input['id']) ? intval($input['id']) : null;
    $nama_kegiatan = $conn->real_escape_string(trim($input['nama_kegiatan']));
    $tanggal       = $conn->real_escape_string($input['tanggal']);
    $waktu_mulai   = $conn->real_escape_string($input['waktu_mulai']);
    $lokasi        = $conn->real_escape_string(trim($input['lokasi']));
    $status        = isset($input['status']) ? $conn->real_escape_string($input['status']) : 'Aktif';
    $keterangan    = isset($input['keterangan']) ? $conn->real_escape_string(trim($input['keterangan'])) : '';

    if ($status === 'Aktif') {
        $status = 'Terjadwal';
    }

    $tanggal_obj = new DateTime($tanggal);
    $today = new DateTime();
    $today->setTime(0, 0, 0);
    $tanggal_obj->setTime(0, 0, 0);

    if ($tanggal_obj < $today) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => '❌ Tidak boleh hari kemarin/pilih hari ini atau hari selanjutnya.']);
        exit;
    }

    $date_obj = DateTime::createFromFormat('Y-m-d', $tanggal);
    if (!$date_obj || $date_obj->format('Y-m-d') !== $tanggal) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Format tanggal tidak valid (gunakan YYYY-MM-DD)']);
        exit;
    }

    if (!preg_match('/^([0-1][0-9]|2[0-3]):([0-5][0-9])(:[0-5][0-9])?$/', $waktu_mulai)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Format waktu tidak valid (gunakan HH:MM atau HH:MM:SS)']);
        exit;
    }

    $conflict_check_sql = "SELECT id, nama_kegiatan, waktu_mulai, lokasi FROM jadwal WHERE tanggal = '$tanggal' AND lokasi = '$lokasi' AND status != 'Dibatalkan'";
    if ($id) {
        $conflict_check_sql .= " AND id != $id";
    }
    $conflict_result = $conn->query($conflict_check_sql);
    if ($conflict_result && $conflict_result->num_rows > 0) {
        while ($existing = $conflict_result->fetch_assoc()) {
            $existing_time    = strtotime($existing['waktu_mulai']);
            $new_time         = strtotime($waktu_mulai);
            $duration_seconds = 3 * 60 * 60;
            $existing_end     = $existing_time + $duration_seconds;
            $new_end          = $new_time + $duration_seconds;
            $has_time_overlap = (
                ($new_time >= $existing_time && $new_time < $existing_end) ||
                ($new_end > $existing_time && $new_end <= $existing_end) ||
                ($new_time <= $existing_time && $new_end >= $existing_end)
            );
            if ($has_time_overlap) {
                http_response_code(409);
                echo json_encode(['success' => false, 'message' => '❌ KONFLIK JADWAL! Sudah ada jadwal lain di waktu dan lokasi yang sama.']);
                exit;
            }
        }
    }

    $time_parts = explode(':', $waktu_mulai);
    $hour = (int)$time_parts[0];
    if ($hour < 7 || $hour >= 17) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => '⚠️ Waktu tidak realistis! Posyandu beroperasi antara jam 07:00 - 17:00.']);
        exit;
    }

    $columns_check     = $conn->query("SHOW COLUMNS FROM jadwal");
    $available_columns = [];
    while ($col = $columns_check->fetch_assoc()) {
        $available_columns[] = $col['Field'];
    }
    $has_keterangan = in_array('keterangan', $available_columns);
    $has_updated_at = in_array('updated_at', $available_columns);
    $has_created_at = in_array('created_at', $available_columns);

    if ($id) {
        // UPDATE MODE
        $check_result = $conn->query("SELECT id FROM jadwal WHERE id = $id");
        if ($check_result->num_rows === 0) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Jadwal tidak ditemukan']);
            exit;
        }

        $update_parts = [
            "nama_kegiatan = '$nama_kegiatan'",
            "tanggal = '$tanggal'",
            "waktu_mulai = '$waktu_mulai'",
            "lokasi = '$lokasi'",
            "status = '$status'",
        ];
        if ($has_keterangan) $update_parts[] = "keterangan = '$keterangan'";
        if ($has_updated_at) $update_parts[] = "updated_at = NOW()";

        $sql = "UPDATE jadwal SET " . implode(', ', $update_parts) . " WHERE id = $id";
        if ($conn->query($sql)) {

            // ============================================
            // KIRIM NOTIFIKASI FCM - JADWAL DIPERBARUI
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
                    $tgl        = date('d/m/Y', strtotime($tanggal));
                    $notifTitle = '📅 Jadwal Posyandu Diperbarui';
                    $notifBody  = "$nama_kegiatan - $tgl pukul $waktu_mulai di $lokasi";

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
                    $conn->query("INSERT INTO notifikasi (judul, pesan, tipe) VALUES ('$judul_esc', '$pesan_esc', 'jadwal')");
                }
            }
            // ============================================

            echo json_encode(['success' => true, 'message' => 'Jadwal berhasil diperbarui', 'data' => ['id' => $id, 'mode' => 'update']]);
        } else {
            throw new Exception($conn->error);
        }

    } else {
        // CREATE MODE
        $columns = ['nama_kegiatan', 'tanggal', 'waktu_mulai', 'lokasi', 'status'];
        $values  = ["'$nama_kegiatan'", "'$tanggal'", "'$waktu_mulai'", "'$lokasi'", "'$status'"];
        if ($has_keterangan) { $columns[] = 'keterangan'; $values[] = "'$keterangan'"; }
        if ($has_created_at) { $columns[] = 'created_at'; $values[] = 'NOW()'; }
        if ($has_updated_at) { $columns[] = 'updated_at'; $values[] = 'NOW()'; }
        if (in_array('is_posted', $available_columns)) { $columns[] = 'is_posted'; $values[] = '0'; }

        $sql = "INSERT INTO jadwal (" . implode(', ', $columns) . ") VALUES (" . implode(', ', $values) . ")";
        if ($conn->query($sql)) {
            $new_id = $conn->insert_id;

            // ============================================
            // KIRIM NOTIFIKASI FCM KE SEMUA ORANG TUA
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
                    CURLOPT_POST        => true,
                    CURLOPT_POSTFIELDS  => http_build_query(['grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer', 'assertion' => $jwt]),
                    CURLOPT_RETURNTRANSFER => true,
                ]);
                $at = json_decode(curl_exec($ch), true)['access_token'] ?? null;
                curl_close($ch);

                if ($at) {
                    $tgl = date('d/m/Y', strtotime($tanggal));
                    $tr  = $conn->query("SELECT fcm_token FROM users WHERE fcm_token IS NOT NULL AND fcm_token != '' AND role = 'orangtua'");
                    while ($row = $tr->fetch_assoc()) {
                        $fd = ['message' => [
                            'token'        => $row['fcm_token'],
                            'notification' => ['title' => '📅 Jadwal Posyandu Baru!', 'body' => "$nama_kegiatan - $tgl pukul $waktu_mulai di $lokasi"],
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
                    $judul_esc = $conn->real_escape_string("📅 Jadwal Posyandu Baru!");
                    $pesan_esc = $conn->real_escape_string("$nama_kegiatan - $tgl pukul $waktu_mulai di $lokasi");
                    $conn->query("INSERT INTO notifikasi (judul, pesan, tipe) VALUES ('$judul_esc', '$pesan_esc', 'jadwal')");
                }
            }
            // ============================================

            echo json_encode(['success' => true, 'message' => 'Jadwal baru berhasil dibuat', 'data' => ['id' => $new_id, 'mode' => 'create']]);
        } else {
            throw new Exception($conn->error);
        }
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
} finally {
    $conn->close();
}
?>
