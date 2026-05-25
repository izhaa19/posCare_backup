import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ApiService.dart';
import 'SetNewPasswordActivity.dart';

class ResetPasswordActivity extends StatefulWidget {
  final bool isLansiaMode;
  const ResetPasswordActivity({super.key, this.isLansiaMode = false});

  @override
  State<ResetPasswordActivity> createState() => _ResetPasswordActivityState();
}

class _ResetPasswordActivityState extends State<ResetPasswordActivity> {
  final _nikCtrl    = TextEditingController();
  final _notelpCtrl = TextEditingController();
  bool _loading     = false;
  String? _errNik, _errNotelp;
  final _api = ApiService();

  bool _validate() {
    final nik    = _nikCtrl.text.trim();
    final notelp = _notelpCtrl.text.trim();
    setState(() {
      _errNik = nik.isEmpty
          ? 'NIK wajib diisi'
          : (nik.length != 16 || !RegExp(r'^\d+$').hasMatch(nik))
              ? 'NIK harus 16 digit angka'
              : null;
      _errNotelp = notelp.isEmpty
          ? 'Nomor telepon wajib diisi'
          : !RegExp(r'^08\d{8,11}$').hasMatch(notelp)
              ? 'Format: 08 diikuti 8–11 digit angka'
              : null;
    });
    return _errNik == null && _errNotelp == null;
  }

  Future<void> _verifikasi() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      final response = await _api.requestPasswordReset(
        nik:    _nikCtrl.text.trim(),
        noTelp: _notelpCtrl.text.trim(),
      );
      final data    = response.data;
      final success = data['success'] ?? false;
      final message = data['message'] ?? '';

      if (!mounted) return;
      if (success) {
        final userId = data['data']['user_id'] as int;
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => SetNewPasswordActivity(
            userId:      userId,
            isLansiaMode: widget.isLansiaMode,
          ),
        ));
      } else {
        // Tampilkan error di field yang relevan
        final msg = message.toLowerCase();
        if (msg.contains('nik')) {
          setState(() => _errNik = message);
        } else if (msg.contains('telepon') || msg.contains('cocok')) {
          setState(() => _errNotelp = message);
        } else {
          setState(() => _errNik = message);
        }
      }
    } catch (e) {
      setState(() => _errNik = 'Gagal terhubung ke server. Periksa jaringan Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildField(String label, TextEditingController ctrl, String? error,
      {TextInputType? keyboardType, IconData? icon, int? maxLength, List<TextInputFormatter>? inputFormatters}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          onChanged: (_) => setState(() {
            _errNik    = null;
            _errNotelp = null;
          }),
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: icon != null ? Icon(icon) : null,
            counterText: '',
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: error != null
                  ? const BorderSide(color: Colors.red, width: 1.5)
                  : const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: error != null
                  ? const BorderSide(color: Colors.red, width: 2)
                  : BorderSide(color: widget.isLansiaMode ? const Color(0xFF10B981) : const Color(0xFF1976D2), width: 2),
            ),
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
              'Masukkan NIK dan nomor telepon yang terdaftar untuk memverifikasi identitas Anda.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildField('NIK (16 digit)', _nikCtrl, _errNik,
                keyboardType: TextInputType.number, icon: Icons.credit_card,
                maxLength: 16, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]),
            const SizedBox(height: 16),
            _buildField('No. Telepon', _notelpCtrl, _errNotelp,
                keyboardType: TextInputType.phone, icon: Icons.phone_outlined,
                maxLength: 13, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)]),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _verifikasi,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Verifikasi', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
