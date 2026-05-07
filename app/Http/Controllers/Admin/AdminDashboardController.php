<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Expense;
use App\Models\User;
use Inertia\Inertia;
use Inertia\Response;

class AdminDashboardController extends Controller
{
    public function index(): Response
    {
        // Statistik agregat — tanpa detail personal
        $totalUsers      = User::where('is_admin', false)->count();
        $totalExpenses   = Expense::count();
        $totalAmount     = Expense::sum('amount');
        $newUsersThisMonth = User::where('is_admin', false)
            ->whereMonth('created_at', now()->month)
            ->whereYear('created_at', now()->year)
            ->count();

        // User Aktif Perbulan (berdasarkan pendaftaran 6 bulan terakhir) untuk Donut Chart
        $userChartData = User::where('is_admin', false)
            ->selectRaw('MONTH(created_at) as month, YEAR(created_at) as year, COUNT(*) as count')
            ->where('created_at', '>=', now()->subMonths(5)->startOfMonth())
            ->groupByRaw('YEAR(created_at), MONTH(created_at)')
            ->orderByRaw('YEAR(created_at), MONTH(created_at)')
            ->get()
            ->map(function ($item) {
                return [
                    'name' => \Carbon\Carbon::createFromDate($item->year, $item->month, 1)->translatedFormat('M Y'),
                    'value' => $item->count,
                ];
            });

        return Inertia::render('Admin/Dashboard', [
            'totalUsers'        => $totalUsers,
            'totalExpenses'     => $totalExpenses,
            'totalAmount'       => $totalAmount,
            'newUsersThisMonth' => $newUsersThisMonth,
            'userChartData'     => $userChartData,
        ]);
    }
}