import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'anggota_screen.dart';
import 'bayar_qris_screen.dart';
import 'catat_kas_screen.dart';
import 'dashboard_screen.dart';
import 'laporan_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String peran;
  const HomeScreen({super.key, required this.peran});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Key _dashboardKey = UniqueKey();

  Future<void> _logout() async {
    try {
      await ApiService().client.post('/logout');
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isBendahara = widget.peran == 'bendahara';

    final List<Widget> bendaharaPages = [
      DashboardScreen(
        key: _dashboardKey,
        onTapCatatKas: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CatatKasScreen()),
          );
          if (res == true) setState(() => _dashboardKey = UniqueKey());
        },
        onTapLihatSemua: () => setState(() => _selectedIndex = 1),
      ),
      const LaporanScreen(),
      const AnggotaScreen(),
      _buildProfilPage(),
    ];

    final List<Widget> anggotaPages = [
      DashboardScreen(
        key: _dashboardKey,
        onTapBayarQris: (tagihan) async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BayarQrisScreen(
                idIuran: tagihan?['id_iuran'] ?? 3,
                nominal: tagihan?['nominal'] ?? 20000,
                periode: tagihan?['periode'] ?? 'Minggu ke-10',
              ),
            ),
          );
          if (res == true) setState(() => _dashboardKey = UniqueKey());
        },
        onTapLihatSemua: () => setState(() => _selectedIndex = 1),
      ),
      const LaporanScreen(),
      _buildProfilPage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: isBendahara ? bendaharaPages[_selectedIndex] : anggotaPages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1D4ED8),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: isBendahara
            ? const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
                BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Transaksi'),
                BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'Anggota'),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
              ]
            : const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
                BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Riwayat'),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
              ],
      ),
    );
  }

  Widget _buildProfilPage() {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        final nama = snapshot.data?.getString('nama') ?? 'Pengguna';
        final nim = snapshot.data?.getString('nim') ?? '-';
        final kelas = snapshot.data?.getString('kelas') ?? '-';

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
              const SizedBox(height: 16),
              Text(nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('NIM: $nim • Kelas $kelas', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Chip(label: Text(widget.peran.toUpperCase())),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar Akun'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}