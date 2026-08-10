<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class PetugasSeeder extends Seeder
{
    /**
     * Seed the application's officer accounts.
     *
     * @var array<int, array<string, string>>
     */
    protected array $petugas = [
        [
            'nama' => 'Pak Joko',
            'surel' => 'joko@resiq.id',
            'alamat' => 'Senen, Malang',
        ],
    ];

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        foreach ($this->petugas as $data) {
            User::updateOrCreate(
                ['surel' => $data['surel']],
                [
                    'nama' => $data['nama'],
                    'kata_sandi' => 'petugas123',
                    'peran' => 'petugas',
                    'alamat' => $data['alamat'],
                    'saldo_poin' => 0,
                    'nomor_hp' => '0812' . rand(10000000, 99999999),
                    'jenis_tempat_tinggal' => 'Rumah Tapak',
                    'email_verified_at' => now(),
                ]
            );
        }
    }
}
