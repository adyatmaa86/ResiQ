<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class PetugasController extends Controller
{
    public function index(): View
    {
        $petugas = User::where('peran', 'petugas')->get();

        return view('petugas', compact('petugas'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama'                 => ['required', 'string', 'max:255'],
            'surel'                => ['required', 'email', 'unique:users,surel'],
            'kata_sandi'           => ['required', 'string', 'min:6'],
            'nomor_hp'             => ['required', 'string'],
            'alamat'               => ['required', 'string'],
            'jenis_tempat_tinggal' => ['required', 'string'],
        ]);

        User::create([
            'nama'                 => $validated['nama'],
            'surel'                => $validated['surel'],
            'kata_sandi'           => bcrypt($validated['kata_sandi']),
            'peran'                => 'petugas',
            'nomor_hp'             => $validated['nomor_hp'],
            'alamat'               => $validated['alamat'],
            'jenis_tempat_tinggal' => $validated['jenis_tempat_tinggal'],
            'saldo_poin'           => 0,
            'email_verified_at'    => now(),
        ]);

        if ($request->expectsJson()) {
            return response()->json(['success' => true, 'message' => 'Petugas berhasil ditambahkan.']);
        }

        return redirect()->route('petugas.index')->with('success', 'Petugas berhasil ditambahkan.');
    }

    public function update(Request $request, int $id)
    {
        $petugas = User::where('peran', 'petugas')->findOrFail($id);

        $validated = $request->validate([
            'nama'                 => ['required', 'string', 'max:255'],
            'surel'                => ['required', 'email', 'unique:users,surel,' . $petugas->id],
            'nomor_hp'             => ['required', 'string'],
            'alamat'               => ['required', 'string'],
            'jenis_tempat_tinggal' => ['required', 'string'],
        ]);

        $petugas->update([
            'nama'                 => $validated['nama'],
            'surel'                => $validated['surel'],
            'nomor_hp'             => $validated['nomor_hp'],
            'alamat'               => $validated['alamat'],
            'jenis_tempat_tinggal' => $validated['jenis_tempat_tinggal'],
        ]);

        if ($request->expectsJson()) {
            return response()->json(['success' => true, 'message' => 'Petugas berhasil diperbarui.']);
        }

        return redirect()->route('petugas.index')->with('success', 'Petugas berhasil diperbarui.');
    }

    public function destroy(int $id): RedirectResponse
    {
        $petugas = User::where('peran', 'petugas')->findOrFail($id);
        $petugas->delete();

        return redirect()->route('petugas.index')->with('success', 'Petugas berhasil dihapus.');
    }
}
