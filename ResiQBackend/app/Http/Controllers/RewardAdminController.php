<?php

namespace App\Http\Controllers;

use App\Models\Reward;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;

class RewardAdminController extends Controller
{
    public function index(Request $request): View
    {
        $search = $request->query('q');

        $rewards = Reward::when($search, fn ($q) => $q
                ->where('nama', 'like', "%{$search}%")
                ->orWhere('deskripsi', 'like', "%{$search}%")
                ->orWhere('mitra', 'like', "%{$search}%")
            )
            ->orderBy('id')
            ->paginate(10)
            ->withQueryString();

        $totalRewards = Reward::count();

        return view('rewards', compact('rewards', 'search', 'totalRewards'));
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'nama'       => ['required', 'string', 'max:255'],
            'deskripsi'  => ['required', 'string', 'max:500'],
            'biaya_poin' => ['required', 'integer', 'min:1'],
            'stok'       => ['required', 'integer', 'min:0'],
            'mitra'      => ['nullable', 'string', 'max:255'],
            'kategori'   => ['required', 'string', 'in:Sembako,Voucher,Perabot'],
            'foto'       => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:3072'],
        ]);

        if ($request->hasFile('foto')) {
            $validated['foto'] = $request->file('foto')->store('rewards', 'public');
        } else {
            unset($validated['foto']);
        }

        Reward::create($validated);

        return redirect()->route('rewards.index')
            ->with('success', 'Hadiah berhasil ditambahkan.');
    }

    public function show(Reward $reward): JsonResponse
    {
        return response()->json([
            'id'         => $reward->id,
            'nama'       => $reward->nama,
            'deskripsi'  => $reward->deskripsi,
            'biaya_poin' => $reward->biaya_poin,
            'stok'       => $reward->stok,
            'mitra'      => $reward->mitra,
            'kategori'   => $reward->kategori,
            'foto_url'   => $reward->foto
                ? Storage::disk('public')->url($reward->foto)
                : null,
        ]);
    }

    public function update(Request $request, Reward $reward): RedirectResponse
    {
        $validated = $request->validate([
            'nama'       => ['required', 'string', 'max:255'],
            'deskripsi'  => ['required', 'string', 'max:500'],
            'biaya_poin' => ['required', 'integer', 'min:1'],
            'stok'       => ['required', 'integer', 'min:0'],
            'mitra'      => ['nullable', 'string', 'max:255'],
            'kategori'   => ['required', 'string', 'in:Sembako,Voucher,Perabot'],
            'foto'       => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:3072'],
        ]);

        if ($request->hasFile('foto')) {
            if ($reward->foto) {
                Storage::disk('public')->delete($reward->foto);
            }
            $validated['foto'] = $request->file('foto')->store('rewards', 'public');
        } elseif ($request->boolean('hapus_foto') && $reward->foto) {
            Storage::disk('public')->delete($reward->foto);
            $validated['foto'] = null;
        } else {
            unset($validated['foto']);
        }

        $reward->update($validated);

        return redirect()->route('rewards.index')
            ->with('success', 'Hadiah berhasil diperbarui.');
    }

    public function destroy(Reward $reward): RedirectResponse
    {
        if ($reward->foto) {
            Storage::disk('public')->delete($reward->foto);
        }
        $reward->delete();

        return redirect()->route('rewards.index')
            ->with('success', 'Hadiah berhasil dihapus.');
    }
}
