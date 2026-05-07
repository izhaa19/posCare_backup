import 'package:flutter/material.dart';
import '../utils/EmptyStateWidget.dart';
import '../utils/SkeletonWidget.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import 'ChildModel.dart';
import 'ChildListResponse.dart';
import 'ChildAdapter.dart';
import 'ChildDetailActivity.dart';

class DataAnakFragment extends StatefulWidget {
  const DataAnakFragment({super.key});

  @override
  State<DataAnakFragment> createState() => _DataAnakFragmentState();
}

class _DataAnakFragmentState extends State<DataAnakFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();
  List<ChildModel> _childList = [];
  bool _loading = false;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _fetchChildList();
  }

  Future<void> _fetchChildList() async {
    final userId = _session.getUserId();
    if (userId == 0) return;

    setState(() => _loading = true);
    try {
      final response = await _api.getChildrenByUser();
      final body = ChildListResponse.fromJson(response.data);
      if (body.success) {
        setState(() {
          _childList = body.data;
          _isError = false;
        });
      } else {
        setState(() {
          _isError = true;
        });
        _showSnack(body.message);
      }
    } catch (e) {
      setState(() {
        _isError = true;
      });
      _showSnack('Koneksi gagal. Cek koneksi internet.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _onChildDetail(ChildModel child) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                ChildDetailActivity(childId: child.childId.toString())));
  }

  void _onChildEdit(ChildModel child) {
    final ctrl = TextEditingController(text: child.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Nama Balita'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Nama Baru'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final newName = ctrl.text.trim();
              if (newName.isEmpty || newName.length < 2) {
                _showSnack('Nama minimal 2 karakter.');
                return;
              }
              if (!RegExp(r"^[a-zA-Z\s']+$").hasMatch(newName)) {
                _showSnack(
                    'Nama hanya boleh berisi huruf, spasi, atau apostrof.');
                return;
              }
              if (newName.toLowerCase() == child.name.toLowerCase()) {
                _showSnack(
                    'Nama baru tidak boleh sama dengan nama sebelumnya.');
                return;
              }
              Navigator.pop(ctx);
              await _callUpdateChildName(child.childId, newName);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _callUpdateChildName(int childId, String newName) async {
    setState(() => _loading = true);
    try {
      final response =
          await _api.updateChild(childId.toString(), {'nama_anak': newName});
      final data = response.data;
      final success = data['success'] == true;
      _showSnack(
          success ? 'Nama berhasil diubah!' : 'Gagal: ${data['message']}');
      if (success) _fetchChildList();
    } catch (_) {
      _showSnack('Koneksi gagal.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onChildDelete(ChildModel child) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content:
            Text('Yakin ingin menghapus ${child.name} dan semua riwayatnya?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await _callDeleteChild(child.childId);
            },
            child:
                const Text('Ya, Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _callDeleteChild(int childId) async {
    setState(() => _loading = true);
    try {
      final response = await _api.deleteChild(childId.toString());
      final data = response.data;
      final success = data['success'] == true;
      _showSnack(success
          ? 'Data balita berhasil dihapus.'
          : 'Gagal: ${data['message']}');
      if (success) _fetchChildList();
    } catch (_) {
      _showSnack('Koneksi gagal.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Balita'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchChildList,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: 5,
              itemBuilder: (_, __) => const SkeletonChildCard(),
            )
          : _isError
              ? RefreshIndicator(
                  onRefresh: _fetchChildList,
                  child: ListView(children: [
                    const SizedBox(height: 80),
                    EmptyStateWidget(
                      icon: Icons.wifi_off_outlined,
                      title: 'Gagal Memuat Data',
                      subtitle:
                          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan tarik ke bawah untuk mencoba lagi.',
                      iconColor: Colors.orange,
                      buttonLabel: 'Coba Lagi',
                      onButtonTap: _fetchChildList,
                    ),
                  ]),
                )
              : _childList.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _fetchChildList,
                      child: ListView(
                        children: [
                          const SizedBox(height: 80),
                          EmptyStateWidget(
                            icon: Icons.child_care_outlined,
                            title: 'Belum Ada Data Balita',
                            subtitle:
                                'Data balita yang terdaftar akan muncul di sini. Hubungi petugas posyandu untuk mendaftarkan balita Anda.',
                            iconColor: const Color(0xFF1565C0),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchChildList,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _childList.length,
                        itemBuilder: (ctx, i) => ChildAdapter(
                          child: _childList[i],
                          onDetail: _onChildDetail,
                          onEdit: _onChildEdit,
                          onDelete: _onChildDelete,
                        ),
                      ),
                    ),
    );
  }
}
