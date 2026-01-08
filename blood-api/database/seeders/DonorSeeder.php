<?php

namespace Database\Seeders;

use App\Models\Donor;
use Illuminate\Database\Seeder;

class DonorSeeder extends Seeder
{
    public function run(): void
    {
        Donor::insert([
            [
                'name' => 'Budi Santoso',
                'blood_group' => 'A+',
                'location' => 'Jakarta',
                'availability' => true,
                'last_donated' => '2 minggu yang lalu',
                'contact' => '081234567890',
            ],
            [
                'name' => 'Siti Aisyah',
                'blood_group' => 'O-',
                'location' => 'Bandung',
                'availability' => true,
                'last_donated' => '3 hari yang lalu',
                'contact' => '082112223333',
            ],
            [
                'name' => 'Andi Pratama',
                'blood_group' => 'AB+',
                'location' => 'Surabaya',
                'availability' => true,
                'last_donated' => '1 minggu yang lalu',
                'contact' => '085677889900',
            ],
            [
                'name' => 'Dewi Lestari',
                'blood_group' => 'O+',
                'location' => 'Jakarta',
                'availability' => false,
                'last_donated' => '1 bulan yang lalu',
                'contact' => '087700112233',
            ],
            [
                'name' => 'Rizky Maulana',
                'blood_group' => 'B+',
                'location' => 'Yogyakarta',
                'availability' => true,
                'last_donated' => '3 minggu yang lalu',
                'contact' => '081998877665',
            ],
        ]);
    }
}
