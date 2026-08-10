<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\WasteCategory;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WasteCategoryController extends Controller
{
    public function index(): JsonResponse
    {
        $categories = WasteCategory::all();

        return response()->json([
            'success' => true,
            'categories' => $categories,
        ]);
    }

    public function show(int $id): JsonResponse
    {
        $category = WasteCategory::findOrFail($id);

        return response()->json([
            'success' => true,
            'category' => $category,
        ]);
    }
}
