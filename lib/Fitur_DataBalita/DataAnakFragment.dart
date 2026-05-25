import 'package:flutter/material.dart';
import '../utils/EmptyStateWidget.dart';
import '../utils/SkeletonWidget.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../login/GenericResponse.dart';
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
  bool _isEmpty = false;

  @override
  void initState() {
    super.initState();
    _fetchChildList();
  }

  Future<void> _fetchChildList() async {
    final userId = _session.getUserId();
    if (userId == 0) return;

    setState(() { _loading = true; _isError = false; _isEmpty = false; });
    try {
      final response = await _api.getChildrenByUser(userId.toString());
      final body = ChildListResponse.fromJson(response.data);
      if (body.success) {
        if (body.data.isEmpty) {
          setState(() { _childList = []; _isEmpty = true; });
        } else {
          setState(() { _childList = body.data; });
        }
      } else {
        // Unauthorized atau tidak punya data — bukan error koneksi
        final msg = body.message.toLowerCase();
        if (msg.contains('unauthorized') || msg.contains('role') || msg.contains('tidak ditemukan')) {
          setState(() => _isEmpty = true);
        } else {
          setState(() => _isError = true);
        }
      }
    } catch (e) {
      setState(() => _isError = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _onChildDetail(ChildModel child) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ChildDetailActivity(childId: child.childId.toString())));
  }

  void _onChildEdit(ChildModel child) {
    final ctrl = TextEditingController(text: child.name);
    String? errMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon header
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_outlined,
                      color: Color(0xFF1565C0), size: 32),
                ),
                const SizedBox(height: 16),
                const Text('Ubah Nama Balita',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A5F))),
                const SizedBox(height: 6),
                Text('Nama saat ini: ${child.name}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 20),
                // Input field
                TextField(
                  controller: ctrl,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setStateDialog(() => errMsg = null),
                  decoration: InputDecoration(
                    labelText: 'Nama Baru',
                    hintText: 'Masukkan nama lengkap balita',
                    prefixIcon: const Icon(Icons.person_outline,
                        color: Color(0xFF1565C0)),
                    errorText: errMsg,
                    filled: true,
                    fillColor: const Color(0xFFF5F8FF),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF1565C0), width: 2)),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Colors.red, width: 1.5)),
                  ),
                ),
                const SizedBox(height: 24),
                // Tombol
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: Color(0xFF1565C0)),
                      ),
                      child: const Text('Batal',
                          style: TextStyle(color: Color(0xFF1565C0))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final newName = ctrl.text.trim();
                        if (newName.isEmpty || newName.length < 2) {
                          setStateDialog(
                              () => errMsg = 'Nama minimal 2 karakter');
                          return;
                        }
                        if (!RegExp(r"^[a-zA-Z\s']+$").hasMatch(newName)) {
                          setStateDialog(() => errMsg =
                              "Hanya huruf, spasi, atau apostrof (')");
                          return;
                        }
                        if (newName.toLowerCase() ==
                            child.name.toLowerCase()) {
                          setStateDialog(() => errMsg =
                              'Nama baru tidak boleh sama dengan sebelumnya');
                          return;
                        }
                        Navigator.pop(ctx);
                        await _callUpdateChildName(child.childId, newName);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Simpan',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _callUpdateChildName(int childId, String newName) async {
    setState(() => _loading = true);
    try {
      final response = await _api.updateChildName(childId.toString(), newName);
      final body = GenericResponse.fromJson(response.data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Icon(
            body.success ? Icons.check_circle_outline : Icons.error_outline,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(body.success
                  ? 'Nama balita berhasil diubah!'
                  : body.message)),
        ]),
        backgroundColor:
            body.success ? const Color(0xFF1565C0) : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ));
      if (body.success) _fetchChildList();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Koneksi gagal. Periksa internet Anda.'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onChildDelete(ChildModel child) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon header merah
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 32),
              ),
              const SizedBox(height: 16),
              const Text('Hapus Data Balita',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F))),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                      fontSize: 14, color: Colors.black87, height: 1.5),
                  children: [
                    const TextSpan(text: 'Data balita '),
                    TextSpan(
                      text: child.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0)),
                    ),
                    const TextSpan(
                        text:
                            ' akan dihapus dari daftar.\n\nData ini tidak akan muncul lagi di aplikasi.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await _callDeleteChild(child.childId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('Ya, Hapus',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _callDeleteChild(int childId) async {
    setState(() => _loading = true);
    try {
      final response = await _api.deleteChild(childId.toString());
      final body = GenericResponse.fromJson(response.data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Icon(
            body.success ? Icons.check_circle_outline : Icons.error_outline,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(body.success
                  ? 'Data balita berhasil dihapus.'
                  : body.message)),
        ]),
        backgroundColor:
            body.success ? const Color(0xFF1565C0) : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ));
      if (body.success) _fetchChildList();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Koneksi gagal. Periksa internet Anda.'),
          backgroundColor: Colors.red,
        ));
      }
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
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8)],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.wifi_off_outlined,
                                  color: Colors.orange, size: 36),
                            ),
                            const SizedBox(height: 14),
                            const Text('Gagal Memuat Data',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF1E3A5F))),
                            const SizedBox(height: 6),
                            const Text(
                              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _fetchChildList,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Coba Lagi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : _isEmpty
              ? RefreshIndicator(
                  onRefresh: _fetchChildList,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8)],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.child_care_outlined,
                                  color: Color(0xFF1565C0), size: 28),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Belum Ada Data Balita',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF1E3A5F))),
                                  SizedBox(height: 4),
                                  Text(
                                    'Data balita yang terdaftar akan muncul di sini. Hubungi kader posyandu untuk mendaftarkan balita Anda.',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey,
                                        height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
