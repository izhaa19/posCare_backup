class ApiConfig {
  // Base URL production Laravel API
  static const String BASE_URL = 'https://poscare.pbltifnganjuk.com/api/v1/';

  // Auth endpoints
  static const String LOGIN = 'auth/login';
  static const String REGISTER = 'auth/register';
  static const String LOGOUT = 'auth/logout';
  static const String ME = 'auth/me';

  // Forgot password
  static const String FORGOT_PASSWORD = 'auth/forgot-password';
  static const String RESET_PASSWORD = 'auth/reset-password';
}
