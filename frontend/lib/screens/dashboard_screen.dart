import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/currency_format.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onTapCatatKas;
  final Function(Map<String, dynamic>? tagihan)? onTapBayarQris;
  final VoidCallback? onTapLihatSemua;

  const DashboardScreen({
    super.key,
    this.onTapCatatKas,
    this.onTapBayarQris,
    this.onTapLihatSemua,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _data;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final response = await _api.client.get('/dashboard');
      if (response.statusCode == 200 && response.data['status'] == true) {
        setState(() {
          _data = response.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = 'Gagal memuat data dashboard. Pastikan server Laravel aktif.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D4ED8);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMsg != null || _data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMsg ?? 'Terjadi kesalahan', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _fetchDashboard, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }

    final user = _data!['user'];
    final ringkasan = _data!['ringkasan'];
    final detailPeran = _data!['detail_peran'];
    final List transaksiList = _data!['transaksi_terbaru'] ?? [];
    final bool isBendahara = user['peran'] == 'bendahara';

    return RefreshIndicator(
      onRefresh: _fetchDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('COCASH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryBlue)),
                        Text(
                          '${isBendahara ? 'Bendahara' : 'Anggota'} • Kelas ${user['kelas']}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isBendahara ? 'Total Saldo Kas' : 'Total Saldo Kas Kelas',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isBendahara ? '• Aktif' : '• Transparan',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormat.toIdr(ringkasan['total_saldo']),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isBendahara
                        ? '${detailPeran['lunas_periode_ini'] ?? 0} dari ${detailPeran['total_mahasiswa'] ?? 0} mahasiswa lunas minggu ini'
                        : 'Dana kas bersama kelas ${user['kelas']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  if (isBendahara) ...[
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: widget.onTapCatatKas,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Catat Kas', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (isBendahara) ...[
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Pemasukan',
                      amount: CurrencyFormat.toIdr(ringkasan['pemasukan_bulan_ini']),
                      subtitle: 'Bulan ini',
                      icon: Icons.arrow_downward,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Pengeluaran',
                      amount: CurrencyFormat.toIdr(ringkasan['pengeluaran_bulan_ini']),
                      subtitle: 'Bulan ini',
                      icon: Icons.arrow_upward,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ] else ...[
              _buildTagihanAnggotaCard(detailPeran['tagihan_saya'], primaryBlue),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isBendahara ? 'Transaksi Terbaru' : 'Laporan Kas Terbaru',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: widget.onTapLihatSemua,
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            if (transaksiList.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('Belum ada transaksi kas.', style: TextStyle(color: Colors.grey))),
              )
            else
              ...transaksiList.map((item) => _buildTransaksiTile(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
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
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: color.withValues(alpha: 0.1),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 13, color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 10),
          Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTagihanAnggotaCard(Map<String, dynamic>? tagihan, Color primaryBlue) {
    final status = tagihan?['status'] ?? 'lunas';
    final periode = tagihan?['periode'] ?? '-';
    final nominal = tagihan?['nominal'] ?? 0;
    final bool belumLunas = status == 'belum membayar' || status == 'ditolak';

    return Container(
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
              const Text('Status Tagihan Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: belumLunas ? Colors.red.shade50 : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '• ${status.toString().toUpperCase()}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: belumLunas ? Colors.red : Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Iuran Wajib ($periode)', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(CurrencyFormat.toIdr(nominal), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          if (belumLunas) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => widget.onTapBayarQris?.call(tagihan),
                icon: const Icon(Icons.qr_code_scanner, size: 18),
                label: const Text('Bayar Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransaksiTile(Map<String, dynamic> item) {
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
            child: Icon(
              isMasuk ? Icons.south_west : Icons.north_east,
              color: isMasuk ? Colors.green : Colors.red,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['judul'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '${item['keterangan'] ?? ''} • ${item['tanggal'] ?? ''}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            '${isMasuk ? '+' : '-'}${CurrencyFormat.toIdr(item['nominal'])}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isMasuk ? Colors.green : Colors.red,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}