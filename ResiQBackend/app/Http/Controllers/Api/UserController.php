<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UserController extends Controller
{
    public function profile(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'success' => true,
            'user' => [
                'id' => $user->id,
                'nama' => $user->nama,
                'surel' => $user->surel,
                'peran' => $user->peran,
                'alamat' => $user->alamat,
                'saldo_poin' => $user->saldo_poin,
                'nomor_hp' => $user->nomor_hp,
                'jenis_tempat_tinggal' => $user->jenis_tempat_tinggal,
            ],
        ]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'nama' => ['sometimes', 'string', 'max:255'],
            'nomor_hp' => ['sometimes', 'string'],
            'alamat' => ['sometimes', 'string'],
            'jenis_tempat_tinggal' => ['sometimes', 'string'],
        ]);

        $user->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui.',
            'user' => [
                'id' => $user->id,
                'nama' => $user->nama,
                'surel' => $user->surel,
                'peran' => $user->peran,
                'alamat' => $user->alamat,
                'saldo_poin' => $user->saldo_poin,
                'nomor_hp' => $user->nomor_hp,
                'jenis_tempat_tinggal' => $user->jenis_tempat_tinggal,
            ],
        ]);
    }

    public function updatePassword(Request $request): JsonResponse
    {
        $request->validate([
            'kata_sandi_lama' => ['required', 'string'],
            'kata_sandi_baru' => ['required', 'string', 'min:6'],
        ]);

        $user = $request->user();

        if (!Hash::check($request->kata_sandi_lama, $user->kata_sandi)) {
            return response()->json([
                'success' => false,
                'message' => 'Kata sandi lama salah.',
            ], 422);
        }

        $user->update([
            'kata_sandi' => Hash::make($request->kata_sandi_baru),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi berhasil diperbarui.',
        ]);
    }

    public function dashboard(Request $request): JsonResponse
    {
        $user = $request->user();

        $totalScans = $user->scans()->count();
        $totalPickups = $user->pickupRequests()->count();
        $pendingPickups = $user->pickupRequests()->where('status', 'menunggu')->count();

        return response()->json([
            'success' => true,
            'dashboard' => [
                'saldo_poin' => $user->saldo_poin,
                'total_scans' => $totalScans,
                'total_pickups' => $totalPickups,
                'pending_pickups' => $pendingPickups,
            ],
        ]);
    }
}
