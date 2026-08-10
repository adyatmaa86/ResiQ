<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Reward;
use App\Models\Redemption;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class RewardController extends Controller
{
    public function index(): JsonResponse
    {
        $rewards = Reward::where('stok', '>', 0)->get();

        return response()->json([
            'success' => true,
            'rewards' => $rewards,
        ]);
    }

    public function show(int $id): JsonResponse
    {
        $reward = Reward::findOrFail($id);

        return response()->json([
            'success' => true,
            'reward' => $reward,
        ]);
    }
}
