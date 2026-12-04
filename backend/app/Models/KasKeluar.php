<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class KasKeluar extends Model
{
    protected $table = 'kas_keluar';

    protected $primaryKey = 'id_kas_keluar';

    public $timestamps = false;

    protected $fillable = [
        'nominal',
        'keterangan',
        'tanggal',
        'id_pencatat',
    ];
}
