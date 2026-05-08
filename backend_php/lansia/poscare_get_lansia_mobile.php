<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config_lansia.php';

$user_id = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;

if ($user_id === 0) {
    echo json_encode(['success' => false, 'message' => 'user_id tidak valid']);
    exit;
}

$sql = "SELECT id, nik, nama_lengkap, jenis_kelamin, tanggal_lahir,
               tempat_lahir, alamat, rt_rw, no_hp, nama_wali, hubungan_wali
        FROM lansia
        WHERE created_by = ? AND is_deleted = 0
        ORDER BY nama_lengkap ASC";

$stmt = mysqli_prepare($conn, $sql);
mysqli_stmt_bind_param($stmt, 'i', $user_id);
mysqli_stmt_execute($stmt);
$result = mysqli_stmt_get_result($stmt);

$data = [];
while ($row = mysqli_fetch_assoc($result)) {
    $data[] = $row;
}

mysqli_stmt_close($stmt);
mysqli_close($conn);

echo json_encode(['success' => true, 'data' => $data]);
?>
