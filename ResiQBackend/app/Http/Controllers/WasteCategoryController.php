<?php

namespace App\Http\Controllers;

use App\Models\WasteCategory;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;

class WasteCategoryController extends Controller
{
    public function index(Request $request): View
    {
        $search = $request->query('q');

        $categories = WasteCategory::when($search, fn ($q) => $q
                ->where('nama_kelas', 'like', "%{$search}%")
                ->orWhere('deskripsi', 'like', "%{$search}%")
            )
            ->orderBy('id')
            ->paginate(10)
            ->withQueryString();

        $totalCategories = WasteCategory::count();

        return view('waste-categories', compact('categories', 'search', 'totalCategories'));
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'nama_kelas'         => ['required', 'string', 'max:255'],
            'deskripsi'          => ['required', 'string', 'max:255'],
            'poin_per_kilogram'  => ['required', 'integer', 'min:0'],
            'panduan_penanganan' => ['required', 'string', 'max:500'],
            'foto'               => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:3072'],
        ]);

        if ($request->hasFile('foto')) {
            $validated['foto'] = $request->file('foto')->store('waste-categories', 'public');
        } else {
            unset($validated['foto']);
        }

        WasteCategory::create($validated);

        return redirect()->route('waste-categories.index')
            ->with('success', 'Jenis sampah berhasil ditambahkan.');
    }

    public function show(WasteCategory $wasteCategory): JsonResponse
    {
        return response()->json([
            'id'                 => $wasteCategory->id,
            'nama_kelas'         => $wasteCategory->nama_kelas,
            'deskripsi'          => $wasteCategory->deskripsi,
            'poin_per_kilogram'  => $wasteCategory->poin_per_kilogram,
            'panduan_penanganan' => $wasteCategory->panduan_penanganan,
            'foto_url'           => $wasteCategory->foto
                ? Storage::disk('public')->url($wasteCategory->foto)
                : null,
        ]);
    }

    public function update(Request $request, WasteCategory $wasteCategory): RedirectResponse
    {
        $validated = $request->validate([
            'nama_kelas'         => ['required', 'string', 'max:255'],
            'deskripsi'          => ['required', 'string', 'max:255'],
            'poin_per_kilogram'  => ['required', 'integer', 'min:0'],
            'panduan_penanganan' => ['required', 'string', 'max:500'],
            'foto'               => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:3072'],
        ]);

        if ($request->hasFile('foto')) {
            if ($wasteCategory->foto) {
                Storage::disk('public')->delete($wasteCategory->foto);
            }
            $validated['foto'] = $request->file('foto')->store('waste-categories', 'public');
        } elseif ($request->boolean('hapus_foto') && $wasteCategory->foto) {
            Storage::disk('public')->delete($wasteCategory->foto);
            $validated['foto'] = null;
        } else {
            unset($validated['foto']);
        }

        $wasteCategory->update($validated);

        return redirect()->route('waste-categories.index')
            ->with('success', 'Jenis sampah berhasil diperbarui.');
    }

    public function destroy(WasteCategory $wasteCategory): RedirectResponse
    {
        if ($wasteCategory->foto) {
            Storage::disk('public')->delete($wasteCategory->foto);
        }
        $wasteCategory->delete();

        return redirect()->route('waste-categories.index')
            ->with('success', 'Jenis sampah berhasil dihapus.');
    }
}
