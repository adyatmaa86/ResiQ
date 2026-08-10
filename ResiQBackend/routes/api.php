<?php

use App\Http\Controllers\Api\AiController;
use App\Http\Controllers\Api\EducationController;
use App\Http\Controllers\Api\PickupController;
use App\Http\Controllers\Api\PointController;
use App\Http\Controllers\Api\RedemptionController;
use App\Http\Controllers\Api\RewardController;
use App\Http\Controllers\Api\ScanController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\WasteCategoryController;
use App\Http\Controllers\AuthController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'apiLogin'])->middleware('throttle:10,1');
Route::post('/register', [AuthController::class, 'apiRegister'])->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'apiLogout']);

    // User
    Route::get('/user/profile', [UserController::class, 'profile']);
    Route::put('/user/profile', [UserController::class, 'updateProfile']);
    Route::put('/user/password', [UserController::class, 'updatePassword']);
    Route::get('/user/dashboard', [UserController::class, 'dashboard']);

    // Waste Categories
    Route::get('/waste-categories', [WasteCategoryController::class, 'index']);
    Route::get('/waste-categories/{id}', [WasteCategoryController::class, 'show']);

    // Scans
    Route::get('/scans', [ScanController::class, 'index']);
    Route::post('/scans', [ScanController::class, 'store']);
    Route::get('/scans/{id}', [ScanController::class, 'show']);
    Route::delete('/scans/{id}', [ScanController::class, 'destroy']);

    // Pickup Requests
    Route::get('/pickup-requests', [PickupController::class, 'index']);
    Route::post('/pickup-requests', [PickupController::class, 'store']);
    Route::get('/pickup-requests/{id}', [PickupController::class, 'show']);
    Route::put('/pickup-requests/{id}/status', [PickupController::class, 'updateStatus']);
    Route::post('/pickup-requests/{id}/status', [PickupController::class, 'updateStatus']); // Flutter POST alias
    Route::put('/pickup-requests/{id}/lokasi-petugas', [PickupController::class, 'updatePetugasLocation']);
    Route::post('/pickup-requests/{id}/lokasi-petugas', [PickupController::class, 'updatePetugasLocation']); // Flutter POST alias
    Route::put('/pickup-requests/{id}/assign', [PickupController::class, 'assign']);
    Route::post('/pickup-requests/{id}/assign', [PickupController::class, 'assign']); // Flutter POST alias

    // Rewards
    Route::get('/rewards', [RewardController::class, 'index']);
    Route::get('/rewards/{id}', [RewardController::class, 'show']);

    // Redemptions
    Route::get('/redemptions', [RedemptionController::class, 'index']);
    Route::post('/redemptions', [RedemptionController::class, 'store']);

    // Points
    Route::get('/point-transactions', [PointController::class, 'index']);

    // Education
    Route::get('/education-contents', [EducationController::class, 'index']);
    Route::get('/education-contents/{id}', [EducationController::class, 'show']);

    // AI Chat (proxy ke Gemini — API key aman di backend .env)
    Route::post('/ai/chat', [AiController::class, 'chat']);
});
