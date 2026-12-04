<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TransaksiController extends Controller
{
    // Layar 5 Figma: Catat Kas Masuk & Keluar (Khusus Bendahara)
    public function store(Request $request)
    {
        $user = $request->user();
        if ($user->peran !== 'admin') {
            return response()->json(['status' => false, 'message' => 'Akses ditolak'], 403);
        }

        $request->validate([
            'jenis' => 'required|in:masuk,keluar',
            'nominal' => 'required|numeric|min:100',
            'keterangan' => 'required|string|max:255',
            'tanggal' => 'nullable|date',
            'id_iuran' => 'nullable|exists:iuran,id_iuran', // Diisi jika pemasukan berasal dari iuran tunai anggota
        ]);

        $tanggal = $request->tanggal ?? now()->toDateString();

        DB::beginTransaction();
        try {
            if ($request->jenis === 'masuk') {
                $idPembayaran = null;

                // Jika bendahara memilih tagihan iuran anggota (Pembayaran Tunai)
                if ($request->filled('id_iuran')) {
                    $iuran = DB::table('iuran')->where('id_iuran', $request->id_iuran)->first();
                    
                    // Cegah pembayaran ganda (NFR-010)
                    if ($iuran->status === 'lunas') {
                        return response()->json(['status' => false, 'message' => 'Iuran periode ini sudah lunas!'], 422);
                    }

                    $idPembayaran = DB::table('pembayaran')->insertGetId([
                        'id_iuran' => $iuran->id_iuran,
                        'id_verifikator' => $user->id_pengguna,
                        'metode' => 'tunai',
                        'nominal' => $request->nominal,
                        'tanggal' => $tanggal,
                        'status_verifikasi' => 'disetujui',
                        'waktu_verifikasi' => now(),
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);

                    DB::table('iuran')->where('id_iuran', $iuran->id_iuran)->update([
                        'status' => 'lunas',
                        'updated_at' => now(),
                    ]);
                }

                DB::table('kas_masuk')->insert([
                    'id_pembayaran' => $idPembayaran,
                    'tanggal' => $tanggal,
                    'nominal' => $request->nominal,
                    'sumber' => $idPembayaran ? 'Iuran Tunai' : 'Pemasukan Lain',
                    'keterangan' => $request->keterangan,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            } else {
                // Catat Kas Keluar
                DB::table('kas_keluar')->insert([
                    'id_pencatat' => $user->id_pengguna,
                    'tanggal' => $tanggal,
                    'nominal' => $request->nominal,
                    'keterangan' => $request->keterangan,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }

            DB::commit();
            return response()->json([
                'status' => true,
                'message' => 'Transaksi kas berhasil disimpan!',
            ], 201);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['status' => false, 'message' => 'Gagal menyimpan: ' . $e->getMessage()], 500);
        }
    }

    // Layar 6 Figma: Riwayat & Laporan Keuangan (Filter Mingguan / Bulanan)
    public function laporan(Request $request)
    {
        $filter = $request->query('filter', 'mingguan'); // 'mingguan' atau 'bulanan'

        $startDate = $filter === 'bulanan' ? now()->startOfMonth()->toDateString() : now()->startOfWeek()->toDateString();
        $endDate = $filter === 'bulanan' ? now()->endOfMonth()->toDateString() : now()->endOfWeek()->toDateString();

        $totalMasuk = DB::table('kas_masuk')
            ->whereBetween('tanggal', [$startDate, $endDate])
            ->sum('nominal');

        $totalKeluar = DB::table('kas_keluar')
            ->whereBetween('tanggal', [$startDate, $endDate])
            ->sum('nominal');

        $masuk = DB::table('kas_masuk')
            ->whereBetween('tanggal', [$startDate, $endDate])
            ->select('id_kas_masuk as id', DB::raw("'masuk' as tipe"), 'sumber as judul', 'keterangan', 'nominal', 'tanggal', 'created_at');

        $riwayat = DB::table('kas_keluar')
            ->whereBetween('tanggal', [$startDate, $endDate])
            ->select('id_kas_keluar as id', DB::raw("'keluar' as tipe"), 'keterangan as judul', 'keterangan', 'nominal', 'tanggal', 'created_at')
            ->unionAll($masuk)
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'status' => true,
            'filter' => $filter,
            'periode_tanggal' => "$startDate s/d $endDate",
            'ringkasan' => [
                'total_masuk' => (int) $totalMasuk,
                'total_keluar' => (int) $totalKeluar,
                'selisih' => (int) ($totalMasuk - $totalKeluar),
            ],
            'riwayat' => $riwayat,
        ], 200);
    }
}