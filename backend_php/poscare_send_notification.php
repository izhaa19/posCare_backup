<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

include 'poscare_config.php';

$serviceAccountPath = __DIR__ . '/firebase-service-account.json';

$title   = isset($_POST['title'])   ? trim($_POST['title'])   : '';
$message = isset($_POST['message']) ? trim($_POST['message']) : '';

if (empty($title) || empty($message)) {
    echo json_encode(['success' => false, 'message' => 'Title dan message wajib diisi']);
    exit;
}

if (!file_exists($serviceAccountPath)) {
    echo json_encode(['success' => false, 'message' => 'File service account tidak ditemukan']);
    exit;
}

function getAccessToken($serviceAccountPath) {
    $serviceAccount = json_decode(file_get_contents($serviceAccountPath), true);
    $now = time();

    $header  = rtrim(strtr(base64_encode(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])), '+/', '-_'), '=');
    $payload = rtrim(strtr(base64_encode(json_encode([
        'iss'   => $serviceAccount['client_email'],
        'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
        'aud'   => 'https://oauth2.googleapis.com/token',
        'iat'   => $now,
        'exp'   => $now + 3600,
    ])), '+/', '-_'), '=');

    $signInput  = $header . '.' . $payload;
    $privateKey = $serviceAccount['private_key'];
    openssl_sign($signInput, $signature, $privateKey, 'SHA256');
    $sig = rtrim(strtr(base64_encode($signature), '+/', '-_'), '=');
    $jwt = $signInput . '.' . $sig;

    $ch = curl_init('https://oauth2.googleapis.com/token');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
        'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion'  => $jwt,
    ]));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $response = json_decode(curl_exec($ch), true);
    curl_close($ch);

    return $response['access_token'] ?? null;
}

$serviceAccount = json_decode(file_get_contents($serviceAccountPath), true);
$projectId      = $serviceAccount['project_id'];
$accessToken    = getAccessToken($serviceAccountPath);

if (!$accessToken) {
    echo json_encode(['success' => false, 'message' => 'Gagal mendapatkan access token dari Firebase']);
    exit;
}

// Ambil semua FCM token
$result = mysqli_query($conn, "SELECT fcm_token FROM users WHERE fcm_token IS NOT NULL AND fcm_token != ''");
$tokens = [];
while ($row = mysqli_fetch_assoc($result)) {
    $tokens[] = $row['fcm_token'];
}

if (empty($tokens)) {
    echo json_encode(['success' => false, 'message' => 'Tidak ada device terdaftar']);
    exit;
}

$successCount = 0;
$failCount    = 0;
$url          = "https://fcm.googleapis.com/v1/projects/$projectId/messages:send";

foreach ($tokens as $token) {
    $data = [
        'message' => [
            'token'        => $token,
            'notification' => ['title' => $title, 'body' => $message],
            'data'         => ['type' => 'jadwal'],
            'android'      => ['priority' => 'high'],
        ],
    ];

    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Authorization: Bearer ' . $accessToken,
        'Content-Type: application/json',
    ]);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    if ($httpCode === 200) $successCount++;
    else $failCount++;
}

echo json_encode([
    'success' => true,
    'message' => "Notifikasi terkirim ke $successCount device, gagal $failCount device",
    'total'   => count($tokens),
]);

mysqli_close($conn);
?>
