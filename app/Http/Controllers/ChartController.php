<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;

class ChartController extends Controller
{
    public function index(Request $request): Response
    {
        /** @var \App\Models\User $user */
        $user = Auth::user();

        // Ambil data pemasukan
        $incomeQuery = $user->incomes();
        if ($request->month) {
            $incomeQuery->whereMonth('date', date('m', strtotime($request->month)))
                        ->whereYear('date', date('Y', strtotime($request->month)));
        }
        $incomes = $incomeQuery->get()->map(function($item) {
            $item->type = 'income';
            return $item;
        });

        // Ambil data pengeluaran
        $expenseQuery = $user->expenses()->with('category');
        if ($request->month) {
            $expenseQuery->whereMonth('date', date('m', strtotime($request->month)))
                         ->whereYear('date', date('Y', strtotime($request->month)));
        }
        $expenses = $expenseQuery->get()->map(function($item) {
            $item->type = 'expense';
            return $item;
        });

        $totalIncomes = $incomes->sum('amount');
        $totalExpenses = $expenses->sum('amount');

        // Gabungkan dan urutkan berdasarkan tanggal terbaru
        $transactions = $incomes->concat($expenses)
            ->sortByDesc('date')
            ->values()
            ->toArray();

        return Inertia::render('Charts/Index', [
            'transactions'  => $transactions,
            'totalIncomes'  => $totalIncomes,
            'totalExpenses' => $totalExpenses,
            'filters'       => $request->only(['month']),
        ]);
    }
}
