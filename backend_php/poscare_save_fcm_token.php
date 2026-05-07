<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config.php';

$user_id   = isset($_POST['user_id'])   ? intval($_POST['user_id'])     : 0;
$fcm_token = isset($_POST['fcm_token']) ? trim($_POST['fcm_token'])     : '';

if ($user_id === 0 || empty($fcm_token)) {
    echo json_encode(['success' => false, 'message' => 'Parameter tidak lengkap']);
    exit;
}

$sql  = "UPDATE users SET fcm_token = '$fcm_token' WHERE id = $user_id";
$result = mysqli_query($conn, $sql);

if ($result) {
    echo json_encode(['success' => true, 'message' => 'FCM token berhasil disimpan']);
} else {
    echo json_encode(['success' => false, 'message' => 'Gagal menyimpan token: ' . mysqli_error($conn)]);
}

mysqli_close($conn);
?>
