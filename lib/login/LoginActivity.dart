import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../network/RetrofitClient.dart';
import '../utils/SessionManager.dart';
import '../utils/NotificationService.dart';
import '../home/HomeActivity.dart';
import 'RegisterActivity.dart';
import 'ResetPasswordActivity.dart';
import 'UserResponse.dart';

class LoginActivity extends StatefulWidget {
  final String? prefillUsername;
  const LoginActivity({super.key, this.prefillUsername});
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

  @override
  void initState() {
    super.initState();
    // Prefill username jika datang dari halaman register
    if (widget.prefillUsername != null && widget.prefillUsername!.isNotEmpty) {
      _usernameCtrl.text = widget.prefillUsername!;
    }
  }

  Future<void> _attemptLogin() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    setState(() {
      _errorUsername = username.isEmpty ? 'Username wajib diisi' : null;
      _errorPassword = password.isEmpty ? 'Katasandi wajib diisi' : null;
    });
    if (username.isEmpty || password.isEmpty) return;
    setState(() => _loading = true);
    try {
      final response = await _api.loginUser(username, password);
      final body = UserResponse.fromJson(response.data);
      if (body.success && body.user != null) {
        final user = body.user!;
        if (!['orangtua', 'wali_lansia', 'orangtua_lansia'].contains(user.role.toLowerCase())) {
          _showSnack('Akses Gagal. Aplikasi ini hanya untuk orang tua / pendamping lansia.');
          return;
        }

        // Simpan token Sanctum terlebih dahulu
        await _session.saveToken(body.token ?? '');

        // Reset Dio agar token langsung aktif di request berikutnya
        RetrofitClient.reset();

        await _session.createLoginSession(
          id: user.id, namaLengkap: user.namaLengkap, username: user.username,
          email: user.email, noTelp: user.noTelp, nik: user.nik,
          profileImageUrl: user.profileImageUrl, level: user.role,
        );
        // Simpan FCM token setelah login berhasil
        await NotificationService().saveToken();

        // Deteksi kepemilikan data balita & lansia secara paralel
        bool hasBalita = false;
        bool hasLansia = false;
        try {
          final results = await Future.wait([
            _api.getChildrenByUser(user.id.toString()).catchError((_) => null),
            _api.getLansiaByUser(user.id).catchError((_) => null),
          ]);

          final balitaData = results[0]?.data;
          if (balitaData is Map && balitaData['success'] == true) {
            final list = balitaData['data'] as List?;
            if (list != null && list.isNotEmpty) hasBalita = true;
          }

          final lansiaData = results[1]?.data;
          if (lansiaData is Map && lansiaData['success'] == true) {
            final list = lansiaData['data'] as List?;
            if (list != null && list.isNotEmpty) hasLansia = true;
          }
        } catch (_) {}

        // wali_lansia selalu punya lansia
        if (user.role.toLowerCase() == 'wali_lansia') hasLansia = true;

        await _session.saveHasBalita(hasBalita);
        await _session.saveHasLansia(hasLansia);
        await _session.markDataDetected();

        // Mode awal: lansia jika hanya punya lansia, balita untuk yang lain
        final isLansiaMode = hasLansia && !hasBalita;
        await _session.saveLansiaMode(isLansiaMode);

        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeActivity()));
      } else {
        final msg = body.message.toLowerCase();
        setState(() {
          if (msg.contains('username') || msg.contains('email')) _errorUsername = body.message;
          else if (msg.contains('password')) _errorPassword = body.message;
          else _errorUsername = body.message;
        });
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
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 12)],
                      ),
                      child: ClipOval(
                        child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('posCare', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    const Text('Aplikasi Posyandu Digital', style: TextStyle(fontSize: 14, color: Colors.white70)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    // Banner info jika datang dari register
                    if (widget.prefillUsername != null && widget.prefillUsername!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF1565C0).withValues(alpha: 0.3)),
                        ),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_outline, color: Color(0xFF1565C0), size: 16),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Akun berhasil dibuat. Masukkan kata sandi untuk melanjutkan.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF1565C0), fontWeight: FontWeight.w500),
                            ),
                          ),
                        ]),
                      ),
                    const Text('Masuk ke Akun', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
                    const SizedBox(height: 4),
                    const Text('Selamat datang kembali!', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    _buildField(
                      controller: _usernameCtrl,
                      label: 'Username',
                      icon: Icons.person_outline,
                      error: _errorUsername,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _passwordCtrl,
                      label: 'Kata Sandi',
                      icon: Icons.lock_outline,
                      error: _errorPassword,
                      obscure: _obscurePassword,
                      toggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                      onSubmit: (_) => _attemptLogin(),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResetPasswordActivity())),
                        child: const Text('Lupa Kata Sandi?', style: TextStyle(color: Color(0xFF1565C0))),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _attemptLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 3,
                        ),
                        child: _loading
                            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Belum punya akun? ', style: TextStyle(color: Colors.grey)),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterActivity())),
                          child: const Text('Daftar Sekarang', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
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
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        suffixIcon: toggleObscure != null
            ? IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: toggleObscure)
            : null,
      ),
    );
  }
}
