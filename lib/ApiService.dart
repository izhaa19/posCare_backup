import 'package:dio/dio.dart';
import 'network/RetrofitClient.dart';

class ApiService {
  Dio get _dio => RetrofitClient.getInstance().dio;

  // ─── AUTH ────────────────────────────────────────────────────────────────────

  /// Login → dapat Bearer token
  /// POST /api/v1/auth/login
  Future<Response> loginUser(String email, String password) =>
      _dio.post('auth/login', data: {
        'email': email,
        'password': password,
      });

  /// Register akun orangtua baru
  /// POST /api/v1/auth/register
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
        'username': username,
        'email': email,
        'password': password,
        'no_telp': noTelp,
        'nik': nik,
      });

  /// Logout → hapus token di server
  /// POST /api/v1/auth/logout
  Future<Response> logoutUser() => _dio.post('auth/logout');

  /// Cek token masih valid & ambil data user terbaru
  /// GET /api/v1/auth/me
  Future<Response> checkUser() => _dio.get('auth/me');

  /// Request OTP reset password
  /// POST /api/v1/auth/forgot-password
  Future<Response> requestPasswordReset(String email) =>
      _dio.post('auth/forgot-password', data: {'email': email});

  /// Reset password dengan OTP
  /// POST /api/v1/auth/reset-password
  Future<Response> setNewPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) =>
      _dio.post('auth/reset-password', data: {
        'email': email,
        'otp': otp,
        'new_password': newPassword,
      });

  // ─── DASHBOARD ───────────────────────────────────────────────────────────────

  /// Stats dashboard kader
  /// GET /api/v1/dashboard/stats
  Future<Response> getDashboardStats() => _dio.get('dashboard/stats');

  // ─── DATA ANAK ───────────────────────────────────────────────────────────────

  /// List anak (kader: semua, orangtua: anak sendiri)
  /// GET /api/v1/anak/list
  Future<Response> getChildrenByUser() => _dio.get('anak/list');

  /// Detail anak
  /// GET /api/v1/anak/{id}
  Future<Response> getChildDetails(String id) => _dio.get('anak/$id');

  /// Tambah anak baru (kader only)
  /// POST /api/v1/anak/store
  Future<Response> storeChild(Map<String, dynamic> data) =>
      _dio.post('anak/store', data: data);

  /// Update data anak (kader only)
  /// PUT /api/v1/anak/{id}
  Future<Response> updateChild(String id, Map<String, dynamic> data) =>
      _dio.put('anak/$id', data: data);

  /// Hapus anak (kader only)
  /// DELETE /api/v1/anak/{id}
  Future<Response> deleteChild(String id) => _dio.delete('anak/$id');

  // ─── PENGUKURAN ──────────────────────────────────────────────────────────────

  /// Riwayat pengukuran anak
  /// GET /api/v1/pengukuran/anak/{anakId}/list
  Future<Response> getMeasurementHistory(String anakId) =>
      _dio.get('pengukuran/anak/$anakId/list');

  /// Data grafik pertumbuhan
  /// GET /api/v1/pengukuran/anak/{anakId}/grafik-data
  Future<Response> getGrafikData(String anakId) =>
      _dio.get('pengukuran/anak/$anakId/grafik-data');

  /// Simpan pengukuran baru (kader only)
  /// POST /api/v1/pengukuran/store
  Future<Response> saveNewMeasurement({
    required String anakId,
    required String tanggal,
    required double beratBadan,
    required double tinggiBadan,
    required double lingkarKepala,
    required String keterangan,
  }) =>
      _dio.post('pengukuran/store', data: {
        'anak_id': anakId,
        'tanggal_ukur': tanggal,
        'bb_kg': beratBadan,
        'tb_pb_cm': tinggiBadan,
        'lk_cm': lingkarKepala,
        'catatan': keterangan,
      });

  // ─── IMUNISASI ───────────────────────────────────────────────────────────────

  /// List imunisasi anak
  /// GET /api/v1/imunisasi/anak/{anakId}/list
  Future<Response> getVaccineHistory(String anakId) =>
      _dio.get('imunisasi/anak/$anakId/list');

  /// List master vaksin
  /// GET /api/v1/vaksin/list
  Future<Response> getAllVaccines() => _dio.get('vaksin/list');

  /// Tandai imunisasi (kader only)
  /// POST /api/v1/imunisasi/store
  Future<Response> storeImunisasi(Map<String, dynamic> data) =>
      _dio.post('imunisasi/store', data: data);

  // ─── JADWAL ──────────────────────────────────────────────────────────────────

  /// List jadwal posyandu
  /// GET /api/v1/jadwal/list
  Future<Response> getPosyanduSchedule() => _dio.get('jadwal/list');

  /// Detail jadwal
  /// GET /api/v1/jadwal/{id}
  Future<Response> getJadwalDetail(String id) => _dio.get('jadwal/$id');

  // ─── EDUKASI ─────────────────────────────────────────────────────────────────

  /// List artikel edukasi
  /// GET /api/v1/edukasi/list
  Future<Response> getArticleList() => _dio.get('edukasi/list');

  /// Detail artikel edukasi
  /// GET /api/v1/edukasi/{id}
  Future<Response> getArticleDetail(int id) => _dio.get('edukasi/$id');

  // ─── PROFIL ──────────────────────────────────────────────────────────────────

  /// Ambil profil user yang sedang login
  /// GET /api/v1/pengaturan/profile
  Future<Response> getUserProfile() => _dio.get('pengaturan/profile');

  /// Update profil
  /// PUT /api/v1/pengaturan/profile
  Future<Response> updateProfile({
    required String namaLengkap,
    required String username,
    required String email,
    required String noTelp,
    required String nik,
    String? profileImageUrl,
  }) =>
      _dio.put('pengaturan/profile', data: {
        'nama_lengkap': namaLengkap,
        'username': username,
        'email': email,
        'no_telp': noTelp,
        'nik': nik,
        if (profileImageUrl != null) 'profile_image_url': profileImageUrl,
      });

  /// Ganti password
  /// PUT /api/v1/pengaturan/password
  Future<Response> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _dio.put('pengaturan/password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      });

  // ─── FCM TOKEN ───────────────────────────────────────────────────────────────

  /// Simpan FCM token ke server (untuk push notification)
  /// POST /api/v1/pengaturan/upload-avatar (sementara pakai endpoint ini)
  Future<Response> saveFcmToken({
    required int userId,
    required String token,
  }) =>
      _dio.post('pengaturan/fcm-token', data: {
        'user_id': userId,
        'fcm_token': token,
      });

  // ─── LANSIA ──────────────────────────────────────────────────────────────────

  /// Dashboard stats lansia
  /// GET /api/v1/lansia/dashboard/stats
  Future<Response> getLansiaDashboardStats() =>
      _dio.get('lansia/dashboard/stats');

  /// List data lansia
  /// GET /api/v1/lansia/data/list
  Future<Response> getLansiaList() => _dio.get('lansia/data/list');

  /// Detail lansia
  /// GET /api/v1/lansia/data/{id}
  Future<Response> getLansiaDetail(int id) => _dio.get('lansia/data/$id');

  /// Riwayat kunjungan lansia
  /// GET /api/v1/lansia/kunjungan/lansia/{lansiaId}/riwayat
  Future<Response> getKunjunganLansia(int lansiaId) =>
      _dio.get('lansia/kunjungan/lansia/$lansiaId/riwayat');

  /// List jadwal lansia
  /// GET /api/v1/lansia/jadwal/list
  Future<Response> getLansiaJadwal() => _dio.get('lansia/jadwal/list');

  /// List edukasi lansia
  /// GET /api/v1/lansia/edukasi/list
  Future<Response> getLansiaEdukasi() => _dio.get('lansia/edukasi/list');

  /// Detail edukasi lansia
  /// GET /api/v1/lansia/edukasi/{id}
  Future<Response> getLansiaEdukasiDetail(int id) =>
      _dio.get('lansia/edukasi/$id');

  // ─── NOTIFIKASI ────────────────────────────────────────────────────────────

  /// List notifikasi (sementara pakai jadwal list)
  Future<Response> getNotifikasi() => _dio.get('jadwal/list');

  /// Data standar WHO untuk grafik KMS
  Future<Response> getBBUStandardData(String gender, String zScore) =>
      _dio.get('pengukuran/who-standard', queryParameters: {
        'gender': gender,
        'z_score': zScore,
      });

  /// Hitung notifikasi belum dibaca (sementara dummy)
  Future<Response> countUnreadNotifikasi() async {
    return Response(
      requestOptions: RequestOptions(path: ''),
      data: {'success': true, 'unread': 0},
      statusCode: 200,
    );
  }

  /// Tandai semua notifikasi sudah dibaca (sementara dummy)
  Future<Response> markReadNotifikasi() async {
    return Response(
      requestOptions: RequestOptions(path: ''),
      data: {'success': true},
      statusCode: 200,
    );
  }
}
