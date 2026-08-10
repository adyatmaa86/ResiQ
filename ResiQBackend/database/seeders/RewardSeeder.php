<?php

namespace Database\Seeders;

use App\Models\Reward;
use Illuminate\Database\Seeder;

class RewardSeeder extends Seeder
{
    public function run(): void
    {
        $rewards = [
            [
                'nama' => 'Beras Premium 3kg',
                'deskripsi' => 'Beras Berkualitas Premium',
                'biaya_poin' => 100,
                'stok' => 180,
                'mitra' => 'Koperasi Tani',
                'kategori' => 'Sembako',
                'foto' => 'rewards/beras.png',
            ],
            [
                'nama' => 'Minyak Goreng 1L',
                'deskripsi' => 'Minyak Goreng Kelapa Sawit Murni',
                'biaya_poin' => 75,
                'stok' => 120,
                'mitra' => 'Koperasi Tani',
                'kategori' => 'Sembako',
                'foto' => 'rewards/minyak.png',
            ],
            [
                'nama' => 'Voucher Belanja Alfamart Rp50.000',
                'deskripsi' => 'Voucher digital untuk belanja di seluruh Alfamart',
                'biaya_poin' => 500,
                'stok' => 50,
                'mitra' => 'Alfamart',
                'kategori' => 'Voucher',
                'foto' => 'rewards/voucher_alfa.png',
            ],
            [
                'nama' => 'Panci Teflon Anti Lengket',
                'deskripsi' => 'Panci teflon berkualitas untuk keperluan memasak dapur',
                'biaya_poin' => 1200,
                'stok' => 15,
                'mitra' => 'Maspion',
                'kategori' => 'Perabot',
                'foto' => 'rewards/panci.png',
            ],
        ];

        foreach ($rewards as $r) {
            Reward::create($r);
        }
    }
}
