<?php

namespace App\Http\Controllers;

use App\Models\Income;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;

class IncomeController extends Controller
{
    /**
     * List semua pemasukan
     */
    public function index(Request $request): Response
    {
        /** @var \App\Models\User $user */
        $user = Auth::user();

        $query = $user->incomes()->orderBy('date', 'desc');

        if ($request->month) {
            $query->whereMonth('date', date('m', strtotime($request->month)))
                  ->whereYear('date', date('Y', strtotime($request->month)));
        }

        if ($request->search) {
            $query->where('source', 'like', '%' . $request->search . '%')
                  ->orWhere('description', 'like', '%' . $request->search . '%');
        }

        $incomes = $query->get();
        $total = $incomes->sum('amount');

        return Inertia::render('Incomes/Index', [
            'incomes'       => $incomes,
            'total'         => $total,
            'filters'       => $request->only(['month', 'search']),
        ]);
    }

    /**
     * Form tambah pemasukan
     */
    public function create(): Response
    {
        return Inertia::render('Incomes/Create');
    }

    /**
     * Simpan pemasukan baru
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'source'      => ['required', 'string', 'max:255'],
            'amount'      => ['required', 'numeric', 'min:1'],
            'description' => ['nullable', 'string', 'max:255'],
            'date'        => ['required', 'date'],
        ], [
            'source.required' => 'Sumber pemasukan wajib diisi.',
            'amount.required'      => 'Nominal wajib diisi.',
            'amount.numeric'       => 'Nominal harus berupa angka.',
            'amount.min'           => 'Nominal minimal 1.',
            'date.required'        => 'Tanggal wajib diisi.',
        ]);

        /** @var \App\Models\User $user */
        $user = Auth::user();
        $user->incomes()->create($validated);

        return redirect('/incomes')->with('success', 'Pemasukan berhasil ditambahkan!');
    }

    /**
     * Form edit pemasukan
     */
    public function edit(Income $income): Response
    {
        abort_if($income->user_id !== Auth::id(), 403);

        return Inertia::render('Incomes/Edit', [
            'income'    => $income,
        ]);
    }

    /**
     * Update pemasukan
     */
    public function update(Request $request, Income $income): RedirectResponse
    {
        abort_if($income->user_id !== Auth::id(), 403);

        $validated = $request->validate([
            'source'      => ['required', 'string', 'max:255'],
            'amount'      => ['required', 'numeric', 'min:1'],
            'description' => ['nullable', 'string', 'max:255'],
            'date'        => ['required', 'date'],
        ], [
            'source.required' => 'Sumber pemasukan wajib diisi.',
            'amount.required'      => 'Nominal wajib diisi.',
            'amount.numeric'       => 'Nominal harus berupa angka.',
            'description.required' => 'Keterangan wajib diisi.',
            'date.required'        => 'Tanggal wajib diisi.',
        ]);

        $income->update($validated);

        return redirect('/incomes')->with('success', 'Pemasukan berhasil diubah!');
    }

    /**
     * Hapus pemasukan
     */
    public function destroy(Income $income): RedirectResponse
    {
        abort_if($income->user_id !== Auth::id(), 403);

        $income->delete();

        return redirect('/incomes')->with('success', 'Pemasukan berhasil dihapus!');
    }
}
