<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PembayaranController extends Controller
{
    // Layar 8 Figma: Anggota Unggah Bukti Pembayaran QRIS
    public function uploadQris(Request $request)
    {
        $user = $request->user();

        $request->validate([
            'id_iuran' => 'required|exists:iuran,id_iuran',
            'nominal' => 'required|numeric|min:100',
            'bukti_pembayaran' => 'required|image|mimes:jpg,jpeg,png|max:5120', // Maks 5MB (NFR-007)
        ]);

        $iuran = DB::table('iuran')->where('id_iuran', $request->id_iuran)->first();
        if ($iuran->status === 'lunas') {
            return response()->json(['status' => false, 'message' => 'Tagihan iuran ini sudah lunas.'], 422);
        }

        // Simpan file gambar ke storage/app/public/bukti_qris
        $path = $request->file('bukti_pembayaran')->store('bukti_qris', 'public');

        DB::beginTransaction();
        try {
            $idPembayaran = DB::table('pembayaran')->insertGetId([
                'id_iuran' => $iuran->id_iuran,
                'metode' => 'QRIS',
                'nominal' => $request->nominal,
                'tanggal' => now()->toDateString(),
                'bukti_pembayaran' => $path,
                'status_verifikasi' => 'menunggu verifikasi',
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            DB::table('iuran')->where('id_iuran', $iuran->id_iuran)->update([
                'status' => 'menunggu verifikasi',
                'updated_at' => now(),
            ]);

            // Kirim notifikasi ke semua admin (FR-016)
            $adminList = DB::table('pengguna')->where('peran', 'admin')->get();
            foreach ($adminList as $admin) {
                DB::table('notifikasi')->insert([
                    'id_penerima' => $admin->id_pengguna,
                    'jenis' => 'bukti baru',
                    'pesan' => "{$user->name} mengunggah bukti pembayaran QRIS untuk {$iuran->periode}.",
                    'waktu' => now(),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }

            DB::commit();
            return response()->json([
                'status' => true,
                'message' => 'Bukti pembayaran berhasil dikirim, menunggu verifikasi admin.',
                'id_pembayaran' => $idPembayaran,
            ], 201);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['status' => false, 'message' => 'Gagal mengunggah bukti: ' . $e->getMessage()], 500);
        }
    }

    // Layar 4 Figma: Detail Bukti QRIS yang akan diverifikasi
    public function show($id)
    {
        $data = DB::table('pembayaran')
            ->join('iuran', 'pembayaran.id_iuran', '=', 'iuran.id_iuran')
            ->join('pengguna', 'iuran.id_anggota', '=', 'pengguna.id_pengguna')
            ->where('pembayaran.id_pembayaran', $id)
            ->select(
                'pembayaran.*',
                'iuran.periode',
                'pengguna.name as nama_mahasiswa',
                'pengguna.nim'
            )
            ->first();

        if (!$data) {
            return response()->json(['status' => false, 'message' => 'Data pembayaran tidak ditemukan'], 404);
        }

        // Ubah path menjadi URL lengkap agar bisa langsung ditampilkan Image.network() di Flutter
        $data->bukti_url = $data->bukti_pembayaran ? asset('storage/' . $data->bukti_pembayaran) : null;

        return response()->json([
            'status' => true,
            'data' => $data,
        ], 200);
    }

    // Layar 4 Figma: Tombol Setujui (ACC) atau Tolak
    public function verifikasi(Request $request, $id)
    {
        $user = $request->user();
        if ($user->peran !== 'admin') {
            return response()->json(['status' => false, 'message' => 'Hanya admin yang dapat memverifikasi'], 403);
        }

        $request->validate([
            'aksi' => 'required|in:setujui,tolak',
            'alasan_penolakan' => 'required_if:aksi,tolak|nullable|string',
        ]);

        $pembayaran = DB::table('pembayaran')->where('id_pembayaran', $id)->first();
        if (!$pembayaran) {
            return response()->json(['status' => false, 'message' => 'Pembayaran tidak ditemukan'], 404);
        }

        // Cegah verifikasi ganda (NFR-009)
        if ($pembayaran->status_verifikasi === 'disetujui') {
            return response()->json(['status' => false, 'message' => 'Pembayaran ini sudah pernah disetujui sebelumnya!'], 422);
        }

        $iuran = DB::table('iuran')->where('id_iuran', $pembayaran->id_iuran)->first();

        DB::beginTransaction();
        try {
            if ($request->aksi === 'setujui') {
                DB::table('pembayaran')->where('id_pembayaran', $id)->update([
                    'id_verifikator' => $user->id_pengguna,
                    'status_verifikasi' => 'disetujui',
                    'waktu_verifikasi' => now(),
                    'updated_at' => now(),
                ]);

                DB::table('iuran')->where('id_iuran', $iuran->id_iuran)->update([
                    'status' => 'lunas',
                    'updated_at' => now(),
                ]);

                // Otomatis masukkan ke kas_masuk (FR-014)
                $anggota = DB::table('pengguna')->where('id_pengguna', $iuran->id_anggota)->first();
                DB::table('kas_masuk')->insert([
                    'id_pembayaran' => $pembayaran->id_pembayaran,
                    'tanggal' => now()->toDateString(),
                    'nominal' => $pembayaran->nominal,
                    'sumber' => 'Iuran QRIS Terverifikasi',
                    'keterangan' => "{$anggota->name} ({$iuran->periode})",
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                DB::table('notifikasi')->insert([
                    'id_penerima' => $iuran->id_anggota,
                    'jenis' => 'pembayaran disetujui',
                    'pesan' => "Pembayaran QRIS Anda untuk {$iuran->periode} telah disetujui admin.",
                    'waktu' => now(),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            } else {
                // Tolak Pembayaran
                DB::table('pembayaran')->where('id_pembayaran', $id)->update([
                    'id_verifikator' => $user->id_pengguna,
                    'status_verifikasi' => 'ditolak',
                    'alasan_penolakan' => $request->alasan_penolakan,
                    'waktu_verifikasi' => now(),
                    'updated_at' => now(),
                ]);

                DB::table('iuran')->where('id_iuran', $iuran->id_iuran)->update([
                    'status' => 'ditolak',
                    'updated_at' => now(),
                ]);

                DB::table('notifikasi')->insert([
                    'id_penerima' => $iuran->id_anggota,
                    'jenis' => 'pembayaran ditolak',
                    'pesan' => "Pembayaran QRIS ({$iuran->periode}) ditolak: {$request->alasan_penolakan}",
                    'waktu' => now(),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }

            DB::commit();
            return response()->json([
                'status' => true,
                'message' => $request->aksi === 'setujui' ? 'Pembayaran berhasil disetujui (ACC)!' : 'Pembayaran ditolak.',
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['status' => false, 'message' => 'Terjadi kesalahan: ' . $e->getMessage()], 500);
        }
    }
}