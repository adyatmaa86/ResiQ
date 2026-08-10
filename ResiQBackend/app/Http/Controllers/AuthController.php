<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AuthController extends Controller
{
    /**
     * Show the admin login page.
     */
    public function showLogin(): View
    {
        return view('login');
    }

    /**
     * Authenticate an admin account.
     */
    public function login(Request $request): RedirectResponse
    {
        $request->validate([
            'surel'      => ['required', 'email'],
            'kata_sandi' => ['required'],
        ]);

        $remember = $request->boolean('remember');

        $user = \App\Models\User::where('surel', $request->surel)->first();

        if (! $user || ! \Illuminate\Support\Facades\Hash::check($request->kata_sandi, $user->kata_sandi)) {
            return back()->withErrors([
                'surel' => 'Surel atau kata sandi salah.',
            ])->onlyInput('surel');
        }

        if (! $user->hasPeran('admin')) {
            return back()->withErrors([
                'surel' => 'Akun ini tidak memiliki akses sebagai admin.',
            ])->onlyInput('surel');
        }

        Auth::login($user, $remember);
        $request->session()->regenerate();

        return redirect()->intended(route('dashboard'));
    }

    /**
     * Authenticate a mobile/frontend user account.
     */
    public function apiLogin(Request $request): \Illuminate\Http\JsonResponse
    {
        $request->validate([
            'surel'      => ['required', 'email'],
            'kata_sandi' => ['required'],
        ]);

        $user = \App\Models\User::where('surel', $request->surel)->first();

        if (! $user || ! \Illuminate\Support\Facades\Hash::check($request->kata_sandi, $user->kata_sandi)) {
            return response()->json([
                'success' => false,
                'message' => 'Surel atau kata sandi salah.',
            ], 401);
        }

        if (! in_array($user->peran, ['pengguna', 'petugas'])) {
            return response()->json([
                'success' => false,
                'message' => 'Akun ini tidak memiliki akses sebagai pengguna atau petugas.',
            ], 403);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Berhasil masuk.',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'nama' => $user->nama,
                'surel' => $user->surel,
                'peran' => $user->peran,
                'alamat' => $user->alamat,
                'saldo_poin' => $user->saldo_poin,
            ]
        ]);
    }

    /**
     * Register a new user account.
     */
    public function apiRegister(Request $request): \Illuminate\Http\JsonResponse
    {
        $request->validate([
            'nama'                 => ['required', 'string', 'max:255'],
            'surel'                => ['required', 'string', 'email', 'max:255', 'unique:users'],
            'kata_sandi'           => ['required', 'string', 'min:6'],
            'nomor_hp'             => ['required', 'string'],
            'alamat'               => ['required', 'string'],
            'jenis_tempat_tinggal' => ['required', 'string'],
        ]);

        $user = \App\Models\User::create([
            'nama'                 => $request->nama,
            'surel'                => $request->surel,
            'kata_sandi'           => \Illuminate\Support\Facades\Hash::make($request->kata_sandi),
            'peran'                => 'pengguna',
            'nomor_hp'             => $request->nomor_hp,
            'alamat'               => $request->alamat,
            'jenis_tempat_tinggal' => $request->jenis_tempat_tinggal,
            'saldo_poin'           => 0,
            'email_verified_at'    => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Registrasi berhasil.',
            'user' => [
                'id' => $user->id,
                'nama' => $user->nama,
                'surel' => $user->surel,
                'peran' => $user->peran,
                'alamat' => $user->alamat,
                'saldo_poin' => $user->saldo_poin,
            ]
        ], 201);
    }

    /**
     * Log the mobile/frontend user out.
     */
    public function apiLogout(Request $request): \Illuminate\Http\JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Berhasil keluar.',
        ]);
    }

    /**
     * Log the current user out.
     */
    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();

        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}
