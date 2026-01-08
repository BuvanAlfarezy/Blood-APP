<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BloodRequest extends Model
{
    protected $fillable = [
        'blood_type', 'name', 'location', 'contact', 'quantity',
        'is_emergency', 'notes', 'status',
    ];

    protected $casts = [
        'is_emergency' => 'boolean',
    ];
}
