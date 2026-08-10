<?php

namespace App\Http\Controllers;

use App\Models\PickupItem;
use App\Models\PickupRequest;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function index(): View
    {
        $today = Carbon::today();

        $totalMasuk = PickupRequest::where('status', 'menunggu')->count();
        $totalBerlangsung = PickupRequest::where('status', 'dijemput')->count();
        $totalSelesaiHariIni = PickupRequest::where('status', 'selesai')
            ->whereDate('updated_at', $today)
            ->count();

        $totalSampah = PickupItem::selectRaw('COALESCE(SUM(berat_aktual), SUM(berat_estimasi), 0) as total')
            ->whereHas('request', function ($q) {
                $q->where('status', 'selesai');
            })
            ->value('total') ?? 0;

        $startWeek = $today->copy()->startOfWeek(); // Monday 00:00:00
        $endWeek = $today->copy()->endOfWeek();     // Sunday 23:59:59

        $weeklyCounts = PickupRequest::whereBetween('created_at', [$startWeek, $endWeek])
            ->selectRaw('DATE(created_at) as day, COUNT(*) as total')
            ->groupBy('day')
            ->pluck('total', 'day');

        $weeklyTotals = [];
        for ($i = 0; $i < 7; $i++) {
            $day = $startWeek->copy()->addDays($i);
            $weeklyTotals[$i] = (int) ($weeklyCounts[$day->toDateString()] ?? 0);
        }

        $weeklyGrandTotal = array_sum($weeklyTotals);
        $maxWeekly = max(5, max($weeklyTotals));
        $step = (int) ceil($maxWeekly / 4);
        $chartMaxLimit = $step * 4;
        $heights = array_map(fn ($t) => (int) round(($t / $chartMaxLimit) * 100), $weeklyTotals);

        $requests = PickupRequest::with(['user', 'items.category', 'petugas'])
            ->where('status', 'menunggu')
            ->orderBy('created_at', 'desc')
            ->limit(5)
            ->get();

        $categories = ['Anorganik' => 'anorganik', 'Organik' => 'organik', 'B3' => 'b3'];
        $berat = ['anorganik' => 0, 'organik' => 0, 'b3' => 0, 'lainnya' => 0];
        $totalKomposisi = 0;

        PickupItem::with('category')
            ->get()
            ->each(function (PickupItem $item) use (&$berat, &$totalKomposisi, $categories) {
                $w = $item->berat_aktual ?? $item->berat_estimasi ?? 0;
                $totalKomposisi += $w;
                $name = $item->category ? $item->category->nama_kelas : null;
                $key = $name !== null && isset($categories[$name]) ? $categories[$name] : 'lainnya';
                $berat[$key] += $w;
            });

        $composition = [];
        foreach ($berat as $key => $value) {
            $composition[$key] = $totalKomposisi > 0 ? round(($value / $totalKomposisi) * 100) : 0;
        }

        $activeTaskCounts = PickupRequest::whereIn('status', ['diterima', 'dijemput'])
            ->whereNotNull('petugas_id')
            ->selectRaw('petugas_id, COUNT(*) as total')
            ->groupBy('petugas_id')
            ->pluck('total', 'petugas_id');

        $petugasList = User::where('peran', 'petugas')->get()->map(function ($p) use ($activeTaskCounts) {
            $p->active_tasks_count = $activeTaskCounts[$p->id] ?? 0;

            return $p;
        });

        $ongoingPickups = PickupRequest::with(['user', 'petugas', 'items.category'])
            ->whereIn('status', ['diterima', 'dijemput'])
            ->orderBy('updated_at', 'desc')
            ->limit(3)
            ->get();

        return view('dashboard', compact(
            'totalMasuk',
            'totalBerlangsung',
            'totalSelesaiHariIni',
            'totalSampah',
            'requests',
            'composition',
            'petugasList',
            'ongoingPickups',
            'weeklyTotals',
            'weeklyGrandTotal',
            'heights'
        ));
    }
}