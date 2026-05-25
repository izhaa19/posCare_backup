<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Auth\AuthApiController;
use App\Http\Controllers\AnakController;
use App\Http\Controllers\PengukuranController;
use App\Http\Controllers\ImunisasiController;
use App\Http\Controllers\JadwalController;
use App\Http\Controllers\EdukasiController;
use App\Http\Controllers\VaksinController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\LaporanController;
use App\Http\Controllers\PengaturanController;
use App\Http\Controllers\Lansia\LansiaDashboardController;
use App\Http\Controllers\Lansia\LansiaKunjunganController;
use App\Http\Controllers\Lansia\LansiaLaporanController;
use App\Http\Controllers\Lansia\LansiaJadwalController;
use App\Http\Controllers\Lansia\LansiaEdukasiController;
use App\Http\Controllers\Lansia\LansiaPengaturanController;
use App\Http\Controllers\Api\MobileController;

// Route API untuk aplikasi mobile PosCare

// Route autentikasi publik (tidak butuh token)
Route::prefix('auth')->group(function () {
    Route::post('/login',           [AuthApiController::class, 'login']);
    Route::post('/register',        [AuthApiController::class, 'register']);
    Route::post('/forgot-password', [AuthApiController::class, 'forgotPassword']);
    Route::post('/reset-password',  [AuthApiController::class, 'resetPassword']);
});

// Route yang membutuhkan token Sanctum
Route::middleware('auth:sanctum')->group(function () {

    // Route autentikasi (logout dan cek user)
    Route::post('/auth/logout', [AuthApiController::class, 'logout']);
    Route::get('/auth/me',      [AuthApiController::class, 'me']);

    // Route profil dan akun pengguna
    Route::get('/profile',          [MobileController::class, 'getProfile']);
    Route::post('/profile/update',  [MobileController::class, 'updateProfile']);
    Route::put('/password',         [MobileController::class, 'changePassword']);
    Route::post('/fcm-token',       [MobileController::class, 'saveFcmToken']);

    // Route notifikasi
    Route::get('/notifikasi',             [MobileController::class, 'getNotifikasi']);
    Route::get('/notifikasi/unread',      [MobileController::class, 'unreadCount']);
    Route::post('/notifikasi/mark-read',  [MobileController::class, 'markRead']);

    // Route data standar BB/U WHO untuk grafik KMS
    Route::get('/bbu', [MobileController::class, 'getBbu']);

    // Route edukasi balita, semua role mobile bisa akses
    Route::get('/edukasi',      [EdukasiController::class, 'list']);
    Route::get('/edukasi/{id}', [EdukasiController::class, 'show']);

    // Route jadwal posyandu balita, semua role mobile bisa akses
    Route::get('/jadwal', [JadwalController::class, 'list']);

    // Route modul balita untuk orangtua, orangtua_lansia, dan kader
    Route::middleware('role:orangtua,orangtua_lansia,kader')->group(function () {

        // Data anak
        Route::get('/anak',      [AnakController::class, 'list']);
        Route::get('/anak/{id}', [AnakController::class, 'show']);

        // Edit dan hapus anak (validasi kepemilikan di controller)
        Route::put('/anak/{id}',    [AnakController::class, 'update']);
        Route::delete('/anak/{id}', [AnakController::class, 'destroy']);

        // Pengukuran dan riwayat pertumbuhan
        Route::get('/pengukuran/{anakId}/riwayat', [PengukuranController::class, 'riwayat']);
        Route::post('/pengukuran',                 [PengukuranController::class, 'store']);

        // Vaksin dan imunisasi
        Route::get('/vaksin',          [VaksinController::class, 'list']);
        Route::get('/vaksin/count',    [MobileController::class, 'getVaccinesCount']);
        Route::get('/vaksin/next',     [MobileController::class, 'getNextVaccine']);
        Route::get('/vaksin/history',  [MobileController::class, 'getVaccineHistory']);
    });

    // Route modul lansia untuk wali_lansia, orangtua_lansia, orangtua, dan kader
    Route::middleware('role:wali_lansia,orangtua_lansia,orangtua,kader')->prefix('lansia')->group(function () {

        // Riwayat kunjungan lansia (harus di atas /{id} agar tidak tertimpa)
        Route::get('/{lansiaId}/kunjungan', [LansiaKunjunganController::class, 'riwayat']);

        // Jadwal posyandu lansia
        Route::get('/jadwal', [LansiaJadwalController::class, 'list']);

        // Edukasi lansia
        Route::get('/edukasi',      [LansiaEdukasiController::class, 'list']);
        Route::get('/edukasi/{id}', [LansiaEdukasiController::class, 'show']);

        // Statistik dashboard lansia
        Route::get('/dashboard/stats', [LansiaDashboardController::class, 'stats']);

        // Data lansia (route generik di paling bawah)
        Route::get('/',      [LansiaKunjunganController::class, 'list']);
        Route::get('/{id}',  [LansiaKunjunganController::class, 'show'])->where('id', '[0-9]+');
    });

    // Route khusus kader untuk full CRUD
    Route::middleware('role:kader')->group(function () {

        // Dashboard kader
        Route::get('/dashboard/stats', [DashboardController::class, 'stats']);

        // Anak - registrasi baru oleh kader
        Route::post('/anak/registrasi', [AnakController::class, 'store']);

        // Pengukuran - hapus data
        Route::delete('/pengukuran/{id}', [PengukuranController::class, 'destroy']);

        // Imunisasi - tandai dan undo
        Route::post('/imunisasi/tandai', [ImunisasiController::class, 'tandai']);
        Route::post('/imunisasi/undo',   [ImunisasiController::class, 'undo']);

        // Vaksin - CRUD
        Route::post('/vaksin',       [VaksinController::class, 'store']);
        Route::put('/vaksin/{id}',   [VaksinController::class, 'update']);
        Route::delete('/vaksin/{id}',[VaksinController::class, 'destroy']);

        // Jadwal - CRUD
        Route::post('/jadwal',              [JadwalController::class, 'store']);
        Route::put('/jadwal/{id}',          [JadwalController::class, 'update']);
        Route::delete('/jadwal/{id}',       [JadwalController::class, 'destroy']);
        Route::patch('/jadwal/{id}/status', [JadwalController::class, 'updateStatus']);

        // Edukasi - CRUD
        Route::post('/edukasi',       [EdukasiController::class, 'store']);
        Route::put('/edukasi/{id}',   [EdukasiController::class, 'update']);
        Route::delete('/edukasi/{id}',[EdukasiController::class, 'destroy']);

        // Laporan
        Route::get('/laporan',              [LaporanController::class, 'list']);
        Route::get('/laporan/export-excel', [LaporanController::class, 'exportExcel']);

        // Lansia - CRUD oleh kader
        Route::prefix('lansia')->group(function () {
            Route::post('/kunjungan',       [LansiaKunjunganController::class, 'store']);
            Route::put('/kunjungan/{id}',   [LansiaKunjunganController::class, 'update']);
            Route::delete('/kunjungan/{id}',[LansiaKunjunganController::class, 'destroy']);

            Route::post('/jadwal',              [LansiaJadwalController::class, 'store']);
            Route::put('/jadwal/{id}',          [LansiaJadwalController::class, 'update']);
            Route::delete('/jadwal/{id}',       [LansiaJadwalController::class, 'destroy']);
            Route::patch('/jadwal/{id}/status', [LansiaJadwalController::class, 'updateStatus']);

            Route::post('/edukasi',       [LansiaEdukasiController::class, 'store']);
            Route::put('/edukasi/{id}',   [LansiaEdukasiController::class, 'update']);
            Route::delete('/edukasi/{id}',[LansiaEdukasiController::class, 'destroy']);

            Route::get('/laporan/stats',   [LansiaLaporanController::class, 'stats']);
            Route::get('/laporan/export',  [LansiaLaporanController::class, 'exportExcel']);
        });
    });
});
