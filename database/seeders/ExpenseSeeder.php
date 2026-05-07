<?php

namespace Database\Seeders;

use App\Models\Expense;
use App\Models\User;
use Illuminate\Database\Seeder;

class ExpenseSeeder extends Seeder
{
    /**
     * Fungsi run() untuk mengisi database dengan data awal (seed).
     */
    public function run(): void
    {
        // 1. Membuat user demo untuk pengujian.
        $user = User::create([
            'name'     => 'User Demo',
            'email'    => 'user@gmail.com',
            'password' => 'password123', // Password akan di-hash otomatis oleh model User.
        ]);

        // 2. Daftar transaksi pengeluaran fiktif.
        $expenses = [
            ['category_id' => 1, 'amount' => 25000,  'description' => 'Makan siang nasi padang', 'date' => now()->subDays(1)],
            ['category_id' => 2, 'amount' => 50000,  'description' => 'Bensin motor',             'date' => now()->subDays(2)],
            // ... (data lainnya)
        ];

        // 3. Simpan setiap pengeluaran ke database dan hubungkan dengan user_id yang baru dibuat.
        foreach ($expenses as $expense) {
            Expense::create(array_merge($expense, ['user_id' => $user->id]));
        }
    }
}