<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Laporan extends Model
{
    protected $table = 'laporan';
    protected $primaryKey = 'id_laporan';
    public $timestamps = false;

    protected $fillable = [
        'periode',
        'total_masuk',
        'total_keluar',
        'saldo_akhir',
        'generated_by',
        'created_at',
    ];
}