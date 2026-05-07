<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Expense;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;

class ExpenseController extends Controller
{
    /**
     * List semua pengeluaran
     * GET /expenses
     */
    public function index(Request $request): Response
    {
        /** @var \App\Models\User $user */
        $user = Auth::user();

        $query = $user->expenses()->with('category')->orderBy('date', 'desc');

        // Filter by kategori
        if ($request->category_id) {
            $query->where('category_id', $request->category_id);
        }

        // Filter by bulan
        if ($request->month) {
            $query->whereMonth('date', date('m', strtotime($request->month)))
                  ->whereYear('date', date('Y', strtotime($request->month)));
        }

        // Search by deskripsi
        if ($request->search) {
            $query->where('description', 'like', '%' . $request->search . '%');
        }

        $expenses = $query->get();
        $categories = Category::all();
        $total = $expenses->sum('amount');

        // Pengeluaran per kategori
        $byCategory = $expenses->groupBy(function ($expense) {
            return $expense->category ? $expense->category->name : 'Uncategorized';
        })->map(function ($items) {
            return $items->sum('amount');
        })->sortDesc();

        // Format data untuk Pie Chart
        $pieChartData = $byCategory->map(function ($value, $name) {
            return [
                'name' => $name,
                'value' => (float) $value
            ];
        })->values()->toArray();

        return Inertia::render('Expenses/Index', [
            'expenses'     => $expenses,
            'categories'   => $categories,
            'total'        => $total,
            'filters'      => $request->only(['category_id', 'month', 'search']),
            'pieChartData' => $pieChartData,
        ]);
    }

    /**
     * Form tambah pengeluaran
     * GET /expenses/create
     */
    public function create(): Response
    {
        $categories = Category::all();

        return Inertia::render('Expenses/Create', [
            'categories' => $categories,
        ]);
    }

    /**
     * Simpan pengeluaran baru
     * POST /expenses
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'category_id' => ['required', 'exists:categories,id'],
            'amount'      => ['required', 'numeric', 'min:1'],
            'description' => ['required', 'string', 'max:255'],
            'date'        => ['required', 'date'],
        ], [
            'category_id.required' => 'Kategori wajib dipilih.',
            'category_id.exists'   => 'Kategori tidak valid.',
            'amount.required'      => 'Nominal wajib diisi.',
            'amount.numeric'       => 'Nominal harus berupa angka.',
            'amount.min'           => 'Nominal minimal 1.',
            'description.required' => 'Keterangan wajib diisi.',
            'date.required'        => 'Tanggal wajib diisi.',
            'date.date'            => 'Format tanggal tidak valid.',
        ]);

        /** @var \App\Models\User $user */
        $user = Auth::user();
        $user->expenses()->create($validated);

        return redirect('/expenses')->with('success', 'Pengeluaran berhasil ditambahkan!');
    }

    /**
     * Form edit pengeluaran
     * GET /expenses/{expense}/edit
     */
    public function edit(Expense $expense): Response
    {
        // Pastikan hanya pemilik yang bisa edit
        abort_if($expense->user_id !== Auth::id(), 403);

        $categories = Category::all();

        return Inertia::render('Expenses/Edit', [
            'expense'    => $expense,
            'categories' => $categories,
        ]);
    }

    /**
     * Update pengeluaran
     * PUT /expenses/{expense}
     */
    public function update(Request $request, Expense $expense): RedirectResponse
    {
        abort_if($expense->user_id !== Auth::id(), 403);

        $validated = $request->validate([
            'category_id' => ['required', 'exists:categories,id'],
            'amount'      => ['required', 'numeric', 'min:1'],
            'description' => ['required', 'string', 'max:255'],
            'date'        => ['required', 'date'],
        ], [
            'category_id.required' => 'Kategori wajib dipilih.',
            'amount.required'      => 'Nominal wajib diisi.',
            'amount.numeric'       => 'Nominal harus berupa angka.',
            'description.required' => 'Keterangan wajib diisi.',
            'date.required'        => 'Tanggal wajib diisi.',
        ]);

        $expense->update($validated);

        return redirect('/expenses')->with('success', 'Pengeluaran berhasil diubah!');
    }

    /**
     * Hapus pengeluaran
     * DELETE /expenses/{expense}
     */
    public function destroy(Expense $expense): RedirectResponse
    {
        abort_if($expense->user_id !== Auth::id(), 403);

        $expense->delete();

        return redirect('/expenses')->with('success', 'Pengeluaran berhasil dihapus!');
    }
}