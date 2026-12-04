<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AnggotaController extends Controller
{
    // Layar 3 Figma: Data Anggota & Status Iuran
    public function index(Request $request)
    {
        $periode = $request->query('periode', 'Minggu ke-10');

        $daftarAnggota = DB::table('pengguna')
            ->leftJoin('iuran', function ($join) use ($periode) {
                $join->on('pengguna.id_pengguna', '=', 'iuran.id_anggota')
                     ->where('iuran.periode', '=', $periode);
            })
            ->leftJoin('pembayaran', function ($join) {
                $join->on('iuran.id_iuran', '=', 'pembayaran.id_iuran')
                     ->where('pembayaran.status_verifikasi', '=', 'menunggu verifikasi');
            })
            ->where('pengguna.peran', 'pengguna')
            ->select(
                'pengguna.id_pengguna',
                'pengguna.name as nama',
                'pengguna.nim',
                'iuran.id_iuran',
                DB::raw("COALESCE(iuran.status, 'belum membayar') as status_iuran"),
                'pembayaran.id_pembayaran as id_pembayaran_menunggu'
            )
            ->orderBy('pengguna.name')
            ->get();

        // Hitung statistik kartu atas (Lunas, Menunggu, Belum Bayar)
        $lunas = $daftarAnggota->where('status_iuran', 'lunas')->count();
        $menunggu = $daftarAnggota->where('status_iuran', 'menunggu verifikasi')->count();
        $belumBayar = $daftarAnggota->whereIn('status_iuran', ['belum membayar', 'ditolak'])->count();

        return response()->json([
            'status' => true,
            'periode' => $periode,
            'statistik' => [
                'total_mahasiswa' => $daftarAnggota->count(),
                'lunas' => $lunas,
                'menunggu' => $menunggu,
                'belum_bayar' => $belumBayar,
            ],
            'anggota' => $daftarAnggota,
        ], 200);
    }

    // Layar 3 Figma: Tombol "Kirim Pengingat"
    public function kirimPengingat(Request $request)
    {
        $periode = $request->input('periode', 'Minggu ke-10');

        $belumBayar = DB::table('iuran')
            ->where('periode', $periode)
            ->whereIn('status', ['belum membayar', 'ditolak'])
            ->get();

        if ($belumBayar->isEmpty()) {
            return response()->json([
                'status' => true,
                'message' => 'Semua anggota sudah melunasi iuran periode ini!',
            ], 200);
        }

        foreach ($belumBayar as $item) {
            DB::table('notifikasi')->insert([
                'id_penerima' => $item->id_anggota,
                'jenis' => 'pengingat iuran',
                'pesan' => "Pengingat: Anda belum membayar iuran kas kelas untuk {$periode} sebesar Rp " . number_format($item->nominal, 0, ',', '.'),
                'waktu' => now(),
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        return response()->json([
            'status' => true,
            'message' => 'Pengingat berhasil dikirim ke ' . $belumBayar->count() . ' anggota.',
        ], 200);
    }

    // Ikon Lonceng Header: Ambil daftar notifikasi user
    public function notifikasi(Request $request)
    {
        $list = DB::table('notifikasi')
            ->where('id_penerima', $request->user()->id_pengguna)
            ->orderByDesc('waktu')
            ->get();

        return response()->json([
            'status' => true,
            'notifikasi' => $list,
        ], 200);
    }
}