<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('iuran', function (Blueprint $table) {
            $table->id('id_iuran');
            $table->foreignId('id_anggota')->constrained('pengguna', 'id_pengguna');
            $table->string('periode');
            $table->decimal('nominal', 12, 2);
            $table->string('status')->default('belum membayar');
            $table->date('tanggal_bayar')->nullable();
            $table->timestamps();

            $table->index(['id_anggota', 'periode']);
        });

        Schema::create('pembayaran', function (Blueprint $table) {
            $table->id('id_pembayaran');
            $table->foreignId('id_iuran')->constrained('iuran', 'id_iuran');
            $table->foreignId('id_verifikator')->nullable()->constrained('pengguna', 'id_pengguna');
            $table->string('metode');
            $table->decimal('nominal', 12, 2);
            $table->date('tanggal')->nullable();
            $table->string('bukti_pembayaran')->nullable();
            $table->string('status_verifikasi')->default('menunggu verifikasi');
            $table->text('alasan_penolakan')->nullable();
            $table->timestamp('waktu_verifikasi')->nullable();
            $table->timestamps();
        });

        Schema::create('kas_masuk', function (Blueprint $table) {
            $table->id('id_kas_masuk');
            $table->foreignId('id_pembayaran')->nullable()->constrained('pembayaran', 'id_pembayaran')->nullOnDelete();
            $table->date('tanggal');
            $table->decimal('nominal', 12, 2);
            $table->string('sumber');
            $table->string('keterangan');
            $table->timestamps();
        });

        Schema::create('kas_keluar', function (Blueprint $table) {
            $table->id('id_kas_keluar');
            $table->foreignId('id_pencatat')->constrained('pengguna', 'id_pengguna');
            $table->date('tanggal');
            $table->decimal('nominal', 12, 2);
            $table->string('keterangan');
            $table->timestamps();
        });

        Schema::create('notifikasi', function (Blueprint $table) {
            $table->id('id_notifikasi');
            $table->foreignId('id_penerima')->constrained('pengguna', 'id_pengguna')->cascadeOnDelete();
            $table->string('jenis');
            $table->text('pesan');
            $table->timestamp('waktu');
            $table->timestamps();
        });

        Schema::create('laporan', function (Blueprint $table) {
            $table->id('id_laporan');
            $table->string('periode');
            $table->decimal('total_masuk', 12, 2);
            $table->decimal('total_keluar', 12, 2);
            $table->decimal('saldo_akhir', 12, 2);
            $table->foreignId('generated_by')->nullable()->constrained('pengguna', 'id_pengguna')->nullOnDelete();
            $table->timestamp('created_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('laporan');
        Schema::dropIfExists('notifikasi');
        Schema::dropIfExists('kas_keluar');
        Schema::dropIfExists('kas_masuk');
        Schema::dropIfExists('pembayaran');
        Schema::dropIfExists('iuran');
    }
};
