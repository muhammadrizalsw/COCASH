<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Akun dengan peran Admin
        User::create([
            'name' => 'Admin Bendahara',
            'nim' => '12345678',
            'kelas' => 'TI-3A',
            'peran' => 'admin',
            'password_hash' => Hash::make('password123'),
            'created_at' => now(),
        ]);

        // Akun dengan peran Pengguna
        User::create([
            'name' => 'Budi Santoso',
            'nim' => '87654321',
            'kelas' => 'TI-3A',
            'peran' => 'pengguna',
            'password_hash' => Hash::make('password123'),
            'created_at' => now(),
        ]);
    }
}
