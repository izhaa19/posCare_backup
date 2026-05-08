import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'LoginActivity.dart';

class SetNewPasswordActivity extends StatefulWidget {
  final String email;       // Email user untuk reset password
  final bool isLansiaMode;
  const SetNewPasswordActivity({
    super.key,
    required this.email,
    this.isLansiaMode = false,
  });

  @override
  State<SetNewPasswordActivity> createState() => _SetNewPasswordActivityState();
}

class _SetNewPasswordActivityState extends State<SetNewPasswordActivity> {
  final _otpCtrl      = TextEditingController();
  final _newPassCtrl  = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _obscureNew     = true;
  bool _obscureConfirm = true;
  bool _loading        = false;
  String? _errOtp, _errNew, _errConfirm;

  final _api = ApiService();

  bool _validateAll() {
    final otp     = _otpCtrl.text.trim();
    final pass    = _newPassCtrl.text;
    final confirm = _confirmCtrl.text;

    setState(() {
      _errOtp = otp.isEmpty
          ? 'Kode OTP wajib diisi'
          : otp.length != 6
              ? 'Kode OTP harus 6 digit'
              : null;

      _errNew = pass.isEmpty
          ? 'Password tidak boleh kosong'
          : pass.length < 6
              ? 'Password minimal 6 karakter'
              : null;

      _errConfirm = confirm.isEmpty
          ? 'Konfirmasi password tidak boleh kosong'
          : confirm != pass
              ? 'Password tidak cocok'
              : null;
    });

    return _errOtp == null && _errNew == null && _errConfirm == null;
  }

  Future<void> _ubahPassword() async {
    if (!_validateAll()) return;

    setState(() => _loading = true);
    try {
      final response = await _api.setNewPassword(
        email:       widget.email,
        otp:         _otpCtrl.text.trim(),
        newPassword: _newPassCtrl.text.trim(),
      );
      final data    = response.data;
      final success = data['success'] ?? false;
      final message = data['message'] ?? '';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

      if (success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginActivity()),
          (route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal terhubung ke server.')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = widget.isLansiaMode
        ? const Color(0xFF10B981)
        : const Color(0xFF1976D2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Kata Sandi Baru'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Kode OTP telah dikirim ke ${widget.email}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            // Input OTP
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onChanged: (_) => setState(() => _errOtp = null),
              decoration: InputDecoration(
                labelText: 'Kode OTP (6 digit)',
                prefixIcon: const Icon(Icons.lock_clock_outlined),
                border: const OutlineInputBorder(),
                errorText: _errOtp,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            // Password baru
            TextField(
              controller: _newPassCtrl,
              obscureText: _obscureNew,
              onChanged: (_) => setState(() => _errNew = null),
              decoration: InputDecoration(
                labelText: 'Kata Sandi Baru',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                errorText: _errNew,
                suffixIcon: IconButton(
                  icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Konfirmasi password
            TextField(
              controller: _confirmCtrl,
              obscureText: _obscureConfirm,
              onChanged: (_) => setState(() => _errConfirm = null),
              decoration: InputDecoration(
                labelText: 'Konfirmasi Kata Sandi',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                errorText: _errConfirm,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _ubahPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Ganti Kata Sandi',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
