<?php

use App\Http\Controllers\Api\BloodRequestController;
use App\Http\Controllers\Api\CenterController;
use App\Http\Controllers\Api\DonorController;
use App\Http\Controllers\Api\NotificationController;

Route::get('/donors', [DonorController::class, 'index']);

Route::post('/blood-requests', [BloodRequestController::class, 'store']);
Route::get('/blood-requests', [BloodRequestController::class, 'index']);
Route::put('/blood-requests/{id}', [BloodRequestController::class, 'update']);
Route::delete('/blood-requests/{id}', [BloodRequestController::class, 'destroy']);

Route::get('/centers', [CenterController::class, 'index']);

Route::get('/notifications', [NotificationController::class, 'index']);
Route::patch('/notifications/{id}/read', [NotificationController::class, 'markRead']);
