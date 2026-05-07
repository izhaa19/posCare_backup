import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'LoginActivity.dart';

class RegisterActivity extends StatefulWidget {
  const RegisterActivity({super.key});

  @override
  State<RegisterActivity> createState() => _RegisterActivityState();
}

class _RegisterActivityState extends State<RegisterActivity> {
  final _namaCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _notelpCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  String? _errNama, _errNik, _errEmail, _errUsername, _errNotelp, _errPassword;

  final _api = ApiService();

  bool _validateAll() {
    final nama = _namaCtrl.text.trim();
    final nik = _nikCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final notelp = _notelpCtrl.text.trim();
    final password = _passwordCtrl.text;

    setState(() {
      _errNama = nama.isEmpty
          ? 'Nama lengkap wajib diisi'
          : !RegExp(r"^[a-zA-Z\s']{2,50}$").hasMatch(nama)
              ? "Nama hanya boleh berisi huruf, spasi, atau apostrof (')"
              : null;

      _errNik = nik.isEmpty
          ? 'NIK wajib diisi'
          : (nik.length != 16 || !RegExp(r'^\d+$').hasMatch(nik))
              ? 'NIK harus 16 digit angka'
              : null;

      _errEmail = email.isEmpty
          ? 'Email wajib diisi'
          : !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)
              ? 'Format email tidak valid'
              : null;

      _errUsername = username.isEmpty
          ? 'Username wajib diisi'
          : !RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(username)
              ? 'Minimal 4 karakter, hanya huruf/angka/underscore'
              : null;

      _errNotelp = notelp.isEmpty
          ? 'Nomor telepon wajib diisi'
          : !RegExp(r'^08\d{8,11}$').hasMatch(notelp)
              ? 'Format: 08 diikuti 8–11 digit angka'
              : null;

      _errPassword = password.isEmpty
          ? 'Kata sandi wajib diisi'
          : password.length < 8
              ? 'Kata sandi minimal 8 karakter'
              : password.contains(' ')
                  ? 'Kata sandi tidak boleh mengandung spasi'
                  : !password.contains(RegExp(r'[A-Z]'))
                      ? 'Kata sandi harus mengandung huruf besar'
                      : !password.contains(RegExp(r'[a-z]'))
                          ? 'Kata sandi harus mengandung huruf kecil'
                          : !password.contains(RegExp(r'\d'))
                              ? 'Kata sandi harus mengandung angka'
                              : null;
    });

    return _errNama == null &&
        _errNik == null &&
        _errEmail == null &&
        _errUsername == null &&
        _errNotelp == null &&
        _errPassword == null;
  }

  Future<void> _attemptRegister() async {
    if (!_validateAll()) return;

    setState(() => _loading = true);
    try {
      final response = await _api.registerUser(
        namaLengkap: _namaCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        noTelp: _notelpCtrl.text.trim(),
        nik: _nikCtrl.text.trim(),
      );
      final data = response.data;
      if (!mounted) return;
      final message = data['message'] ?? 'Terjadi kesalahan';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      if (data['success'] == true) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginActivity()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Koneksi gagal.')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildField(String label, TextEditingController ctrl, String? error,
      {bool obscure = false,
      VoidCallback? toggleObscure,
      TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: (_) => _validateAll(),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: error,
            suffixIcon: toggleObscure != null
                ? IconButton(
                    icon:
                        Icon(obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: toggleObscure,
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildField('Nama Lengkap', _namaCtrl, _errNama),
            _buildField('NIK', _nikCtrl, _errNik,
                keyboardType: TextInputType.number),
            _buildField('Email', _emailCtrl, _errEmail,
                keyboardType: TextInputType.emailAddress),
            _buildField('Username', _usernameCtrl, _errUsername),
            _buildField('No. Telepon', _notelpCtrl, _errNotelp,
                keyboardType: TextInputType.phone),
            _buildField('Kata Sandi', _passwordCtrl, _errPassword,
                obscure: _obscurePassword,
                toggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword)),
            ElevatedButton(
              onPressed: _loading ? null : _attemptRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Daftar',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
