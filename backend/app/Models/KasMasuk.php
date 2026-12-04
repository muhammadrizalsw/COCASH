<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class KasMasuk extends Model
{
    protected $table = 'kas_masuk';

    protected $primaryKey = 'id_kas_masuk';

    public $timestamps = false;

    protected $fillable = [
        'id_pembayaran',
        'sumber',
        'nominal',
        'keterangan',
        'tanggal',
    ];
}
