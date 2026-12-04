<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        // 1. Hitung Total Saldo Kas Keseluruhan
        $totalMasuk = DB::table('kas_masuk')->sum('nominal');
        $totalKeluar = DB::table('kas_keluar')->sum('nominal');
        $totalSaldo = $totalMasuk - $totalKeluar;

        // 2. Hitung Pemasukan & Pengeluaran Bulan Ini
        $bulanIni = now()->month;
        $tahunIni = now()->year;

        $pemasukanBulanIni = DB::table('kas_masuk')
            ->whereMonth('tanggal', $bulanIni)
            ->whereYear('tanggal', $tahunIni)
            ->sum('nominal');

        $pengeluaranBulanIni = DB::table('kas_keluar')
            ->whereMonth('tanggal', $bulanIni)
            ->whereYear('tanggal', $tahunIni)
            ->sum('nominal');

        // 3. Gabungkan 5 Transaksi Terbaru (Kas Masuk + Kas Keluar) sesuai Figma
        $masuk = DB::table('kas_masuk')
            ->select('id_kas_masuk as id', DB::raw("'masuk' as tipe"), 'sumber as judul', 'keterangan', 'nominal', 'tanggal', 'created_at');

        $transaksiTerbaru = DB::table('kas_keluar')
            ->select('id_kas_keluar as id', DB::raw("'keluar' as tipe"), 'keterangan as judul', 'keterangan', 'nominal', 'tanggal', 'created_at')
            ->unionAll($masuk)
            ->orderByDesc('created_at')
            ->limit(5)
            ->get();

        // 4. Data tambahan khusus admin atau pengguna
        $dataTambahan = [];

        if ($user->peran === 'admin') {
            $totalMahasiswa = DB::table('pengguna')->where('peran', 'pengguna')->count();
            $lunasMingguIni = DB::table('iuran')
                ->where('periode', 'Minggu ke-10')
                ->where('status', 'lunas')
                ->count();

            $dataTambahan = [
                'total_mahasiswa' => $totalMahasiswa,
                'lunas_periode_ini' => $lunasMingguIni,
            ];
        } else {
            // Ambil status tagihan terakhir milik anggota yang login (Layar 7 Figma)
            $tagihanSaya = DB::table('iuran')
                ->where('id_anggota', $user->id_pengguna)
                ->orderByDesc('id_iuran')
                ->first();

            $dataTambahan = [
                'tagihan_saya' => $tagihanSaya,
            ];
        }

        return response()->json([
            'status' => true,
            'user' => [
                'nama' => $user->name,
                'nim' => $user->nim,
                'kelas' => $user->kelas,
                'peran' => $user->peran,
            ],
            'ringkasan' => [
                'total_saldo' => (int) $totalSaldo,
                'pemasukan_bulan_ini' => (int) $pemasukanBulanIni,
                'pengeluaran_bulan_ini' => (int) $pengeluaranBulanIni,
            ],
            'detail_peran' => $dataTambahan,
            'transaksi_terbaru' => $transaksiTerbaru,
        ], 200);
    }
}