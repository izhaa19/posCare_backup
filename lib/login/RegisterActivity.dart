import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import '../ApiService.dart';
import 'LoginActivity.dart';
import 'GenericResponse.dart';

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

  @override
  void initState() {
    super.initState();
    // Reset error NIK dari API saat user mengetik ulang
    _nikCtrl.addListener(() {
      if (_errNik != null) {
        setState(() => _errNik = null);
      }
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nikCtrl.dispose();
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    _notelpCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _validateAll() {
    final nama = _namaCtrl.text.trim();
    final nik = _nikCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final notelp = _notelpCtrl.text.trim();
    final password = _passwordCtrl.text;

    setState(() {
      // Hanya update error format lokal, jangan timpa error API (kecuali field kosong)
      _errNama = nama.isEmpty
          ? 'Nama lengkap wajib diisi'
          : !RegExp(r"^[a-zA-Z\s']{2,50}$").hasMatch(nama)
              ? "Nama hanya boleh berisi huruf, spasi, atau apostrof (')"
              : null;

      // NIK: hanya validasi format lokal, error API (_errNik dari server) 
      // sudah di-reset via onChanged di _buildField
      if (_errNik == null || nik.isEmpty || nik.length != 16) {
        _errNik = nik.isEmpty
            ? 'NIK wajib diisi'
            : (nik.length != 16 || !RegExp(r'^\d+$').hasMatch(nik))
                ? 'NIK harus 16 digit angka'
                : null;
      }

      _errEmail = email.isEmpty
          ? 'Email wajib diisi'
          : !RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,4}$').hasMatch(email)
              ? 'Format email tidak valid — contoh: nama@gmail.com'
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

  // Helper: tampilkan snackbar biru (untuk sukses maupun error)
  void _showSnackbar(String message, {IconData icon = Icons.info_outline}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ]),
        backgroundColor: const Color(0xFF1565C0),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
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

      // Pastikan response.data adalah Map sebelum parse
      final rawData = response.data;
      if (rawData == null) {
        _showSnackbar('Tidak ada respons dari server. Coba lagi.');
        return;
      }

      final Map<String, dynamic> jsonData = rawData is Map<String, dynamic>
          ? rawData
          : Map<String, dynamic>.from(rawData as Map);

      final body = GenericResponse.fromJson(jsonData);
      if (!mounted) return;
      if (body.success) {
        // Tampilkan pesan sukses
        _showSnackbar('Registrasi berhasil! Silakan masuk dengan akun Anda.', icon: Icons.check_circle_outline);
        // Redirect ke Login dengan username sudah ter-prefill
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LoginActivity(prefillUsername: _usernameCtrl.text.trim()),
          ),
        );
      } else {
        final msg = body.message.toLowerCase();
        // Jika error terkait NIK, tampilkan di field NIK
        if (msg.contains('nik') || msg.contains('belum terdaftar') || msg.contains('posyandu') || msg.contains('kader')) {
          setState(() => _errNik = body.message);
        } else {
          _showSnackbar(body.message);
        }
      }
    } on DioException catch (e) {
      // Tangkap error validasi Laravel (422) dan error lainnya
      final data = e.response?.data;
      String pesan = 'Terjadi kesalahan. Silakan coba lagi.';

      if (data is Map) {
        // Ambil pesan pertama dari field 'errors' (validasi Laravel)
        if (data['errors'] is Map) {
          final errors = data['errors'] as Map;
          if (errors.isNotEmpty) {
            final firstField = errors.values.first;
            if (firstField is List && firstField.isNotEmpty) {
              pesan = firstField.first.toString();
            } else {
              pesan = firstField.toString();
            }
          }
        } else if (data['message'] != null) {
          pesan = data['message'].toString();
        }
      }

      if (mounted) _showSnackbar(pesan);
    } catch (e) {
      _showSnackbar('Koneksi gagal. Periksa koneksi internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildField(String label, TextEditingController ctrl, String? error,
      {bool obscure = false, VoidCallback? toggleObscure, TextInputType? keyboardType, IconData? icon,
       int? maxLength, List<TextInputFormatter>? inputFormatters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: ctrl,
            obscureText: obscure,
            keyboardType: keyboardType,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            onChanged: (_) => _validateAll(),
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF1565C0)) : null,
              counterText: '',
              // Tidak pakai errorText agar tidak terpotong
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: error != null
                    ? const BorderSide(color: Colors.red, width: 1.5)
                    : const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: error != null
                    ? const BorderSide(color: Colors.red, width: 2)
                    : const BorderSide(color: Color(0xFF1565C0), width: 2),
              ),
              suffixIcon: toggleObscure != null
                  ? IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: toggleObscure)
                  : null,
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
              child: Text(
                error,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                children: [
                  _buildField('Nama Lengkap', _namaCtrl, _errNama, icon: Icons.person_outline),
                  _buildField('NIK (16 digit)', _nikCtrl, _errNik,
                      keyboardType: TextInputType.number,
                      icon: Icons.credit_card,
                      maxLength: 16,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]),
                  _buildField('Email', _emailCtrl, _errEmail, keyboardType: TextInputType.emailAddress, icon: Icons.email_outlined),
                  _buildField('Username', _usernameCtrl, _errUsername, icon: Icons.alternate_email),
                  _buildField('No. Telepon', _notelpCtrl, _errNotelp,
                      keyboardType: TextInputType.phone,
                      icon: Icons.phone_outlined,
                      maxLength: 13,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)]),
                  _buildField('Kata Sandi', _passwordCtrl, _errPassword,
                      obscure: _obscurePassword,
                      toggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icons.lock_outline),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _attemptRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 3,
                ),
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : const Text('Daftar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Sudah punya akun? Masuk', style: TextStyle(color: Color(0xFF1565C0))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
