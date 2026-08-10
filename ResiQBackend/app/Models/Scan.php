<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Scan extends Model
{
    protected $fillable = [
        'user_id',
        'category_id',
        'url_citra',
        'skor_keyakinan',
        'dikoreksi_pengguna',
        'waktu',
    ];

    protected $casts = [
        'skor_keyakinan' => 'decimal:4',
        'dikoreksi_pengguna' => 'boolean',
        'waktu' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(WasteCategory::class, 'category_id');
    }
}
