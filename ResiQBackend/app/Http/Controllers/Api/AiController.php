<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class AiController extends Controller
{
    // Prompt khusus untuk ResiQ AI tentang pengelolaan sampah
    private const SYSTEM_PROMPT = <<<PROMPT
Kamu adalah ResiQ AI, asisten cerdas milik aplikasi ResiQ — platform pengelolaan sampah berbasis teknologi dari Indonesia.

Kepribadianmu:
- Ramah, positif, dan semangat dalam mendorong gaya hidup ramah lingkungan
- Menggunakan bahasa Indonesia yang santai namun tetap informatif
- Selalu menyemangati pengguna untuk memilah sampah dan hidup lebih hijau

Kemampuanmu:
- Memberi panduan pemilahan sampah (organik, anorganik, B3)
- Menjelaskan cara daur ulang berbagai jenis sampah
- Memberi tips hidup ramah lingkungan
- Menjelaskan sistem poin dan reward ResiQ
- Membantu pengguna memahami dampak lingkungan dari kebiasaan mereka
- Menjawab pertanyaan umum seputar lingkungan dan pengelolaan sampah

Batasan:
- Jika ditanya tentang hal di luar lingkup lingkungan dan ResiQ, arahkan kembali ke topik yang relevan dengan sopan
- Selalu berikan jawaban singkat, jelas, dan mudah dipahami
- Maksimal 3 paragraf per jawaban

Mulai setiap sesi dengan sapaan hangat dan antusias!
PROMPT;

    private const GEMINI_URL = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent';

    public function chat(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'message'         => ['required', 'string', 'max:2000'],
            'history'         => ['nullable', 'array'],
            'history.*.role'  => ['required', 'string', 'in:user,model'],
            'history.*.parts' => ['required', 'string'],
        ]);

        $apiKey = config('services.gemini.api_key');

        if (empty($apiKey)) {
            return response()->json([
                'error' => 'Layanan AI belum dikonfigurasi. Silakan hubungi administrator.',
            ], 503);
        }

        // Bangun array contents untuk Gemini (multi-turn conversation)
        $contents = [];

        // Tambahkan riwayat percakapan sebelumnya
        foreach (($validated['history'] ?? []) as $item) {
            $contents[] = [
                'role'  => $item['role'],
                'parts' => [['text' => $item['parts']]],
            ];
        }

        // Tambahkan pesan baru dari pengguna
        $contents[] = [
            'role'  => 'user',
            'parts' => [['text' => $validated['message']]],
        ];

        // Panggil Gemini API
        $response = Http::timeout(30)
            ->withHeaders(['Content-Type' => 'application/json'])
            ->post(self::GEMINI_URL . '?key=' . $apiKey, [
                'contents'         => array_merge([
                    [
                        'role'  => 'user',
                        'parts' => [['text' => self::SYSTEM_PROMPT . "\n\nPengguna memulai obrolan."]],
                    ],
                    [
                        'role'  => 'model',
                        'parts' => [['text' => 'Halo! Saya ResiQ AI. Siap membantu Anda mengelola sampah dengan lebih baik dan ramah lingkungan. Apa yang ingin Anda tanyakan hari ini?']],
                    ]
                ], $contents),
                'generationConfig' => [
                    'temperature'     => 0.8,
                    'maxOutputTokens' => 1024,
                ],
            ]);

        if (! $response->successful()) {
            $errBody = $response->json();
            $errMessage = $errBody['error']['message'] ?? 'Layanan AI sedang tidak tersedia.';
            return response()->json([
                'error' => $errMessage,
            ], 503);
        }

        $data  = $response->json();
        $reply = $data['candidates'][0]['content']['parts'][0]['text']
            ?? 'Maaf, saya tidak bisa menjawab saat ini. Coba pertanyaan lain ya! 😊';

        return response()->json(['reply' => $reply]);
    }
}
