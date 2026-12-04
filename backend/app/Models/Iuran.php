<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Iuran extends Model
{
    protected $table = 'iuran';

    protected $primaryKey = 'id_iuran';

    public $timestamps = false;

    protected $fillable = [
        'id_anggota',
        'periode',
        'nominal',
        'status',
        'tanggal_bayar',
    ];

    public function pengguna()
    {
        return $this->belongsTo(User::class, 'id_anggota', 'id_pengguna');
    }
}
