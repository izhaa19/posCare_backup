import 'package:dio/dio.dart';
import 'network/RetrofitClient.dart';
import 'utils/SessionManager.dart';

/// ApiService — semua request ke Laravel backend
/// Base URL: https://poscare.pbltifnganjuk.com/api/
/// Token Sanctum dikirim otomatis via RetrofitClient interceptor
class ApiService {
  Dio get _dio => RetrofitClient.getInstance().dio;

  // ─── AUTH (Publik) ────────────────────────────────────────────────────────

  /// Login → POST /api/auth/login
  /// Laravel: AuthApiController@login
  Future<Response> loginUser(String username, String password) =>
      _dio.post('auth/login', data: {
        'email': username, // Laravel pakai email, tapi kita kirim username juga
        'password': password,
      });

  /// Register → POST /api/auth/register
  Future<Response> registerUser({
    required String namaLengkap,
    required String username,
    required String email,
    required String password,
    required String noTelp,
    required String nik,
  }) =>
      _dio.post('auth/register', data: {
        'nama_lengkap': namaLengkap,
        'username':     username,
        'email':        email,
        'password':     password,
        'no_telp':      noTelp,
        'nik':          nik,
      });

  /// Logout → POST /api/auth/logout
  Future<Response> logoutUser() => _dio.post('auth/logout');

  /// Cek user masih valid → GET /api/auth/me
  Future<Response> checkUser(int id) => _dio.get('auth/me');

  /// Verifikasi identitas untuk reset password (NIK + No. Telp) → POST /api/auth/forgot-password
  Future<Response> requestPasswordReset({
    required String nik,
    required String noTelp,
  }) =>
      _dio.post('auth/forgot-password', data: {
        'nik':     nik,
        'no_telp': noTelp,
      });

  /// Reset password setelah verifikasi → POST /api/auth/reset-password
  Future<Response> setNewPassword({
    required int userId,
    required String newPassword,
  }) =>
      _dio.post('auth/reset-password', data: {
        'user_id':      userId,
        'new_password': newPassword,
      });

  // ─── PROFIL ───────────────────────────────────────────────────────────────

  /// Ambil profil user → GET /api/profile
  Future<Response> getUserProfile(int userId) => _dio.get('profile');

  /// Update profil → POST /api/profile/update
  Future<Response> updateProfile({
    required String namaLengkap,
    required String username,
    required String email,
    required String noTelp,
    String? profileImageBase64,
  }) =>
      _dio.post('profile/update', data: {
        'nama_lengkap': namaLengkap,
        'username':     username,
        'email':        email,
        'no_telp':      noTelp,
        if (profileImageBase64 != null) 'profile_image_base64': profileImageBase64,
      });

  /// Ganti password → PUT /api/password
  Future<Response> changePassword({
    required String passwordLama,
    required String passwordBaru,
  }) =>
      _dio.put('password', data: {
        'password_lama': passwordLama,
        'password_baru': passwordBaru,
      });

  // ─── FCM TOKEN ────────────────────────────────────────────────────────────

  /// Simpan FCM token → POST /api/fcm-token
  Future<Response> saveFcmToken({required int userId, required String token}) =>
      _dio.post('fcm-token', data: {'fcm_token': token});

  // ─── NOTIFIKASI ───────────────────────────────────────────────────────────

  /// List notifikasi → GET /api/notifikasi?layanan=semua|balita|lansia
  Future<Response> getNotifikasi({String layanan = 'semua'}) =>
      _dio.get('notifikasi', queryParameters: {'layanan': layanan});

  /// Hitung unread → GET /api/notifikasi/unread
  Future<Response> countUnreadNotifikasi() => _dio.get('notifikasi/unread');

  /// Tandai sudah dibaca → POST /api/notifikasi/mark-read
  Future<Response> markReadNotifikasi({int? id}) =>
      _dio.post('notifikasi/mark-read', data: id != null ? {'id': id} : {});

  // ─── DATA BALITA ──────────────────────────────────────────────────────────

  /// List anak milik user → GET /api/anak
  Future<Response> getChildrenByUser(String userId) => _dio.get('anak');

  /// Detail anak → GET /api/anak/{id}
  Future<Response> getChildDetails(String idBalita, String userId) =>
      _dio.get('anak/$idBalita');

  /// Update nama anak → PUT /api/anak/{id}
  Future<Response> updateChildName(String idBalita, String newName) =>
      _dio.put('anak/$idBalita', data: {'nama_anak': newName});

  /// Hapus anak → DELETE /api/anak/{id}
  Future<Response> deleteChild(String idBalita) =>
      _dio.delete('anak/$idBalita');

  // ─── PENGUKURAN ───────────────────────────────────────────────────────────

  /// Riwayat pengukuran → GET /api/pengukuran/{anakId}/riwayat
  Future<Response> getMeasurementHistory(String idBalita) =>
      _dio.get('pengukuran/$idBalita/riwayat');

  /// Simpan pengukuran baru → POST /api/pengukuran
  Future<Response> saveNewMeasurement({
    required String anakId,
    required String tanggal,
    required double beratBadan,
    required double tinggiBadan,
    required double lingkarKepala,
    required String petugasId,
    required String keterangan,
  }) =>
      _dio.post('pengukuran', data: {
        'anak_id':      anakId,
        'tanggal_ukur': tanggal,
        'bb_kg':        beratBadan,
        'tb_cm':        tinggiBadan,
        'lk_cm':        lingkarKepala,
        'cara_ukur':    'berdiri',
      });

  // ─── DATA BBU WHO ─────────────────────────────────────────────────────────

  /// Data standar BB/U WHO → GET /api/bbu?gender=L&z_score=-2
  Future<Response> getBBUStandardData(String gender, String zScore) =>
      _dio.get('bbu', queryParameters: {'gender': gender, 'z_score': zScore});

  // ─── VAKSIN & IMUNISASI ───────────────────────────────────────────────────

  /// Semua vaksin → GET /api/vaksin
  Future<Response> getAllVaccines() => _dio.get('vaksin');

  /// Total vaksin → GET /api/vaksin/count
  Future<Response> getTotalVaccinesCount() => _dio.get('vaksin/count');

  /// Vaksin berikutnya → GET /api/vaksin/next?id_balita=1
  Future<Response> getNextVaccine(String idBalita) =>
      _dio.get('vaksin/next', queryParameters: {'id_balita': idBalita});

  /// Riwayat imunisasi → GET /api/vaksin/history?id_balita=1
  Future<Response> getVaccineHistory(String idBalita) =>
      _dio.get('vaksin/history', queryParameters: {'id_balita': idBalita});

  // ─── JADWAL ───────────────────────────────────────────────────────────────

  /// List jadwal posyandu → GET /api/jadwal
  Future<Response> getPosyanduSchedule() => _dio.get('jadwal');

  // ─── EDUKASI ──────────────────────────────────────────────────────────────

  /// List edukasi → GET /api/edukasi?layanan=balita
  Future<Response> getArticleList({String layanan = 'balita'}) =>
      _dio.get('edukasi', queryParameters: {'layanan': layanan});

  /// Detail edukasi → GET /api/edukasi/{id}
  Future<Response> getArticleDetail(int idEdukasi) =>
      _dio.get('edukasi/$idEdukasi');

  // ─── LANSIA ───────────────────────────────────────────────────────────────

  /// List lansia milik user → GET /api/lansia
  Future<Response> getLansiaByUser(int userId) => _dio.get('lansia');

  /// Riwayat kunjungan lansia → GET /api/lansia/{id}/kunjungan
  Future<Response> getKunjunganLansia(int lansiaId) =>
      _dio.get('lansia/$lansiaId/kunjungan');

  /// List jadwal lansia → GET /api/lansia/jadwal
  Future<Response> getJadwalLansia() => _dio.get('lansia/jadwal');

  /// Stats dashboard lansia → GET /api/lansia/dashboard/stats
  Future<Response> getLansiaDashboardStats() => _dio.get('lansia/dashboard/stats');

  /// List edukasi lansia → GET /api/lansia/edukasi
  Future<Response> getEdukasiLansia() => _dio.get('lansia/edukasi');
}
