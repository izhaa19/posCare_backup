import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:typed_data';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../utils/ImageUtils.dart';
import '../login/GenericResponse.dart';
import '../login/UserResponse.dart';

class EditProfileActivity extends StatefulWidget {
  final bool isLansiaMode;
  const EditProfileActivity({super.key, this.isLansiaMode = false});

  @override
  State<EditProfileActivity> createState() => _EditProfileActivityState();
}

class _EditProfileActivityState extends State<EditProfileActivity> {
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notelpCtrl = TextEditingController();
  final _api = ApiService();
  final _session = SessionManager.getInstance();

  Uint8List? _selectedImageBytes;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl.text = _session.getNamaLengkap();
    _usernameCtrl.text = _session.getUsername();
    _emailCtrl.text = _session.getEmail();
    _notelpCtrl.text = _session.getNoTelp();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _selectedImageBytes = bytes);
    }
  }

  Future<void> _handleSave() async {
    final nama = _namaCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final notelp = _notelpCtrl.text.trim();

    if (nama.isEmpty || !RegExp(r"^[a-zA-Z\s']{2,50}$").hasMatch(nama)) {
      _showSnack('Nama tidak valid — gunakan 2–50 karakter huruf saja', isError: true);
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(username)) {
      _showSnack('Username tidak valid — 4–20 karakter, hanya huruf/angka/underscore', isError: true);
      return;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,4}$').hasMatch(email)) {
      _showSnack('Format email tidak valid — contoh: nama@gmail.com', isError: true);
      return;
    }
    if (!RegExp(r'^08\d{8,11}$').hasMatch(notelp)) {
      _showSnack('Nomor telepon tidak valid — awali dengan 08, 10–13 digit', isError: true);
      return;
    }

    final noChange = nama == _session.getNamaLengkap() &&
        username == _session.getUsername() &&
        email == _session.getEmail() &&
        notelp == _session.getNoTelp() &&
        _selectedImageBytes == null;

    if (noChange) {
      _showSnack('Tidak ada perubahan yang disimpan', isError: false);
      return;
    }

    setState(() => _loading = true);
    try {
      String? imageBase64;
      if (_selectedImageBytes != null) {
        imageBase64 = await ImageUtils.resizeAndEncodeBase64(_selectedImageBytes!);
      }

      final response = await _api.updateProfile(
        namaLengkap: nama,
        username: username,
        email: email,
        noTelp: notelp,
        profileImageBase64: imageBase64,
      );
      final body = GenericResponse.fromJson(response.data);

      if (body.success) {
        await _fetchUpdatedProfile();
        if (!mounted) return;
        await CachedNetworkImage.evictFromCache(
          '${_session.getProfileImageUrl()}?t=${DateTime.now().millisecondsSinceEpoch}'
        );
        _showSnack('Profil berhasil diperbarui!', isError: false);
        Navigator.pop(context, true);
      } else {
        _showSnack(body.message, isError: true);
      }
    } catch (e) {
      _showSnack('Koneksi gagal. Periksa internet Anda.', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchUpdatedProfile() async {
    try {
      final response = await _api.getUserProfile(_session.getUserId());
      final body = UserResponse.fromJson(response.data);
      if (body.success && body.user != null) {
        final user = body.user!;
        // Simpan token yang ada dulu agar tidak hilang
        final existingToken = _session.getToken();
        await _session.createLoginSession(
          id: user.id,
          namaLengkap: user.namaLengkap,
          username: user.username,
          email: user.email,
          noTelp: user.noTelp,
          nik: user.nik,
          profileImageUrl: user.profileImageUrl,
          level: user.role,
        );
        // Restore token
        if (existingToken.isNotEmpty) {
          await _session.saveToken(existingToken);
        }
      }
    } catch (_) {}
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    final themeColor = widget.isLansiaMode
        ? const Color(0xFF10B981)
        : const Color(0xFF1976D2);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ]),
        backgroundColor: isError ? Colors.red.shade700 : themeColor,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
        margin: const EdgeInsets.all(16),
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileUrl = _session.getProfileImageUrl();

    final themeColor = widget.isLansiaMode
        ? const Color(0xFF10B981)
        : const Color(0xFF1976D2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    child: _selectedImageBytes != null
                        ? ClipOval(child: Image.memory(_selectedImageBytes!, width: 100, height: 100, fit: BoxFit.cover))
                        : profileUrl.isNotEmpty
                            ? ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: '$profileUrl?t=${DateTime.now().millisecondsSinceEpoch}',
                                  width: 100, height: 100, fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) =>
                                      const Icon(Icons.person, size: 50, color: Colors.grey),
                                ),
                              )
                            : const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                            color: Color(0xFF1976D2), shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // NIK (read-only)
            TextField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'NIK',
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey.shade100,
                suffixIcon: const Icon(Icons.lock, color: Colors.grey),
              ),
              controller: TextEditingController(text: _session.getNik()),
            ),
            const SizedBox(height: 12),

            _buildField('Nama Lengkap', _namaCtrl),
            _buildField('Username', _usernameCtrl),
            _buildField('Email', _emailCtrl, keyboardType: TextInputType.emailAddress),
            _buildField('No. Telepon', _notelpCtrl, keyboardType: TextInputType.phone),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _loading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl,
      {TextInputType? keyboardType}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
}
