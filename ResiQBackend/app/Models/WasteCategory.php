<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class WasteCategory extends Model
{
    protected $fillable = [
        'nama_kelas',
        'deskripsi',
        'poin_per_kilogram',
        'panduan_penanganan',
        'foto',
    ];

    public function scans(): HasMany
    {
        return $this->hasMany(Scan::class, 'category_id');
    }

    public function pickupItems(): HasMany
    {
        return $this->hasMany(PickupItem::class, 'category_id');
    }
}
