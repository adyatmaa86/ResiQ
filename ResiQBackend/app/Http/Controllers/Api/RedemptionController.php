<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PointTransaction;
use App\Models\Redemption;
use App\Models\Reward;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class RedemptionController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $redemptions = $request->user()
            ->redemptions()
            ->with('reward')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'redemptions' => $redemptions,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $request->validate([
            'reward_id' => ['required', 'exists:rewards,id'],
        ]);

        $user = $request->user();

        try {
            $redemption = DB::transaction(function () use ($user, $request) {
                $reward = Reward::where('id', $request->reward_id)->lockForUpdate()->firstOrFail();

                if ($reward->stok <= 0) {
                    throw new \RuntimeException('Stok reward habis.');
                }

                $lockedUser = User::where('id', $user->id)->lockForUpdate()->first();

                if ((int) $lockedUser->saldo_poin < (int) $reward->biaya_poin) {
                    throw new \RuntimeException('Poin tidak mencukupi.');
                }

                $kodeVoucher = strtoupper(Str::random(8));
                while (Redemption::where('kode_voucher', $kodeVoucher)->exists()) {
                    $kodeVoucher = strtoupper(Str::random(8));
                }

                $currentSaldo = (int) $lockedUser->saldo_poin;

                $lockedUser->decrement('saldo_poin', (int) $reward->biaya_poin);
                $reward->decrement('stok');

                $redemption = $lockedUser->redemptions()->create([
                    'reward_id' => $reward->id,
                    'kode_voucher' => $kodeVoucher,
                    'status' => 'menunggu',
                    'waktu' => now(),
                ]);

                PointTransaction::create([
                    'user_id' => $lockedUser->id,
                    'request_id' => null,
                    'tipe' => 'keluar',
                    'jumlah_poin' => (int) $reward->biaya_poin,
                    'saldo_akhir' => $currentSaldo - (int) $reward->biaya_poin,
                    'waktu' => now(),
                ]);

                return $redemption->load('reward');
            });
        } catch (\RuntimeException $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan saat menukar poin.',
            ], 500);
        }

        return response()->json([
            'success' => true,
            'message' => 'Poin berhasil ditukarkan.',
            'redemption' => $redemption,
        ], 201);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $redemption = $request->user()->redemptions()->with('reward')->findOrFail($id);

        return response()->json(['success' => true, 'redemption' => $redemption]);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $redemption = $request->user()->redemptions()->findOrFail($id);

        if (! in_array($redemption->status, ['menunggu'], true)) {
            return response()->json(['success' => false, 'message' => 'Redemption sudah diproses.'], 422);
        }

        $validated = $request->validate([
            'status' => ['required', 'in:dibatalkan'],
        ]);

        $redemption->update(['status' => $validated['status']]);

        return response()->json(['success' => true, 'redemption' => $redemption]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $redemption = $request->user()->redemptions()->findOrFail($id);

        if ($redemption->status !== 'menunggu') {
            return response()->json(['success' => false, 'message' => 'Redemption sudah diproses dan tidak dapat dihapus.'], 422);
        }

        $redemption->delete();

        return response()->json(['success' => true, 'message' => 'Redemption berhasil dihapus.']);
    }
}
