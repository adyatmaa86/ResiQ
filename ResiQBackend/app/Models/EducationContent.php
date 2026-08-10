<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class EducationContent extends Model
{
    protected $fillable = [
        'judul',
        'isi',
        'kategori',
        'media',
    ];
}
