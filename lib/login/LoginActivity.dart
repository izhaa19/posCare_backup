import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../utils/NotificationService.dart';
import '../home/HomeActivity.dart';
import 'RegisterActivity.dart';
import 'ResetPasswordActivity.dart';

class LoginActivity extends StatefulWidget {
  const LoginActivity({super.key});
  @override
  State<LoginActivity> createState() => _LoginActivityState();
}

class _LoginActivityState extends State<LoginActivity> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  String? _errorUsername;
  String? _errorPassword;
  final _api = ApiService();
  final _session = SessionManager.getInstance();

  Future<void> _attemptLogin() async {
    final email = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    setState(() {
      _errorUsername = email.isEmpty ? 'Email wajib diisi' : null;
      _errorPassword = password.isEmpty ? 'Katasandi wajib diisi' : null;
    });
    if (email.isEmpty || password.isEmpty) return;
    setState(() => _loading = true);
    try {
      final response = await _api.loginUser(email, password);
      final data = response.data;
      if (data is Map && data['success'] == true) {
        final user = data['data']['user'];
        final token = data['data']['token'];

        if (user['role'].toString().toLowerCase() != 'orangtua' &&
            user['role'].toString().toLowerCase() != 'wali_lansia') {
          _showSnack('Akses Gagal. Aplikasi ini hanya untuk orang tua.');
          return;
        }

        await _session.createLoginSession(
          id: user['id'],
          namaLengkap: user['nama_lengkap'] ?? '',
          username: user['username'] ?? '',
          email: user['email'] ?? '',
          noTelp: user['no_telp'] ?? '',
          nik: user['nik'] ?? '',
          profileImageUrl: user['profile_image_url'] ?? '',
          level: user['role'] ?? '',
          token: token,
        );

        // Simpan FCM token setelah login berhasil
        await NotificationService().saveToken();

        // Deteksi mode lansia
        bool isLansiaMode =
            user['role'].toString().toLowerCase() == 'wali_lansia';
        await _session.saveLansiaMode(isLansiaMode);

        if (!mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HomeActivity()));
      } else {
        final msg = (data['message'] ?? 'Login gagal').toString();
        setState(() => _errorUsername = msg);
      }
    } catch (e) {
      _showSnack('Koneksi gagal. Periksa internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header biru melengkung
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 12)
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset('assets/images/logo.png',
                            fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('PosCare',
                        style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    const Text('Aplikasi Posyandu Digital',
                        style: TextStyle(fontSize: 14, color: Colors.white70)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    const Text('Masuk ke Akun',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0))),
                    const SizedBox(height: 4),
                    const Text('Selamat datang kembali!',
                        style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    _buildField(
                      controller: _usernameCtrl,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      error: _errorUsername,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _passwordCtrl,
                      label: 'Kata Sandi',
                      icon: Icons.lock_outline,
                      error: _errorPassword,
                      obscure: _obscurePassword,
                      toggleObscure: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      onSubmit: (_) => _attemptLogin(),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ResetPasswordActivity())),
                        child: const Text('Lupa Kata Sandi?',
                            style: TextStyle(color: Color(0xFF1565C0))),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _attemptLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 3,
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5))
                            : const Text('Masuk',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Belum punya akun? ',
                            style: TextStyle(color: Colors.grey)),
                        GestureDetector(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterActivity())),
                          child: const Text('Daftar Sekarang',
                              style: TextStyle(
                                  color: Color(0xFF1565C0),
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? error,
    bool obscure = false,
    VoidCallback? toggleObscure,
    Function(String)? onSubmit,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      onSubmitted: onSubmit,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1565C0)),
        errorText: error,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey),
                onPressed: toggleObscure)
            : null,
      ),
    );
  }
}
