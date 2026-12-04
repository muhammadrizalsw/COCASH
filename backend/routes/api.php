<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\TransaksiController;
use App\Http\Controllers\Api\PembayaranController;
use App\Http\Controllers\Api\AnggotaController;

// Publik
Route::post('/login', [AuthController::class, 'login']);

// Terproteksi Sanctum
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/dashboard', [DashboardController::class, 'index']);

    // Anggota & Pengingat
    Route::get('/anggota', [AnggotaController::class, 'index']);
    Route::post('/notifikasi/pengingat', [AnggotaController::class, 'kirimPengingat']);
    Route::get('/notifikasi', [AnggotaController::class, 'notifikasi']);

    // Kas Masuk, Kas Keluar & Laporan
    Route::post('/transaksi', [TransaksiController::class, 'store']);
    Route::get('/laporan', [TransaksiController::class, 'laporan']);

    // Pembayaran QRIS & Verifikasi
    Route::post('/pembayaran/qris', [PembayaranController::class, 'uploadQris']);
    Route::get('/pembayaran/{id}', [PembayaranController::class, 'show']);
    Route::post('/pembayaran/{id}/verifikasi', [PembayaranController::class, 'verifikasi']);
}); 