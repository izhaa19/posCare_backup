import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../login/LoginActivity.dart';
import '../login/GenericResponse.dart';
import '../Fitur_HalamanUtama/ParentDashboardFragment.dart';
import '../Fitur_DataBalita/DataAnakFragment.dart';
import '../Fitur_Imunisasi/ImunisasiFragment.dart';
import '../Fitur_Edukasi/EdukasiFragment.dart';
import '../Fitur_Profil/ProfileFragment.dart';
import '../Fitur_Lansia/LansiaFragment.dart';
import '../Fitur_Lansia/LansiaDashboardFragment.dart';
import '../Fitur_Lansia/LansiaColors.dart';

class HomeActivity extends StatefulWidget {
  final String? openFragment;
  const HomeActivity({super.key, this.openFragment});

  @override
  State<HomeActivity> createState() => _HomeActivityState();
}

class _HomeActivityState extends State<HomeActivity> {
  int _currentIndex = 0;
  bool _isLansiaMode = false;
  final _session = SessionManager.getInstance();
  final _api = ApiService();

  Color get _primaryColor =>
      _isLansiaMode ? LansiaColors.primary : const Color(0xFF1565C0);

  @override
  void initState() {
    super.initState();
    _checkRole();
    _checkUserValidity();
    _setInitialTab();
    _autoDetectMode();
  }

  Future<void> _autoDetectMode() async {
    // Cek apakah ada preferensi tersimpan
    final savedMode = _session.getSavedLansiaMode();
    if (savedMode) {
      if (mounted) setState(() => _isLansiaMode = true);
      return;
    }

    // Kalau belum ada preferensi, auto-detect dari data lansia
    final userId = _session.getUserId();
    if (userId == 0) return;
    try {
      final response = await _api.getLansiaByUser(userId);
      final data = response.data;
      if (data is Map && data['success'] == true) {
        final list = data['data'] as List?;
        if (list != null && list.isNotEmpty && mounted) {
          setState(() => _isLansiaMode = true);
          _session.saveLansiaMode(true);
        }
      }
    } catch (_) {}
  }

  void _checkRole() {
    final role = _session.getLevel();
    if (role.toLowerCase() != 'orangtua') {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Akses Gagal. Aplikasi ini hanya untuk orang tua.')));
        await _session.logoutUser();
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginActivity()));
      });
    }
  }

  void _setInitialTab() {
    if (widget.openFragment == 'data_anak') setState(() => _currentIndex = 1);
    else if (widget.openFragment == 'imunisasi') setState(() => _currentIndex = 2);
  }

  Future<void> _checkUserValidity() async {
    final userId = _session.getUserId();
    if (userId == 0) return;
    try {
      final response = await _api.checkUser(userId);
      final body = GenericResponse.fromJson(response.data);
      if (!body.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Akun Anda telah dihapus. Sistem akan logout otomatis.')));
        await _session.logoutUser();
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginActivity()));
      }
    } catch (_) {}
  }

  void _switchMode(bool isLansia) {
    setState(() {
      _isLansiaMode = isLansia;
      _currentIndex = 0;
    });
    _session.saveLansiaMode(isLansia);
  }

  Widget _buildSwitchWidget() {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _switchButton(false, Icons.child_care, 'Balita'),
            _switchButton(true, Icons.elderly, 'Lansia'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final username = _session.getUsername();
    final switchWidget = _buildSwitchWidget();

    final balitaPages = [
      ParentDashboardFragment(username: username, switchWidget: switchWidget),
      const DataAnakFragment(),
      ImunisasiFragment(
        key: ValueKey(_session.getActiveChildId() ?? 'no_child'),
        childId: _session.getActiveChildId(),
      ),
      const EdukasiFragment(isLansiaMode: false),
      const ProfileFragment(isLansiaMode: false),
    ];

    final lansiaPages = [
      LansiaDashboardFragment(switchWidget: switchWidget),
      const LansiaFragment(),
      const EdukasiFragment(isLansiaMode: true),
      const ProfileFragment(isLansiaMode: true),
    ];

    final pages = _isLansiaMode ? lansiaPages : balitaPages;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (!_isLansiaMode && index == 2) {
              final activeChildId = _session.getActiveChildId();
              if (activeChildId == null || activeChildId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pilih balita aktif terlebih dahulu.')));
                return;
              }
            }
            setState(() => _currentIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: _primaryColor,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          elevation: 0,
          items: _isLansiaMode
              ? const [
                  BottomNavigationBarItem(
                      icon: Icon(Icons.dashboard_outlined),
                      activeIcon: Icon(Icons.dashboard),
                      label: 'Beranda'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.elderly_outlined),
                      activeIcon: Icon(Icons.elderly),
                      label: 'Data Lansia'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book_outlined),
                      activeIcon: Icon(Icons.menu_book),
                      label: 'Edukasi'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      activeIcon: Icon(Icons.person),
                      label: 'Profil'),
                ]
              : const [
                  BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home),
                      label: 'Beranda'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.child_care_outlined),
                      activeIcon: Icon(Icons.child_care),
                      label: 'Data Balita'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.vaccines_outlined),
                      activeIcon: Icon(Icons.vaccines),
                      label: 'Imunisasi'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book_outlined),
                      activeIcon: Icon(Icons.menu_book),
                      label: 'Edukasi'),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      activeIcon: Icon(Icons.person),
                      label: 'Profil'),
                ],
        ),
      ),
    );
  }

  Widget _switchButton(bool isLansia, IconData icon, String label) {
    final isActive = _isLansiaMode == isLansia;
    return GestureDetector(
      onTap: () => _switchMode(isLansia),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15,
                color: isActive ? _primaryColor : Colors.white70),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isActive ? _primaryColor : Colors.white70,
                )),
          ],
        ),
      ),
    );
  }
}
