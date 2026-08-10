<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PickupItem;
use App\Models\PickupRequest;
use App\Models\PointTransaction;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class PickupController extends Controller
{
    private const BIAYA_FLAT = 1000;

    private const TARIF_PER_KM = 500;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->peran === 'petugas') {
            $pickups = PickupRequest::with(['items.category', 'user', 'petugas'])
                ->where('petugas_id', $user->id)
                ->orderBy('created_at', 'desc')
                ->get();
        } elseif ($user->peran === 'admin') {
            $pickups = PickupRequest::with(['items.category', 'user', 'petugas'])
                ->orderBy('created_at', 'desc')
                ->get();
        } else {
            $pickups = $user->pickupRequests()
                ->with(['items.category', 'petugas'])
                ->orderBy('created_at', 'desc')
                ->get();
        }

        return response()->json([
            'success' => true,
            'pickups' => $pickups,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'latitude' => ['required', 'numeric'],
            'longitude' => ['required', 'numeric'],
            'alamat_teks' => ['nullable', 'string'],
            'jadwal' => ['required', 'date'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.category_id' => ['required', 'exists:waste_categories,id'],
            'items.*.berat_estimasi' => ['required', 'numeric', 'min:0.1'],
        ]);

        $user = $request->user();

        if ($user->pickupRequests()->whereIn('status', ['menunggu', 'diterima', 'dijemput'])->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Masih ada penjemputan yang sedang berjalan.',
            ], 422);
        }

        $pickup = DB::transaction(function () use ($user, $validated) {
            $pickup = $user->pickupRequests()->create([
                'latitude' => $validated['latitude'],
                'longitude' => $validated['longitude'],
                'alamat_teks' => $validated['alamat_teks'] ?? null,
                'jadwal' => Carbon::parse($validated['jadwal']),
                'status' => 'menunggu',
            ]);

            foreach ($validated['items'] as $item) {
                $pickup->items()->create([
                    'category_id' => $item['category_id'],
                    'berat_estimasi' => $item['berat_estimasi'],
                ]);
            }

            return $pickup;
        });

        $pickup->load(['items.category', 'user', 'petugas']);

        return response()->json([
            'success' => true,
            'message' => 'Permintaan penjemputan berhasil dibuat.',
            'pickup' => $pickup,
        ], 201);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $user = $request->user();
        $pickup = PickupRequest::with(['items.category', 'user', 'petugas'])->findOrFail($id);

        if ($user->peran === 'pengguna' && $pickup->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak.'], 403);
        }

        if ($user->peran === 'petugas' && $pickup->petugas_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak.'], 403);
        }

        return response()->json([
            'success' => true,
            'pickup' => $pickup,
            'biaya_jasa' => $this->hitungBiayaJasa($pickup),
        ]);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'jadwal' => ['sometimes', 'date'],
            'alamat_teks' => ['nullable', 'string'],
        ]);

        $pickup = PickupRequest::findOrFail($id);

        if ($pickup->user_id !== $request->user()->id || in_array($pickup->status, ['selesai', 'dibatalkan'], true)) {
            return response()->json(['success' => false, 'message' => 'Permintaan tidak dapat diubah.'], 403);
        }

        $pickup->update([
            'jadwal' => isset($validated['jadwal']) ? Carbon::parse($validated['jadwal']) : $pickup->jadwal,
            'alamat_teks' => $validated['alamat_teks'] ?? $pickup->alamat_teks,
        ]);

        return response()->json(['success' => true, 'pickup' => $pickup->load('items.category')]);
    }

    public function assign(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'petugas_id' => ['required', 'exists:users,id'],
        ]);

        if ($request->user()->peran !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Hanya admin yang dapat menugaskan petugas.'], 403);
        }

        $petugas = User::findOrFail($validated['petugas_id']);

        if ($petugas->peran !== 'petugas') {
            return response()->json(['success' => false, 'message' => 'User terpilih bukan petugas.'], 422);
        }

        $pickup = PickupRequest::findOrFail($id);

        if (in_array($pickup->status, ['selesai', 'dibatalkan'], true)) {
            return response()->json(['success' => false, 'message' => 'Penjemputan sudah selesai dan tidak dapat ditugaskan.'], 422);
        }

        $pickup->update([
            'petugas_id' => $petugas->id,
            'status' => 'diterima',
        ]);

        return response()->json(['success' => true, 'pickup' => $pickup->load('petugas')]);
    }

    public function updateStatus(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'in:menunggu,diterima,dijemput,selesai,dibatalkan'],
            'items' => ['nullable', 'array'],
            'items.*.id' => ['required', 'exists:pickup_items,id'],
            'items.*.berat_aktual' => ['required', 'numeric', 'min:0'],
        ]);

        $user = $request->user();
        $pickup = PickupRequest::with(['items.category', 'user'])->findOrFail($id);

        if ($user->peran === 'pengguna' && $pickup->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Anda tidak memiliki akses ke penjemputan ini.'], 403);
        }

        if ($user->peran === 'petugas' && $pickup->petugas_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Penjemputan ini bukan tugas Anda.'], 403);
        }

        $transitions = [
            'menunggu' => ['diterima', 'dibatalkan'],
            'diterima' => ['dijemput', 'dibatalkan'],
            'dijemput' => ['selesai', 'dibatalkan'],
            'selesai' => [],
            'dibatalkan' => [],
        ];

        if ($user->peran !== 'admin' && ! in_array($validated['status'], $transitions[$pickup->status] ?? [], true)) {
            return response()->json([
                'success' => false,
                'message' => "Tidak dapat mengubah status dari \"{$pickup->status}\" menjadi \"{$validated['status']}\".",
            ], 422);
        }

        if ($user->peran === 'pengguna' && $validated['status'] !== 'dibatalkan') {
            return response()->json(['success' => false, 'message' => 'Pengguna hanya dapat membatalkan penjemputan.'], 422);
        }

        if ($user->peran === 'petugas' && $validated['status'] === 'selesai' && empty($validated['items'])) {
            return response()->json(['success' => false, 'message' => 'Berat aktual wajib dikirim sebelum menyelesaikan penjemputan.'], 422);
        }

        if (in_array($pickup->status, ['selesai', 'dibatalkan'], true)) {
            return response()->json(['success' => false, 'message' => 'Penjemputan ini sudah berakhir.'], 422);
        }

        try {
            DB::transaction(function () use ($pickup, $validated) {
                if (! empty($validated['items'])) {
                    foreach ($validated['items'] as $item) {
                        $pickupItem = PickupItem::where('request_id', $pickup->id)->where('id', $item['id'])->first();

                        if (! $pickupItem) {
                            throw new \Exception('Item tidak ditemukan pada penjemputan ini.');
                        }

                        $pickupItem->update(['berat_aktual' => $item['berat_aktual']]);
                    }
                }

                $pickup->update(['status' => $validated['status']]);

                if ($validated['status'] === 'selesai') {
                    $this->processPickupPoints($pickup);
                }
            });
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => 'Gagal memperbarui status penjemputan.'], 500);
        }

        $pickup->refresh();

        return response()->json([
            'success' => true,
            'message' => 'Status penjemputan berhasil diperbarui.',
            'pickup' => $pickup->load(['items.category', 'user', 'petugas']),
        ]);
    }

    public function updatePetugasLocation(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
        ]);

        $pickup = PickupRequest::where('id', $id)
            ->where('petugas_id', $request->user()->id)
            ->whereIn('status', ['diterima', 'dijemput'])
            ->first();

        if (! $pickup) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak ditugaskan pada penjemputan aktif ini.',
            ], 403);
        }

        $pickup->update([
            'petugas_latitude' => $validated['latitude'],
            'petugas_longitude' => $validated['longitude'],
            'petugas_lokasi_diperbarui' => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Lokasi petugas diperbarui.',
        ]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $pickup = PickupRequest::findOrFail($id);

        if ($request->user()->peran !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Hanya admin yang dapat menghapus penjemputan.'], 403);
        }

        if (! in_array($pickup->status, ['menunggu', 'dibatalkan'], true)) {
            return response()->json(['success' => false, 'message' => 'Hanya penjemputan berstatus menunggu atau dibatalkan yang dapat dihapus.'], 422);
        }

        $pickup->delete();

        return response()->json(['success' => true, 'message' => 'Penjemputan berhasil dihapus.']);
    }

    private function hitungJarakKm(float $lat1, float $lon1, float $lat2, float $lon2): float
    {
        $radiusBumi = 6371.0;
        $dLat = deg2rad($lat2 - $lat1);
        $dLon = deg2rad($lon2 - $lon1);
        $a = sin($dLat / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLon / 2) ** 2;

        return $radiusBumi * 2 * atan2(sqrt($a), sqrt(1 - $a));
    }

    private function hitungBiayaJasa(PickupRequest $pickup): int
    {
        $lat1 = $pickup->petugas_latitude;
        $lon1 = $pickup->petugas_longitude;
        $lat2 = $pickup->latitude;
        $lon2 = $pickup->longitude;

        $jarak = 0.0;
        if ($lat1 !== null && $lon1 !== null && $lat2 !== null && $lon2 !== null) {
            $jarak = $this->hitungJarakKm((float) $lat1, (float) $lon1, (float) $lat2, (float) $lon2);
        }

        return (int) round(self::BIAYA_FLAT + self::TARIF_PER_KM * $jarak);
    }

    private function processPickupPoints(PickupRequest $pickup): void
    {
        $pickup->load('items.category');

        if (PointTransaction::where('request_id', $pickup->id)->where('tipe', 'masuk')->exists()) {
            return;
        }

        $totalPoin = 0;

        foreach ($pickup->items as $item) {
            if ($item->berat_aktual !== null && $item->category) {
                $totalPoin += (int) round($item->berat_aktual * $item->category->poin_per_kilogram);
            }
        }

        if ($totalPoin <= 0) {
            return;
        }

        $currentSaldo = (int) $pickup->user->saldo_poin;

        $pickup->user->increment('saldo_poin', $totalPoin);

        PointTransaction::create([
            'user_id' => $pickup->user->id,
            'request_id' => $pickup->id,
            'tipe' => 'masuk',
            'jumlah_poin' => $totalPoin,
            'saldo_akhir' => $currentSaldo + $totalPoin,
            'waktu' => now(),
        ]);
    }
}
