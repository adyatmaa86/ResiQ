<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PickupItem extends Model
{
    protected $fillable = [
        'request_id',
        'category_id',
        'berat_estimasi',
        'berat_aktual',
    ];

    protected $casts = [
        'berat_estimasi' => 'decimal:2',
        'berat_aktual' => 'decimal:2',
    ];

    public function request(): BelongsTo
    {
        return $this->belongsTo(PickupRequest::class, 'request_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(WasteCategory::class, 'category_id');
    }
}
