<?php

namespace Database\Seeders;

use App\Models\WasteCategory;
use Illuminate\Database\Seeder;

class WasteCategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            [
                'nama_kelas' => 'Anorganik',
                'deskripsi' => 'Sampah kering yang dapat didaur ulang: kemasan, botol, kaleng, logam, kaca',
                'poin_per_kilogram' => 200,
                'panduan_penanganan' => 'Cuci dan keringkan sebelum dikumpulkan. Pisahkan dari sampah lain agar mudah didaur ulang.',
            ],
            [
                'nama_kelas' => 'Organik',
                'deskripsi' => 'Sisa makanan dan bahan alami yang mudah membusuk',
                'poin_per_kilogram' => 0,
                'panduan_penanganan' => 'Pisahkan dari sampah anorganik dan b3. Dapat dijadikan kompos.',
            ],
            [
                'nama_kelas' => 'B3',
                'deskripsi' => 'Bahan Berbahaya dan Beracun: baterai, kemasan kimia, popok, limbah medis',
                'poin_per_kilogram' => 0,
                'panduan_penanganan' => 'Bungkus rapat sebelum dibuang. Jangan campur dengan sampah lain. Serahkan ke petugas ResiQ.',
            ],
        ];

        foreach ($categories as $category) {
            WasteCategory::updateOrCreate(
                ['nama_kelas' => $category['nama_kelas']],
                $category
            );
        }

        // Hapus kategori lama yang tidak lagi digunakan dan belum pernah dipakai data.
        $oldNames = [
            'Plastik',
            'Kertas & Kardus',
            'Logam',
            'Kaca',
            'Minyak Jelantah',
            'Sampah Organik',
            'Sampah Campuran',
            'Residu',
        ];

        WasteCategory::whereIn('nama_kelas', $oldNames)
            ->whereDoesntHave('scans')
            ->whereDoesntHave('pickupItems')
            ->delete();
    }
}
