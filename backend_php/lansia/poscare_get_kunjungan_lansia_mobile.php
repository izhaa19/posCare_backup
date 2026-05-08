<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config_lansia.php';

$lansia_id = isset($_GET['lansia_id']) ? intval($_GET['lansia_id']) : 0;

if ($lansia_id === 0) {
    echo json_encode(['success' => false, 'message' => 'lansia_id tidak valid']);
    exit;
}

$sql = "SELECT id, lansia_id, tanggal_kunjungan,
               berat_badan, tekanan_darah, status_tensi,
               gula_darah, status_gula,
               kolesterol, status_kolesterol,
               asam_urat, status_asam_urat,
               ada_keluhan, keluhan,
               obat_diberikan, vitamin_diberikan,
               catatan_bidan
        FROM kunjungan_lansia
        WHERE lansia_id = ?
        ORDER BY tanggal_kunjungan DESC";

$stmt = mysqli_prepare($conn, $sql);
mysqli_stmt_bind_param($stmt, 'i', $lansia_id);
mysqli_stmt_execute($stmt);
$result = mysqli_stmt_get_result($stmt);

$data = [];
while ($row = mysqli_fetch_assoc($result)) {
    $row['obat_diberikan']    = json_decode($row['obat_diberikan'] ?? '[]');
    $row['vitamin_diberikan'] = json_decode($row['vitamin_diberikan'] ?? '[]');
    $row['ada_keluhan']       = (int)$row['ada_keluhan'];
    $data[] = $row;
}

mysqli_stmt_close($stmt);
mysqli_close($conn);

echo json_encode(['success' => true, 'data' => $data]);
?>
