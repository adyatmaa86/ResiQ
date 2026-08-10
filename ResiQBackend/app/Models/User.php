<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;

    protected $fillable = [
        'nama',
        'surel',
        'peran',
        'alamat',
        'saldo_poin',
        'nomor_hp',
        'jenis_tempat_tinggal',
        'kata_sandi',
        'email_verified_at',
    ];

    protected $hidden = [
        'kata_sandi',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'kata_sandi' => 'hashed',
        ];
    }

    public function getAuthPassword(): string
    {
        return $this->kata_sandi;
    }

    public function hasPeran(string $peran): bool
    {
        return $this->peran === $peran;
    }

    protected function avatarUrl(): Attribute
    {
        return Attribute::make(
            get: fn () => 'https://ui-avatars.com/api/?name=' . urlencode($this->nama) . '&background=0D8ABC&color=fff',
        );
    }

    public function scans(): HasMany
    {
        return $this->hasMany(Scan::class);
    }

    public function pickupRequests(): HasMany
    {
        return $this->hasMany(PickupRequest::class, 'user_id');
    }

    public function assignedPickups(): HasMany
    {
        return $this->hasMany(PickupRequest::class, 'petugas_id');
    }

    public function pointTransactions(): HasMany
    {
        return $this->hasMany(PointTransaction::class);
    }

    public function redemptions(): HasMany
    {
        return $this->hasMany(Redemption::class);
    }
}
