import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/currency_format.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final _api = ApiService();
  String _filter = 'mingguan';
  bool _isLoading = true;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _fetchLaporan();
  }

  Future<void> _fetchLaporan() async {
    setState(() => _isLoading = true);
    try {
      final res = await _api.client.get('/laporan', queryParameters: {'filter': _filter});
      if (res.statusCode == 200) {
        setState(() {
          _data = res.data;
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D4ED8);
    final ringkasan = _data?['ringkasan'] ?? {};
    final List riwayat = _data?['riwayat'] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Riwayat & Laporan Keuangan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text('Catatan kas masuk dan keluar kelas', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: ['mingguan', 'bulanan'].map((mode) {
                final active = _filter == mode;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _filter = mode);
                      _fetchLaporan();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: active ? primaryBlue : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          mode == 'mingguan' ? 'Mingguan' : 'Bulanan',
                          style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.black54),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else ...[
            Row(
              children: [
                Expanded(
                  child: _summaryBox('Masuk', '+${CurrencyFormat.toIdr(ringkasan['total_masuk'])}', Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryBox('Keluar', '-${CurrencyFormat.toIdr(ringkasan['total_keluar'])}', Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...riwayat.map((item) {
              final bool isMasuk = item['tipe'] == 'masuk';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isMasuk ? Colors.green.shade50 : Colors.red.shade50,
                      child: Icon(isMasuk ? Icons.south_west : Icons.north_east, color: isMasuk ? Colors.green : Colors.red, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['judul'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('${item['keterangan'] ?? ''} • ${item['tanggal'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Text(
                      '${isMasuk ? '+' : '-'}${CurrencyFormat.toIdr(item['nominal'])}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: isMasuk ? Colors.green : Colors.red),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _summaryBox(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}