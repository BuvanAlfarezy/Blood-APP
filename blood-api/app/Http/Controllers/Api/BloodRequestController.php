<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BloodRequest;
use Illuminate\Http\Request;

class BloodRequestController extends Controller
{
    public function store(Request $request)
    {
        $data = $request->validate([
            'blood_type' => 'required',
            'name' => 'required',
            'location' => 'required',
            'contact' => 'required',
            'quantity' => 'required|integer',
            'is_emergency' => 'boolean',
            'notes' => 'nullable',
        ]);

        $requestData = BloodRequest::create($data);

        return response()->json([
            'message' => 'Request created',
            'data' => $requestData,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $bloodRequest = BloodRequest::findOrFail($id);

        if ($bloodRequest->status === 'Approved') {
            return response()->json([
                'message' => 'Request already approved, cannot be updated',
            ], 403);
        }

        $data = $request->validate([
            'blood_type' => 'sometimes|required',
            'name' => 'sometimes|required',
            'location' => 'sometimes|required',
            'contact' => 'sometimes|required',
            'quantity' => 'sometimes|required|integer',
            'is_emergency' => 'sometimes|boolean',
            'notes' => 'nullable',
        ]);

        $bloodRequest->update($data);

        return response()->json([
            'message' => 'Request updated successfully',
            'data' => $bloodRequest,
        ]);
    }

    public function destroy($id)
    {
        $bloodRequest = BloodRequest::findOrFail($id);

        if ($bloodRequest->status === 'Approved') {
            return response()->json([
                'message' => 'Request already approved, cannot be deleted',
            ], 403);
        }

        $bloodRequest->delete();

        return response()->json([
            'message' => 'Request cancelled successfully',
        ]);
    }

    public function index()
    {
        return response()->json(BloodRequest::latest()->get());
    }
}
