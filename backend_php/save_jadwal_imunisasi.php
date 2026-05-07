<?php
// ============================================
// BACKEND - Simpan Jadwal Imunisasi (Buat & Edit)
// ============================================
session_start();
header('Content-Type: application/json; charset=utf-8');
error_reporting(E_ALL);
ini_set('display_errors', 0);
ini_set('log_errors', 1);
ini_set('error_log', __DIR__ . '/../error_log.txt');

if (!isset($_SESSION['loggedIn']) || $_SESSION['loggedIn'] !== true) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Silakan login terlebih dahulu']);
    exit;
}

require_once __DIR__ . '/../config.php';

try {
    $conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
    if ($conn->connect_error) {
        throw new Exception('Koneksi database gagal: ' . $conn->connect_error);
    }
    $conn->set_charset("utf8mb4");

    $rawInput = file_get_contents('php://input');
    $input    = json_decode($rawInput, true);
    if (json_last_error() !== JSON_ERROR_NONE) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Format JSON tidak valid: ' . json_last_error_msg()]);
        exit;
    }

    error_log("Data diterima: " . print_r($input, true));

    $id             = isset($input['id']) ? intval($input['id']) : 0;
    $tanggal        = $input['tanggal'] ?? '';
    $waktu          = $input['waktu'] ?? '';
    $jenis_vaksin_id = isset($input['jenis_vaksin_id']) ? intval($input['jenis_vaksin_id']) : 0;
    $lokasi         = isset($input['lokasi']) ? trim($input['lokasi']) : '';
    $keterangan     = isset($input['keterangan']) ? trim($input['keterangan']) : '';
    $isUpdate       = ($id > 0);

    if (empty($tanggal)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Tanggal tidak boleh kosong']);
        exit;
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

    if (empty($waktu)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Waktu tidak boleh kosong']);
        exit;
    }

    if (empty($jenis_vaksin_id) || $jenis_vaksin_id == 0) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Jenis imunisasi harus dipilih']);
        exit;
    }

    if (empty($lokasi)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Lokasi tidak boleh kosong']);
        exit;
    }

    $time_parts = explode(':', $waktu);
    $hour = (int)$time_parts[0];
    if ($hour < 8 || $hour >= 16) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Waktu tidak realistis! Layanan imunisasi beroperasi jam 08:00 - 16:00.']);
        exit;
    }

    if ($isUpdate) {
        $check_stmt = $conn->prepare("SELECT id FROM jadwal WHERE id = ? AND jenis_kegiatan = 'Imunisasi'");
        $check_stmt->bind_param("i", $id);
        $check_stmt->execute();
        if ($check_stmt->get_result()->num_rows == 0) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Jadwal imunisasi tidak ditemukan']);
            exit;
        }
    }

    $vaksin_stmt = $conn->prepare("SELECT * FROM master_vaksin WHERE id = ?");
    if (!$vaksin_stmt) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error database: ' . $conn->error]);
        exit;
    }
    $vaksin_stmt->bind_param("i", $jenis_vaksin_id);
    $vaksin_stmt->execute();
    $vaksin_result = $vaksin_stmt->get_result();
    $nama_vaksin   = '';
    if ($vaksin_result->num_rows > 0) {
        $vaksin_row  = $vaksin_result->fetch_assoc();
        $nama_vaksin = $vaksin_row['nama_vaksin'] ?? $vaksin_row['nama'] ?? $vaksin_row['jenis_vaksin'] ?? reset($vaksin_row);
        $nama_vaksin = trim($nama_vaksin);
    } else {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Jenis vaksin tidak ditemukan di database']);
        exit;
    }

    $conflict_sql = "SELECT id, nama_kegiatan, waktu_mulai, lokasi FROM jadwal WHERE tanggal = ? AND lokasi = ? AND jenis_kegiatan = 'Imunisasi' AND status != 'Dibatalkan'";
    if ($isUpdate) $conflict_sql .= " AND id != ?";
    $conflict_stmt = $conn->prepare($conflict_sql);
    if ($isUpdate) {
        $conflict_stmt->bind_param("ssi", $tanggal, $lokasi, $id);
    } else {
        $conflict_stmt->bind_param("ss", $tanggal, $lokasi);
    }
    $conflict_stmt->execute();
    $conflict_result = $conflict_stmt->get_result();
    if ($conflict_result->num_rows > 0) {
        $waktu_mulai_formatted = $waktu . ':00';
        $new_time = strtotime($waktu_mulai_formatted);
        while ($existing = $conflict_result->fetch_assoc()) {
            $existing_time    = strtotime($existing['waktu_mulai']);
            $duration_seconds = 1 * 60 * 60;
            $existing_end     = $existing_time + $duration_seconds;
            $new_end          = $new_time + $duration_seconds;
            $has_time_overlap = (
                ($new_time >= $existing_time && $new_time < $existing_end) ||
                ($new_end > $existing_time && $new_end <= $existing_end) ||
                ($new_time <= $existing_time && $new_end >= $existing_end)
            );
            if ($has_time_overlap) {
                http_response_code(409);
                echo json_encode(['success' => false, 'message' => 'KONFLIK JADWAL! Sudah ada jadwal lain di waktu dan lokasi yang sama.']);
                exit;
            }
        }
    }

    if (empty($nama_vaksin)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Nama vaksin kosong']);
        exit;
    }

    $userId        = $_SESSION['userId'] ?? 1;
    $nama_kegiatan = "Imunisasi " . $nama_vaksin;
    $jenis_kegiatan = 'Imunisasi';
    $waktu_mulai   = $waktu;

    $conn->begin_transaction();

    try {
        if ($isUpdate) {
            $update_query = "UPDATE jadwal SET nama_kegiatan = ?, jenis_kegiatan = ?, tanggal = ?, waktu_mulai = ?, lokasi = ?, keterangan = ? WHERE id = ?";
            $stmt = $conn->prepare($update_query);
            if (!$stmt) throw new Exception('Gagal menyiapkan query UPDATE: ' . $conn->error);
            $stmt->bind_param("ssssssi", $nama_kegiatan, $jenis_kegiatan, $tanggal, $waktu_mulai, $lokasi, $keterangan, $id);
            if (!$stmt->execute()) throw new Exception('Gagal menjalankan UPDATE: ' . $stmt->error);
            $resultId       = $id;
            $successMessage = 'Jadwal imunisasi berhasil diperbarui!';

        } else {
            $status        = 'Terjadwal';
            $insert_query  = "INSERT INTO jadwal (nama_kegiatan, jenis_kegiatan, tanggal, waktu_mulai, lokasi, keterangan, status, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            $stmt = $conn->prepare($insert_query);
            if (!$stmt) throw new Exception('Gagal menyiapkan query INSERT: ' . $conn->error);
            $stmt->bind_param("sssssssi", $nama_kegiatan, $jenis_kegiatan, $tanggal, $waktu_mulai, $lokasi, $keterangan, $status, $userId);
            if (!$stmt->execute()) throw new Exception('Gagal menjalankan INSERT: ' . $stmt->error);
            $resultId       = $conn->insert_id;
            $successMessage = 'Jadwal imunisasi berhasil dibuat!';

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
                    CURLOPT_POST           => true,
                    CURLOPT_POSTFIELDS     => http_build_query(['grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer', 'assertion' => $jwt]),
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
                            'notification' => ['title' => '💉 Jadwal Imunisasi Baru!', 'body' => "$nama_kegiatan - $tgl pukul $waktu_mulai di $lokasi"],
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
                    $judul_esc = $conn->real_escape_string("💉 Jadwal Imunisasi Baru!");
                    $pesan_esc = $conn->real_escape_string("$nama_kegiatan - $tgl pukul $waktu_mulai di $lokasi");
                    $conn->query("INSERT INTO notifikasi (judul, pesan, tipe) VALUES ('$judul_esc', '$pesan_esc', 'imunisasi')");
                }
            }
            // ============================================
        }

        $conn->commit();

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'message' => $successMessage,
            'data'    => [
                'id'            => $resultId,
                'nama_kegiatan' => $nama_kegiatan,
                'tanggal'       => $tanggal,
                'waktu'         => $waktu_mulai,
                'lokasi'        => $lokasi,
                'keterangan'    => $keterangan,
                'jenis_vaksin'  => $nama_vaksin,
                'mode'          => $isUpdate ? 'update' : 'create',
            ],
        ]);

    } catch (Exception $e) {
        $conn->rollback();
        throw $e;
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Terjadi kesalahan: ' . $e->getMessage()]);
} finally {
    if (isset($conn)) $conn->close();
}
exit;
?>
