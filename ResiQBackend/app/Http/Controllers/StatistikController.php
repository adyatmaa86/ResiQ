<?php

namespace App\Http\Controllers;

use App\Models\PickupItem;
use App\Models\PickupRequest;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class StatistikController extends Controller
{
    public function sedangBerlangsung(): View
    {
        $pickups = PickupRequest::with(['user', 'petugas', 'items.category'])
            ->whereIn('status', ['diterima', 'dijemput'])
            ->orderBy('updated_at', 'desc')
            ->paginate(10);

        $jobCounts = PickupRequest::whereIn('status', ['diterima', 'dijemput'])
            ->whereNotNull('petugas_id')
            ->selectRaw('petugas_id, COUNT(*) as total')
            ->groupBy('petugas_id')
            ->pluck('total', 'petugas_id');

        $pickups->getCollection()->transform(function (PickupRequest $pickup) {
            $totalEstimasi = 0;
            $kategori      = [];

            foreach ($pickup->items as $item) {
                $totalEstimasi += $item->berat_estimasi ?? 0;
                if ($item->category && ! in_array($item->category->nama_kelas, $kategori, true)) {
                    $kategori[] = $item->category->nama_kelas;
                }
            }

            $pickup->totalEstimasi = $totalEstimasi;
            $pickup->kategoriLabel = $kategori;

            return $pickup;
        });

        $totalProses = $pickups->total();

        return view('sedang-berlangsung', compact('pickups', 'jobCounts', 'totalProses'));
    }

    public function selesaiHariIni(): View
    {
        $pickups = PickupRequest::with(['user', 'petugas', 'items.category'])
            ->where('status', 'selesai')
            ->whereDate('updated_at', Carbon::today())
            ->orderBy('updated_at', 'desc')
            ->paginate(10);

        $pickups->getCollection()->transform(function (PickupRequest $pickup) {
            $totalBerat = 0;
            $kategori   = [];

            foreach ($pickup->items as $item) {
                $totalBerat += $item->berat_aktual ?? $item->berat_estimasi ?? 0;
                if ($item->category && ! in_array($item->category->nama_kelas, $kategori, true)) {
                    $kategori[] = $item->category->nama_kelas;
                }
            }

            $pickup->totalBerat    = $totalBerat;
            $pickup->kategoriLabel = count($kategori) ? implode(' + ', $kategori) : 'Perlu Dikategorikan';

            return $pickup;
        });

        $totalSelesai = $pickups->total();

        return view('selesai-hari-ini', compact('pickups', 'totalSelesai'));
    }

    public function totalSampah(): View
    {
        // --- Summary metrics across ALL completed pickups ---
        $allItems = PickupItem::with('category')
            ->whereHas('request', fn ($q) => $q->where('status', 'selesai'))
            ->get();

        $totalTerkumpul = 0;
        $totalOrganik   = 0;
        $totalAnorganik = 0;
        $totalB3        = 0;

        foreach ($allItems as $item) {
            $w               = $item->berat_aktual ?? $item->berat_estimasi ?? 0;
            $totalTerkumpul += $w;
            $nama            = $item->category ? $item->category->nama_kelas : null;

            if ($nama === 'Organik')        { $totalOrganik   += $w; }
            elseif ($nama === 'Anorganik')  { $totalAnorganik += $w; }
            elseif ($nama === 'B3')         { $totalB3        += $w; }
        }

        // --- Paginated list ---
        $pickups = PickupRequest::with(['user', 'items.category'])
            ->where('status', 'selesai')
            ->orderBy('updated_at', 'desc')
            ->paginate(10);

        $pickups->getCollection()->transform(function (PickupRequest $pick) {
            $berat    = 0;
            $kategori = [];

            foreach ($pick->items as $item) {
                $w       = $item->berat_aktual ?? $item->berat_estimasi ?? 0;
                $berat  += $w;
                $nama    = $item->category ? $item->category->nama_kelas : null;
                if ($nama && ! in_array($nama, $kategori, true)) {
                    $kategori[] = $nama;
                }
            }

            $pick->totalBerat    = $berat;
            $pick->kategoriLabel = count($kategori) ? mb_strtoupper(implode(' + ', $kategori)) : 'UMUM';
            $pick->tanggalSelesai = $pick->updated_at ? $pick->updated_at->format('d M Y') : '-';

            return $pick;
        });

        return view('total-sampah', compact(
            'pickups',
            'totalTerkumpul',
            'totalOrganik',
            'totalAnorganik',
            'totalB3',
        ));
    }
}