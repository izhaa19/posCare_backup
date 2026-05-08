<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config.php';

$result = mysqli_query($conn, "SELECT COUNT(*) as unread FROM notifikasi WHERE is_read = 0");
$row    = mysqli_fetch_assoc($result);

echo json_encode([
    'success' => true,
    'unread'  => (int)($row['unread'] ?? 0),
]);

mysqli_close($conn);
?>
