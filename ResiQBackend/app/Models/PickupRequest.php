<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class PickupRequest extends Model
{
    protected $fillable = [
        'user_id',
        'petugas_id',
        'latitude',
        'longitude',
        'petugas_latitude',
        'petugas_longitude',
        'petugas_lokasi_diperbarui',
        'alamat_teks',
        'jadwal',
        'status',
    ];

    protected $casts = [
        'latitude' => 'decimal:8',
        'longitude' => 'decimal:8',
        'petugas_latitude' => 'decimal:8',
        'petugas_longitude' => 'decimal:8',
        'petugas_lokasi_diperbarui' => 'datetime',
        'jadwal' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function petugas(): BelongsTo
    {
        return $this->belongsTo(User::class, 'petugas_id');
    }

    public function items(): HasMany
    {
        return $this->hasMany(PickupItem::class, 'request_id');
    }
}
