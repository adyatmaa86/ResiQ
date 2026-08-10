<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\PetugasController;
use App\Http\Controllers\PickupRequestController;
use App\Http\Controllers\RewardAdminController;
use App\Http\Controllers\RiwayatPenjemputanController;
use App\Http\Controllers\WasteCategoryController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('landing');
})->name('landing');

Route::middleware('guest')->group(function () {
    Route::get('/adyt', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/adyt', [AuthController::class, 'login'])->name('login.submit');
});

Route::post('/logout', [AuthController::class, 'logout'])->name('logout')->middleware('auth');

Route::middleware('auth')->group(function () {
    Route::get('/dashboard', [\App\Http\Controllers\DashboardController::class, 'index'])->name('dashboard');
    Route::get('/permintaan-masuk', [PickupRequestController::class, 'index'])->name('permintaan.masuk');
    Route::get('/sedang-berlangsung', [\App\Http\Controllers\StatistikController::class, 'sedangBerlangsung'])->name('sedang.berlangsung');
    Route::get('/selesai-hari-ini', [\App\Http\Controllers\StatistikController::class, 'selesaiHariIni'])->name('selesai.hari.ini');
    Route::get('/petugas', [PetugasController::class, 'index'])->name('petugas.index');
    Route::post('/petugas', [PetugasController::class, 'store'])->name('petugas.store');
    Route::put('/petugas/{id}', [PetugasController::class, 'update'])->name('petugas.update');
    Route::delete('/petugas/{id}', [PetugasController::class, 'destroy'])->name('petugas.destroy');
    Route::get('/total-sampah', [\App\Http\Controllers\StatistikController::class, 'totalSampah'])->name('total.sampah');

    Route::post('/permintaan/{id}/verifikasi', [PickupRequestController::class, 'verify'])->name('permintaan.verifikasi');
    Route::post('/permintaan/{id}/tolak', [PickupRequestController::class, 'reject'])->name('permintaan.tolak');

    // Waste Categories (Tambah Barang)
    Route::get('/tambah-barang', [WasteCategoryController::class, 'index'])->name('waste-categories.index');
    Route::post('/tambah-barang', [WasteCategoryController::class, 'store'])->name('waste-categories.store');
    Route::get('/tambah-barang/{wasteCategory}/json', [WasteCategoryController::class, 'show'])->name('waste-categories.show');
    Route::post('/tambah-barang/{wasteCategory}', [WasteCategoryController::class, 'update'])->name('waste-categories.update');
    Route::delete('/tambah-barang/{wasteCategory}', [WasteCategoryController::class, 'destroy'])->name('waste-categories.destroy');

    // Riwayat Penjemputan
    Route::get('/riwayat-penjemputan', [RiwayatPenjemputanController::class, 'index'])->name('riwayat-penjemputan.index');
    Route::delete('/riwayat-penjemputan/{id}', [RiwayatPenjemputanController::class, 'destroy'])->name('riwayat-penjemputan.destroy');

    // Program Loyalitas - Kelola Hadiah
    Route::get('/program-loyalitas', [RewardAdminController::class, 'index'])->name('rewards.index');
    Route::post('/program-loyalitas', [RewardAdminController::class, 'store'])->name('rewards.store');
    Route::get('/program-loyalitas/{reward}/json', [RewardAdminController::class, 'show'])->name('rewards.show');
    Route::post('/program-loyalitas/{reward}', [RewardAdminController::class, 'update'])->name('rewards.update');
    Route::delete('/program-loyalitas/{reward}', [RewardAdminController::class, 'destroy'])->name('rewards.destroy');
});

