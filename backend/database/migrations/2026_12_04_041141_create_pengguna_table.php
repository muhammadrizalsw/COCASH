<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('pengguna', function (Blueprint $table) {
            $table->id('id_pengguna');
            $table->string('name');
            $table->string('nim')->unique();
            $table->string('kelas');
            $table->string('peran');
            $table->string('password_hash');
            $table->timestamp('created_at')->nullable();
        });
    }
};
