<?php
// Konfigurasi database lokal untuk fitur Lansia
// Sesuaikan dengan setting XAMPP kamu
$host     = 'localhost';
$user     = 'root';
$password = '';
$database = 'framework_poscare';

$conn = mysqli_connect($host, $user, $password, $database);

if (!$conn) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Koneksi database gagal: ' . mysqli_connect_error()]);
    exit;
}

mysqli_set_charset($conn, 'utf8mb4');
?>
