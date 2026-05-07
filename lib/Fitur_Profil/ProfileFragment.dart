import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../login/LoginActivity.dart';
import '../login/ResetPasswordActivity.dart';
import 'EditProfileActivity.dart';

class ProfileFragment extends StatefulWidget {
  final bool isLansiaMode;
  const ProfileFragment({super.key, this.isLansiaMode = false});
  @override
  State<ProfileFragment> createState() => _ProfileFragmentState();
}

class _ProfileFragmentState extends State<ProfileFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfileFromServer();
  }

  Future<void> _loadUserProfileFromServer() async {
    final userId = _session.getUserId();
    if (userId == 0) return;
    setState(() => _loading = true);
    try {
      final response = await _api.getUserProfile();
      final data = response.data;
      if (data['success'] == true) {
        final user = data['data'];
        await _session.createLoginSession(
          id: user['id'],
          namaLengkap: user['nama_lengkap'] ?? '',
          username: user['username'] ?? '',
          email: user['email'] ?? '',
          noTelp: user['no_telp'] ?? '',
          nik: user['nik'] ?? '',
          profileImageUrl: user['profile_image_url'] ?? '',
          level: user['role'] ?? '',
          token: _session.getToken(),
        );
        if (mounted) setState(() {});
      } else if ((data['message'] ?? '').toString().contains('dihapus')) {
        await _session.logoutUser();
        if (!mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginActivity()));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              Navigator.pop(ctx);
              await _session.logoutUser();
              if (!mounted) return;
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginActivity()));
            },
            child:
                const Text('Ya, Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _getRoleDisplay(String role) {
    switch (role.toLowerCase()) {
      case 'orangtua':
        return 'Pengguna';
      case 'admin':
        return 'Admin';
      case 'kader':
        return 'Kader';
      case 'petugas':
        return 'Petugas';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileUrl = _session.getProfileImageUrl();
    final nama = _session.getNamaLengkap();

    final themeColor =
        widget.isLansiaMode ? const Color(0xFF10B981) : const Color(0xFF1565C0);
    final themeColorLight =
        widget.isLansiaMode ? const Color(0xFF34D399) : const Color(0xFF42A5F5);
    final bgColor =
        widget.isLansiaMode ? const Color(0xFFF0FDF4) : const Color(0xFFF0F4FF);

    return Scaffold(
      backgroundColor: bgColor,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUserProfileFromServer,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    automaticallyImplyLeading: false,
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: _loadUserProfileFromServer,
                        tooltip: 'Refresh',
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [themeColor, themeColorLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: SafeArea(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 8),
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 45,
                                    backgroundColor: Colors.white,
                                    child: profileUrl.isNotEmpty
                                        ? ClipOval(
                                            child: CachedNetworkImage(
                                            imageUrl:
                                                '$profileUrl?t=${DateTime.now().millisecondsSinceEpoch}',
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, __, ___) => Icon(
                                                Icons.person,
                                                size: 45,
                                                color: themeColor),
                                          ))
                                        : Icon(Icons.person,
                                            size: 45, color: themeColor),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () async {
                                        await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    EditProfileActivity(
                                                        isLansiaMode: widget
                                                            .isLansiaMode)));
                                        _loadUserProfileFromServer();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.2),
                                                  blurRadius: 4)
                                            ]),
                                        child: Icon(Icons.edit,
                                            size: 14, color: themeColor),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(nama,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              Text(_getRoleDisplay(_session.getLevel()),
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    title: const Text('Profil',
                        style: TextStyle(color: Colors.white)),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Info Card
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3))
                              ],
                            ),
                            child: Column(
                              children: [
                                _infoTile(
                                    Icons.person_outline,
                                    'Username',
                                    '${_session.getUsername()} (${_getRoleDisplay(_session.getLevel())})',
                                    themeColor),
                                _divider(),
                                _infoTile(Icons.badge_outlined, 'Nama Lengkap',
                                    _session.getNamaLengkap(), themeColor),
                                _divider(),
                                _infoTile(Icons.email_outlined, 'Email',
                                    _session.getEmail(), themeColor),
                                _divider(),
                                _infoTile(Icons.credit_card, 'NIK',
                                    _session.getNik(), themeColor),
                                _divider(),
                                _infoTile(Icons.phone_outlined, 'No. Telepon',
                                    _session.getNoTelp(), themeColor),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Reset Password
                          _actionButton(
                            icon: Icons.lock_reset,
                            label: 'Reset Kata Sandi',
                            color: themeColor,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ResetPasswordActivity(
                                        isLansiaMode: widget.isLansiaMode))),
                          ),
                          const SizedBox(height: 10),

                          // Logout
                          _actionButton(
                            icon: Icons.logout,
                            label: 'Keluar',
                            color: Colors.red,
                            onTap: _showLogoutDialog,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoTile(
          IconData icon, String label, String value, Color themeColor) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: themeColor),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          )),
        ]),
      );

  Widget _divider() => const Divider(height: 1, indent: 56, endIndent: 16);

  Widget _actionButton(
          {required IconData icon,
          required String label,
          required Color color,
          required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)
            ],
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: color)),
            const Spacer(),
            Icon(Icons.chevron_right, color: color),
          ]),
        ),
      );
}
