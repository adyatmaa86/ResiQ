<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\EducationContent;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class EducationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = EducationContent::query();

        if ($request->has('kategori') && $request->kategori !== '') {
            $query->where('kategori', $request->kategori);
        }

        $contents = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'success' => true,
            'contents' => $contents,
        ]);
    }

    public function show(int $id): JsonResponse
    {
        $content = EducationContent::findOrFail($id);

        return response()->json([
            'success' => true,
            'content' => $content,
        ]);
    }
}
