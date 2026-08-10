<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PointTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PointController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $transactions = $request->user()
            ->pointTransactions()
            ->with('request')
            ->orderBy('waktu', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'transactions' => $transactions,
            'saldo_poin' => $request->user()->saldo_poin,
        ]);
    }
}
