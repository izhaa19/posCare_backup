import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'LoginActivity.dart';

class SetNewPasswordActivity extends StatefulWidget {
  final int userId;
  final bool isLansiaMode;
  const SetNewPasswordActivity({
    super.key,
    required this.userId,
    this.isLansiaMode = false,
  });

  @override
  State<SetNewPasswordActivity> createState() => _SetNewPasswordActivityState();
}

class _SetNewPasswordActivityState extends State<SetNewPasswordActivity> {
  final _newPassCtrl  = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _obscureNew     = true;
  bool _obscureConfirm = true;
  bool _loading        = false;
  String? _errNew, _errConfirm;

  final _api = ApiService();

  bool _validateAll() {
    final pass    = _newPassCtrl.text;
    final confirm = _confirmCtrl.text;

    setState(() {
      _errNew = pass.isEmpty
          ? 'Kata sandi tidak boleh kosong'
          : pass.length < 6
              ? 'Kata sandi minimal 6 karakter'
              : null;

      _errConfirm = confirm.isEmpty
          ? 'Konfirmasi kata sandi tidak boleh kosong'
          : confirm != pass
              ? 'Kata sandi tidak cocok'
              : null;
    });

    return _errNew == null && _errConfirm == null;
  }

  Future<void> _ubahPassword() async {
    if (!_validateAll()) return;

    setState(() => _loading = true);
    try {
      final response = await _api.setNewPassword(
        userId:      widget.userId,
        newPassword: _newPassCtrl.text.trim(),
      );
      final data    = response.data;
      final success = data['success'] ?? false;
      final message = data['message'] ?? '';

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(children: [
              const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ]),
            backgroundColor: widget.isLansiaMode ? const Color(0xFF10B981) : const Color(0xFF1565C0),
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginActivity()),
          (route) => false,
        );
      } else {
        setState(() => _errNew = message);
      }
    } catch (e) {
      setState(() => _errNew = 'Gagal terhubung ke server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildField(String label, TextEditingController ctrl, String? error,
      {bool obscure = false, VoidCallback? toggleObscure}) {
    final themeColor = widget.isLansiaMode ? const Color(0xFF10B981) : const Color(0xFF1976D2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: ctrl,
          obscureText: obscure,
          onChanged: (_) => setState(() {
            _errNew     = null;
            _errConfirm = null;
          }),
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.lock_outline),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: error != null
                  ? const BorderSide(color: Colors.red, width: 1.5)
                  : const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: error != null
                  ? const BorderSide(color: Colors.red, width: 2)
                  : BorderSide(color: themeColor, width: 2),
            ),
            suffixIcon: toggleObscure != null
                ? IconButton(
                    icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: toggleObscure,
                  )
                : null,
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(error, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ),
      ],
    );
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
            const Text(
              'Identitas terverifikasi. Silakan buat kata sandi baru Anda.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildField(
              'Kata Sandi Baru',
              _newPassCtrl,
              _errNew,
              obscure: _obscureNew,
              toggleObscure: () => setState(() => _obscureNew = !_obscureNew),
            ),
            const SizedBox(height: 16),
            _buildField(
              'Konfirmasi Kata Sandi',
              _confirmCtrl,
              _errConfirm,
              obscure: _obscureConfirm,
              toggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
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
                  : const Text('Simpan Kata Sandi',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
