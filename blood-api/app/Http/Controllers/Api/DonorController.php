<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Donor;
use Illuminate\Http\Request;

class DonorController extends Controller
{
    public function index(Request $request)
    {
        $query = Donor::query();

        if ($request->blood_group) {
            $query->where('blood_group', $request->blood_group);
        }

        if ($request->location) {
            $query->where('location', $request->location);
        }

        return response()->json($query->get());
    }
}
