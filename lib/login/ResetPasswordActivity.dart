import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'SetNewPasswordActivity.dart';

class ResetPasswordActivity extends StatefulWidget {
  final bool isLansiaMode;
  const ResetPasswordActivity({super.key, this.isLansiaMode = false});

  @override
  State<ResetPasswordActivity> createState() => _ResetPasswordActivityState();
}

class _ResetPasswordActivityState extends State<ResetPasswordActivity> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  final _api = ApiService();

  Future<void> _kirimOtp() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Email wajib diisi');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _error = 'Format email tidak valid');
      return;
    }

    setState(() { _loading = true; _error = null; });
    try {
      final response = await _api.requestPasswordReset(email);
      final data = response.data;
      if (!mounted) return;

      final success = data['success'] ?? false;
      final message = data['message'] ?? '';

      if (success) {
        // Navigasi ke halaman set password baru dengan email
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => SetNewPasswordActivity(
            email: email,
            isLansiaMode: widget.isLansiaMode,
          ),
        ));
      } else {
        setState(() => _error = message);
      }
    } catch (e) {
      setState(() => _error = 'Gagal terhubung ke server. Periksa jaringan Anda.');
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
        title: const Text('Reset Kata Sandi'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masukkan email yang terdaftar. Kode OTP akan dikirim ke email Anda.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email_outlined),
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _kirimOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Kirim Kode OTP', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
