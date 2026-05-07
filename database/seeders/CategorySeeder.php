<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name' => 'Makanan & Minuman', 'icon' => '🍔', 'color' => '#FF6B6B'],
            ['name' => 'Transportasi',      'icon' => '🚗', 'color' => '#4ECDC4'],
            ['name' => 'Belanja',           'icon' => '🛍️', 'color' => '#45B7D1'],
            ['name' => 'Hiburan',           'icon' => '🎮', 'color' => '#96CEB4'],
            ['name' => 'Kesehatan',         'icon' => '💊', 'color' => '#FFEAA7'],
            ['name' => 'Pendidikan',        'icon' => '📚', 'color' => '#DDA0DD'],
            ['name' => 'Tagihan',           'icon' => '💡', 'color' => '#F0E68C'],
            ['name' => 'Lainnya',           'icon' => '📦', 'color' => '#D3D3D3'],
        ];

        $now = now();
        $data = array_map(function ($category) use ($now) {
            return array_merge($category, [
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }, $categories);

        Category::insert($data);
    }
}