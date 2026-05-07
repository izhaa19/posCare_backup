<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config.php';

$result = mysqli_query($conn, "SELECT id, judul, pesan, tipe, created_at FROM notifikasi ORDER BY created_at DESC LIMIT 50");

$data = [];
while ($row = mysqli_fetch_assoc($result)) {
    $data[] = $row;
}

echo json_encode([
    'success' => true,
    'data'    => $data,
]);

mysqli_close($conn);
?>
