<?php

namespace Database\Seeders;

use App\Models\BloodRequest;
use Illuminate\Database\Seeder;

class BloodRequestSeeder extends Seeder
{
    public function run(): void
    {
        BloodRequest::insert([
            [
                'blood_type' => 'A+',
                'name' => 'Adiba Asha Dagmara',
                'location' => 'Jl Kemerdekaan 7',
                'contact' => '082112224563',
                'quantity' => 2,
                'is_emergency' => true,
                'notes' => 'Pasien operasi jantung',
                'status' => 'Diproses',
            ],
            [
                'blood_type' => 'O-',
                'name' => 'Salman Al Farissi',
                'location' => 'Jl Sutumo 4',
                'contact' => '082112789000',
                'quantity' => 1,
                'is_emergency' => false,
                'notes' => 'Kebutuhan transfusi rutin',
                'status' => 'Disetujui',
            ],
            [
                'blood_type' => 'AB+',
                'name' => 'Aidil Novelin Fitrah',
                'location' => 'Jl Kemayoran 2',
                'contact' => '082112789890',
                'quantity' => 3,
                'is_emergency' => false,
                'notes' => 'Pasca kecelakaan',
                'status' => 'Kedaluwarsa',
            ],
        ]);
    }
}
