<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Center;

class CenterController extends Controller
{
    public function index()
    {
        return response()->json(Center::all());
    }
}
