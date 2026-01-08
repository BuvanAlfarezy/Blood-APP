<?php

namespace Database\Seeders;

use App\Models\Center;
use Illuminate\Database\Seeder;

class CenterSeeder extends Seeder
{
    public function run(): void
    {
        Center::insert([
            [
                'name' => 'PMI Kota Pontianak',
                'address' => 'Jl. Tanjungpura No.1, Pontianak, Kalbar',
                'distance' => '1.2 km',
                'open_time' => '08:00 - 17:00',
            ],
            [
                'name' => 'RSUD Dr. Soedarso Pontianak',
                'address' => 'Jl. Dr. Wahidin Sudirohusodo No.1, Pontianak, Kalbar',
                'distance' => '3.5 km',
                'open_time' => '24 Hours',
            ],
            [
                'name' => 'Unit Donor Darah Universitas Tanjungpura',
                'address' => 'Jl. Prof. Dr. H. Hadari Nawawi, Pontianak, Kalbar',
                'distance' => '2.8 km',
                'open_time' => '09:00 - 16:00',
            ],
            [
                'name' => 'RS Siloam Pontianak',
                'address' => 'Jl. Yos Sudarso No.88, Pontianak, Kalbar',
                'distance' => '5.0 km',
                'open_time' => '24 Hours',
            ],
            [
                'name' => 'KSR PMI Unit UNTAN',
                'address' => 'Jl. Prof. Dr. H. Hadari Nawawi, Pontianak, Kalbar',
                'distance' => '2.9 km',
                'open_time' => '09:00 - 17:00',
            ],
        ]);
    }
}
