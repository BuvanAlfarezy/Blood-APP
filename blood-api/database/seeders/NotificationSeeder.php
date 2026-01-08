<?php

namespace Database\Seeders;

use App\Models\Notification;
use Illuminate\Database\Seeder;

class NotificationSeeder extends Seeder
{
    public function run(): void
    {
        Notification::insert([
            [
                'title' => 'Permintaan Disetujui',
                'message' => 'Permintaan darah kamu di RS Fatmawati telah disetujui.',
                'type' => 'success',
                'is_read' => false,
            ],
            [
                'title' => 'Donor Tersedia',
                'message' => 'Donor golongan darah A+ ditemukan di dekat lokasi kamu.',
                'type' => 'info',
                'is_read' => false,
            ],
            [
                'title' => 'Permintaan Diproses',
                'message' => 'Permintaan kamu masih dalam tahap peninjauan.',
                'type' => 'warning',
                'is_read' => true,
            ],
            [
                'title' => 'Permintaan Ditolak',
                'message' => 'Permintaan kamu ditolak. Silakan perbarui data yang diperlukan.',
                'type' => 'error',
                'is_read' => true,
            ],
        ]);
    }
}
