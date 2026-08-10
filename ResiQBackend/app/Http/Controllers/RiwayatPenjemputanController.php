<?php

namespace App\Http\Controllers;

use App\Models\PickupRequest;
use App\Models\PointTransaction;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class RiwayatPenjemputanController extends Controller
{
    public function index(Request $request): View
    {
        $search       = $request->query('q');
        $statusFilter = $request->query('status', 'all');

        $query = PickupRequest::with(['user', 'petugas', 'items.category'])
            ->whereIn('status', ['selesai', 'dibatalkan'])
            ->orderBy('updated_at', 'desc');

        if ($search) {
            $query->where(function ($q) use ($search) {
                $q->where('alamat_teks', 'like', "%{$search}%")
                    ->orWhereHas('user', fn ($u) => $u->where('nama', 'like', "%{$search}%"));
            });
        }

        if (in_array($statusFilter, ['selesai', 'dibatalkan'], true)) {
            $query->where('status', $statusFilter);
        }

        $pickups = $query->paginate(10)->withQueryString();

        $totalSelesai   = PickupRequest::where('status', 'selesai')->count();
        $totalDibatalkan = PickupRequest::where('status', 'dibatalkan')->count();

        return view('riwayat-penjemputan', compact(
            'pickups',
            'search',
            'statusFilter',
            'totalSelesai',
            'totalDibatalkan',
        ));
    }

    public function destroy(int $id): RedirectResponse
    {
        $pickup = PickupRequest::with('user')->findOrFail($id);

        if (!in_array($pickup->status, ['selesai', 'dibatalkan'], true)) {
            return back()->with('error', 'Hanya riwayat yang selesai atau dibatalkan yang dapat dihapus.');
        }

        DB::transaction(function () use ($pickup) {
            if ($pickup->status === 'selesai' && $pickup->user) {
                $poin = (int) PointTransaction::where('request_id', $pickup->id)
                    ->where('tipe', 'masuk')
                    ->sum('jumlah_poin');

                if ($poin > 0) {
                    $pickup->user->saldo_poin = max(0, (int) $pickup->user->saldo_poin - $poin);
                    $pickup->user->save();
                }

                PointTransaction::where('request_id', $pickup->id)->delete();
            }

            $pickup->delete();
        });

        return back()->with('success', 'Riwayat penjemputan #' . $id . ' berhasil dihapus.');
    }
}
