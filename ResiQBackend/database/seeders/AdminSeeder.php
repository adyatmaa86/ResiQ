<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    /**
     * Seed the application's admin accounts.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['surel' => 'bagus@resiq.id'],
            [
                'nama' => 'Bagus A.',
                'kata_sandi' => 'admin123',
                'peran' => 'admin',
                'alamat' => 'Malang, Jawa Timur',
                'saldo_poin' => 0,
                'nomor_hp' => '081234567890',
                'jenis_tempat_tinggal' => 'Lainnya',
                'email_verified_at' => now(),
            ]
        );
    }
}
