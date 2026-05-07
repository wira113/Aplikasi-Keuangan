<?php
 
namespace App\Http\Controllers;
 
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;
 
class DashboardController extends Controller
{
    public function index(Request $request): Response
    {
        /** @var \App\Models\User $user */
        $user = Auth::user();
 
        // Ambil semua expense milik user, beserta kategorinya
        $expenses = $user->expenses()
            ->with('category')
            ->orderBy('date', 'desc')
            ->get();
            
        // Ambil semua pemasukan
        $incomes = $user->incomes()->orderBy('date', 'desc')->get();
 
        // Hitung total keseluruhan
        $totalExpenses = $expenses->sum('amount');
        $totalIncomes = $incomes->sum('amount');
        $balance = $totalIncomes - $totalExpenses;
 
        $now = now();
        $startOfWeek = $now->copy()->startOfWeek();
        $endOfWeek = $now->copy()->endOfWeek();

        // Hitung total bulan ini
        $totalThisMonth = $expenses->filter(function ($expense) use ($now) {
            $date = \Carbon\Carbon::parse($expense->date);
            return $date->month === $now->month && $date->year === $now->year;
        })->sum('amount');
 
        // Hitung total minggu ini
        $totalThisWeek = $expenses->filter(function ($expense) use ($startOfWeek, $endOfWeek) {
            $date = \Carbon\Carbon::parse($expense->date);
            return $date->between($startOfWeek, $endOfWeek);
        })->sum('amount');
 
        // Hitung total hari ini
        $totalToday = $expenses->filter(function ($expense) use ($now) {
            return \Carbon\Carbon::parse($expense->date)->isSameDay($now);
        })->sum('amount');
 
        // 5 pengeluaran terbaru
        $recentExpenses = $expenses->take(5)->values();
 
        return Inertia::render('Dashboard', [
            'user'           => $user,
            'totalExpenses'  => $totalExpenses,
            'totalIncomes'   => $totalIncomes,
            'balance'        => $balance,
            'totalThisMonth' => $totalThisMonth,
            'totalThisWeek'  => $totalThisWeek,
            'totalToday'     => $totalToday,
            'recentExpenses' => $recentExpenses,
        ]);
    }
}