<?php

namespace App\Http\Controllers;

use App\Models\PickupRequest;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class PickupRequestController extends Controller
{
    /**
     * Display a listing of the incoming pickup requests.
     */
    public function index(): View
    {
        $requests = PickupRequest::with(['user', 'items.category', 'petugas'])
            ->where('status', 'menunggu')
            ->orderBy('created_at', 'desc')
            ->get();

        $activeTaskCounts = PickupRequest::whereIn('status', ['diterima', 'dijemput'])
            ->whereNotNull('petugas_id')
            ->selectRaw('petugas_id, COUNT(*) as total')
            ->groupBy('petugas_id')
            ->pluck('total', 'petugas_id');

        $petugasList = User::where('peran', 'petugas')->get()->map(function ($p) use ($activeTaskCounts) {
            $p->active_tasks_count = $activeTaskCounts[$p->id] ?? 0;

            return $p;
        });

        return view('permintaan-masuk', compact('requests', 'petugasList'));
    }

    /**
     * Verify and schedule a pickup request.
     */
    public function verify(Request $request, int $id): RedirectResponse
    {
        $request->validate([
            'petugas_id' => ['required', 'exists:users,id'],
            'tanggal_jemput' => ['required', 'date'],
            'slot_waktu' => ['required', 'string'],
        ]);

        $pickup = PickupRequest::findOrFail($id);

        if (in_array($pickup->status, ['selesai', 'dibatalkan'], true)) {
            return redirect()->route('permintaan.masuk')
                ->with('error', 'Permintaan #' . $id . ' sudah berakhir dan tidak dapat diverifikasi.');
        }

        $time = '06:00:00';
        if (preg_match('/(\d{2}:\d{2})/', $request->slot_waktu, $matches)) {
            $time = $matches[1] . ':00';
        }

        $jadwal = Carbon::parse($request->tanggal_jemput)->format('Y-m-d') . ' ' . $time;

        $pickup->update([
            'petugas_id' => $request->petugas_id,
            'status' => 'diterima',
            'jadwal' => $jadwal,
        ]);

        return redirect()->route('permintaan.masuk')
            ->with('success', 'Permintaan #' . $id . ' berhasil diverifikasi dan dijadwalkan.');
    }

    /**
     * Reject a pickup request.
     */
    public function reject(Request $request, int $id): RedirectResponse
    {
        $pickup = PickupRequest::findOrFail($id);
        $pickup->update([
            'status' => 'dibatalkan',
        ]);

        return redirect()->route('permintaan.masuk')
            ->with('success', 'Permintaan #' . $id . ' berhasil ditolak.');
    }
}
