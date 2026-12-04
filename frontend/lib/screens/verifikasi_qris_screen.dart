import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/currency_format.dart';

class VerifikasiQrisScreen extends StatefulWidget {
  final int idPembayaran;
  const VerifikasiQrisScreen({super.key, required this.idPembayaran});

  @override
  State<VerifikasiQrisScreen> createState() => _VerifikasiQrisScreenState();
}

class _VerifikasiQrisScreenState extends State<VerifikasiQrisScreen> {
  final _api = ApiService();
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, dynamic>? _detail;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      final res = await _api.client.get('/pembayaran/${widget.idPembayaran}');
      if (res.statusCode == 200) {
        setState(() {
          _detail = res.data['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _prosesVerifikasi(String aksi, {String? alasan}) async {
    setState(() => _isSubmitting = true);
    try {
      final res = await _api.client.post(
        '/pembayaran/${widget.idPembayaran}/verifikasi',
        data: {
          'aksi': aksi,
          'alasan_penolakan': alasan,
        },
      );

      if (res.statusCode == 200 && res.data['status'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.data['message']),
            backgroundColor: aksi == 'setujui' ? Colors.green : Colors.orange,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memproses verifikasi'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showDialogTolak() {
    final alasanCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Bukti Pembayaran'),
        content: TextField(
          controller: alasanCtrl,
          decoration: const InputDecoration(
            hintText: 'Masukkan alasan penolakan (misal: Foto buram / nominal kurang)',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              if (alasanCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              _prosesVerifikasi('tolak', alasan: alasanCtrl.text.trim());
            },
            child: const Text('Kirim Penolakan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_detail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Verifikasi Bukti QRIS')),
        body: const Center(child: Text('Data pembayaran tidak ditemukan')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Verifikasi Bukti QRIS', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Bukti Transfer QRIS', style: TextStyle(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(20)),
                        child: Text('• ${_detail!['status_verifikasi']}', style: TextStyle(fontSize: 11, color: Colors.amber.shade900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _detail!['bukti_url'] != null
                        ? Image.network(
                            _detail!['bukti_url'],
                            height: 260,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              height: 180,
                              child: Center(child: Text('Gagal memuat gambar bukti')),
                            ),
                          )
                        : const SizedBox(height: 150, child: Center(child: Text('Tidak ada gambar bukti'))),
                  ),
                  const Divider(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nama Mahasiswa', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(_detail!['nama_mahasiswa'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                      Text(_detail!['nim'] ?? '-', style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nominal Transfer', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(
                            CurrencyFormat.toIdr(_detail!['nominal']),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1D4ED8)),
                          ),
                        ],
                      ),
                      Text(_detail!['periode'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSubmitting ? null : _showDialogTolak,
                      icon: const Icon(Icons.close),
                      label: const Text('Tolak', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSubmitting ? null : () => _prosesVerifikasi('setujui'),
                      icon: const Icon(Icons.check),
                      label: const Text('Setujui (ACC)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}