<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pembayaran extends Model
{
    protected $table = 'pembayaran';

    protected $primaryKey = 'id_pembayaran';

    public $timestamps = false;

    protected $fillable = [
        'id_iuran',
        'id_pengguna',
        'metode',
        'nominal',
        'bukti_pembayaran',
        'status_verifikasi',
        'alasan_penolakan',
        'id_verifikator',
        'waktu_verifikasi',
        'created_at',
    ];

    public function pengguna()
    {
        return $this->belongsTo(User::class, 'id_pengguna', 'id_pengguna');
    }

    public function iuran()
    {
        return $this->belongsTo(Iuran::class, 'id_iuran', 'id_iuran');
    }
}
