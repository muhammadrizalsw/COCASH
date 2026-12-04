import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'verifikasi_qris_screen.dart';

class AnggotaScreen extends StatefulWidget {
  const AnggotaScreen({super.key});

  @override
  State<AnggotaScreen> createState() => _AnggotaScreenState();
}

class _AnggotaScreenState extends State<AnggotaScreen> {
  final _api = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _fetchAnggota();
  }

  Future<void> _fetchAnggota() async {
    setState(() => _isLoading = true);
    try {
      final res = await _api.client.get('/anggota');
      if (res.statusCode == 200) {
        setState(() {
          _data = res.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _kirimPengingat() async {
    try {
      final res = await _api.client.post('/notifikasi/pengingat');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.data['message'] ?? 'Pengingat terkirim'), backgroundColor: Colors.blue),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D4ED8);

    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final stats = _data?['statistik'] ?? {};
    final List list = _data?['anggota'] ?? [];

    return RefreshIndicator(
      onRefresh: _fetchAnggota,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Data Anggota & Status Iuran', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('${stats['total_mahasiswa'] ?? 0} Mahasiswa • Periode ${_data?['periode'] ?? ''}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildBox('Lunas', '${stats['lunas'] ?? 0}', Colors.green),
                const SizedBox(width: 10),
                _buildBox('Menunggu', '${stats['menunggu'] ?? 0}', Colors.amber.shade800),
                const SizedBox(width: 10),
                _buildBox('Belum Bayar', '${stats['belum_bayar'] ?? 0}', Colors.red),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _kirimPengingat,
                icon: const Icon(Icons.send, size: 18),
                label: const Text('Kirim Pengingat', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 22),
            const Text('Daftar Mahasiswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            ...list.map((mhs) {
              final status = mhs['status_iuran'];
              final idPembayaran = mhs['id_pembayaran_menunggu'];
              Color badgeColor = Colors.red;
              if (status == 'lunas') badgeColor = Colors.green;
              if (status == 'menunggu verifikasi') badgeColor = Colors.amber.shade800;

              return GestureDetector(
                onTap: () async {
                  if (status == 'menunggu verifikasi' && idPembayaran != null) {
                    final refresh = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => VerifikasiQrisScreen(idPembayaran: idPembayaran)),
                    );
                    if (refresh == true) _fetchAnggota();
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mhs['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(mhs['nim'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '• $status',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBox(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}