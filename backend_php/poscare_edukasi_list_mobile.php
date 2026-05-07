<?php
include 'poscare_config.php';

if (!function_exists('response_json')) {
    function response_json($success, $message, $data = null) {
        header('Content-Type: application/json');
        $response = ['success' => $success, 'message' => $message];
        if ($data !== null) { $response['data'] = $data; }
        echo json_encode($response);
        exit;
    }
}

// Default ke 'balita' agar tidak merusak yang sudah ada
$layanan = isset($_GET['layanan']) ? $_GET['layanan'] : 'balita';
if (!in_array($layanan, ['balita', 'lansia'])) {
    $layanan = 'balita';
}

$query = "SELECT id AS id_edukasi, title AS judul, platform, url, thumbnail AS url_gambar, '' AS tanggal_publikasi,
          category, duration AS durasi_konten
          FROM edukasi_content
          WHERE layanan = ?
          ORDER BY id DESC";

$stmt = $conn->prepare($query);
$stmt->bind_param('s', $layanan);
$stmt->execute();
$result = $stmt->get_result();

if ($result) {
    $edukasi_list = [];
    while ($row = $result->fetch_assoc()) {
        $summary = $row['category'];
        if ($row['platform'] == 'youtube' || $row['platform'] == 'tiktok') {
            $summary = "Video | Durasi: " . ($row['durasi_konten'] ?: 'N/A');
        } else if ($row['platform'] == 'article') {
            $summary = "Artikel | Kategori: " . $row['category'];
        }
        $row['konten_singkat'] = $summary;

        if ($row['platform'] == 'youtube' && (empty($row['url_gambar']) || $row['url_gambar'] == $row['url'])) {
            $video_id = '';
            if (strpos($row['url'], 'v=') !== false) {
                parse_str(parse_url($row['url'], PHP_URL_QUERY), $vars);
                $video_id = $vars['v'] ?? '';
            } elseif (strpos($row['url'], 'youtu.be/') !== false) {
                $video_id = trim(parse_url($row['url'], PHP_URL_PATH), '/');
            }
            if ($video_id) {
                $row['url_gambar'] = "https://img.youtube.com/vi/{$video_id}/maxresdefault.jpg";
            } else {
                $row['url_gambar'] = "";
            }
        }
        $edukasi_list[] = $row;
    }
    response_json(true, "Data edukasi berhasil dimuat.", $edukasi_list);
} else {
    response_json(false, "Query gagal: " . $conn->error);
}

$stmt->close();
$conn->close();
?>
