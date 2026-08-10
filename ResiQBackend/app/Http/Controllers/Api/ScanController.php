<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Scan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ScanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $scans = $request->user()
            ->scans()
            ->with('category')
            ->orderBy('waktu', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'scans' => $scans,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'category_id' => ['required', 'exists:waste_categories,id'],
            'url_citra' => ['nullable', 'file', 'image', 'max:5120'],
            'skor_keyakinan' => ['nullable', 'numeric', 'between:0,1'],
        ]);

        $urlCitra = null;
        if ($request->hasFile('url_citra') && $request->file('url_citra')->isValid()) {
            $urlCitra = $request->file('url_citra')->store('scans', 'public');
        }

        $scan = $request->user()->scans()->create([
            'category_id' => $request->category_id,
            'url_citra' => $urlCitra,
            'skor_keyakinan' => $request->skor_keyakinan ?? 0,
            'waktu' => now(),
        ]);

        $scan->load('category');

        return response()->json([
            'success' => true,
            'message' => 'Scan berhasil disimpan.',
            'scan' => $scan,
        ], 201);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $scan = $request->user()
            ->scans()
            ->with('category')
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'scan' => $scan,
        ]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $scan = $request->user()->scans()->findOrFail($id);

        if ($scan->url_citra && Storage::disk('public')->exists($scan->url_citra)) {
            Storage::disk('public')->delete($scan->url_citra);
        }

        $scan->delete();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat scan berhasil dihapus.',
        ]);
    }
}
