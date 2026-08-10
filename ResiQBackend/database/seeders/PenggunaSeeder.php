<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class PenggunaSeeder extends Seeder
{
    /**
     * Seed the application's customer accounts.
     *
     * @var array<int, array<string, string|int>>
     */
    protected array $pengguna = [
        [
            'nama' => 'Ibu Siti Nurhaliza',
            'surel' => 'siti@resiq.id',
            'alamat' => 'Jl. Candi No.15, Kelurahan Senengan, Malang, 65112',
            'saldo_poin' => 1250,
        ],
    ];

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        foreach ($this->pengguna as $data) {
            User::updateOrCreate(
                ['surel' => $data['surel']],
                [
                    'nama' => $data['nama'],
                    'kata_sandi' => 'pengguna123',
                    'peran' => 'pengguna',
                    'alamat' => $data['alamat'],
                    'saldo_poin' => $data['saldo_poin'],
                    'nomor_hp' => '0857' . rand(10000000, 99999999),
                    'jenis_tempat_tinggal' => 'Kos / Kontrakan',
                    'email_verified_at' => now(),
                ]
            );
        }
    }
}
