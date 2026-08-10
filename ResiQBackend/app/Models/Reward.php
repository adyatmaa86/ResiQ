<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Reward extends Model
{
    protected $fillable = [
        'nama',
        'deskripsi',
        'biaya_poin',
        'stok',
        'mitra',
        'kategori',
        'foto',
    ];

    public function redemptions(): HasMany
    {
        return $this->hasMany(Redemption::class);
    }
}
