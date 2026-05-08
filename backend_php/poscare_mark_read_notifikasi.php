<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config.php';

mysqli_query($conn, "UPDATE notifikasi SET is_read = 1 WHERE is_read = 0");

echo json_encode([
    'success' => true,
    'message' => 'Semua notifikasi ditandai sudah dibaca',
]);

mysqli_close($conn);
?>
