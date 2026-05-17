import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String IS_LOGIN = 'IsLoggedIn';
  static const String KEY_ID = 'id';
  static const String KEY_USERNAME = 'username';
  static const String KEY_LEVEL = 'level';
  static const String KEY_ACTIVE_CHILD_ID = 'active_child_id';
  static const String KEY_NAMA_LENGKAP = 'nama_lengkap';
  static const String KEY_EMAIL = 'email';
  static const String KEY_NO_TELP = 'no_telp';
  static const String KEY_NIK = 'nik';
  static const String KEY_PROFILE_IMAGE_URL = 'profile_image_url';
  static const String KEY_LANSIA_MODE = 'is_lansia_mode';
  static const String KEY_TOKEN = 'sanctum_token'; // Token Sanctum Laravel
  static const String KEY_HAS_BALITA = 'has_balita';
  static const String KEY_HAS_LANSIA = 'has_lansia';
  static const String KEY_DATA_DETECTED = 'data_detected'; // sudah pernah dicek saat login

  static SessionManager? _instance;
  SharedPreferences? _prefs;

  SessionManager._internal();

  static SessionManager getInstance() {
    _instance ??= SessionManager._internal();
    return _instance!;
  }

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) throw Exception('SessionManager not initialized. Call init() first.');
    return _prefs!;
  }

  Future<void> createLoginSession({
    required int id,
    required String namaLengkap,
    required String username,
    required String email,
    required String noTelp,
    required String nik,
    required String profileImageUrl,
    required String level,
  }) async {
    await prefs.setBool(IS_LOGIN, true);
    await prefs.setInt(KEY_ID, id);
    await prefs.setString(KEY_NAMA_LENGKAP, namaLengkap);
    await prefs.setString(KEY_USERNAME, username);
    await prefs.setString(KEY_EMAIL, email);
    await prefs.setString(KEY_NO_TELP, noTelp);
    await prefs.setString(KEY_NIK, nik);
    await prefs.setString(KEY_PROFILE_IMAGE_URL, profileImageUrl);
    await prefs.setString(KEY_LEVEL, level);
  }

  Future<void> setActiveChildId(String? childId) async {
    if (childId == null) {
      await prefs.remove(KEY_ACTIVE_CHILD_ID);
    } else {
      await prefs.setString(KEY_ACTIVE_CHILD_ID, childId);
    }
  }

  Future<void> logoutUser() async {
    await prefs.clear();
  }

  bool isLoggedIn() => prefs.getBool(IS_LOGIN) ?? false;

  int getUserId() => prefs.getInt(KEY_ID) ?? 0;
  String getUsername() => prefs.getString(KEY_USERNAME) ?? '';
  String getNamaLengkap() => prefs.getString(KEY_NAMA_LENGKAP) ?? '';
  String getEmail() => prefs.getString(KEY_EMAIL) ?? '';
  String getNoTelp() => prefs.getString(KEY_NO_TELP) ?? '';
  String getNik() => prefs.getString(KEY_NIK) ?? '';
  String getProfileImageUrl() => prefs.getString(KEY_PROFILE_IMAGE_URL) ?? '';
  String getLevel() => prefs.getString(KEY_LEVEL) ?? '';
  String? getActiveChildId() => prefs.getString(KEY_ACTIVE_CHILD_ID);

  Future<void> saveLansiaMode(bool isLansia) async {
    await prefs.setBool(KEY_LANSIA_MODE, isLansia);
  }

  bool getSavedLansiaMode() => prefs.getBool(KEY_LANSIA_MODE) ?? false;

  // ── Kepemilikan data balita & lansia ──────────────────────────────
  Future<void> saveHasBalita(bool value) async {
    await prefs.setBool(KEY_HAS_BALITA, value);
  }

  Future<void> saveHasLansia(bool value) async {
    await prefs.setBool(KEY_HAS_LANSIA, value);
  }

  bool getHasBalita() => prefs.getBool(KEY_HAS_BALITA) ?? false;
  bool getHasLansia() => prefs.getBool(KEY_HAS_LANSIA) ?? false;

  /// Tandai bahwa deteksi data sudah dilakukan saat login
  Future<void> markDataDetected() async {
    await prefs.setBool(KEY_DATA_DETECTED, true);
  }

  bool isDataDetected() => prefs.getBool(KEY_DATA_DETECTED) ?? false;

  // ── Token Sanctum ──────────────────────────────────────────────────
  Future<void> saveToken(String token) async {
    await prefs.setString(KEY_TOKEN, token);
  }

  String getToken() => prefs.getString(KEY_TOKEN) ?? '';

  Future<void> clearToken() async {
    await prefs.remove(KEY_TOKEN);
  }
}
