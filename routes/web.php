<?php

use App\Http\Controllers\Admin\AdminDashboardController;
use App\Http\Controllers\Admin\AdminUserController;
use App\Http\Controllers\Auth\LoginController;
use App\Http\Controllers\Auth\RegisterController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\ExpenseController;
use App\Http\Controllers\IncomeController;
use App\Http\Controllers\ChartController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return redirect('/login');
})->name('home');

Route::middleware('guest')->group(function () {
    Route::get('/login', [LoginController::class, 'create'])->name('login');
    Route::post('/login', [LoginController::class, 'store'])->name('login.store');
    Route::get('/register', [RegisterController::class, 'create'])->name('register');
    Route::post('/register', [RegisterController::class, 'store']);
});

Route::middleware('auth')->group(function () {
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::post('/logout', [LoginController::class, 'destroy'])->name('logout');

    // Expense Routes
    Route::get('/expenses',              [ExpenseController::class, 'index'])->name('expenses.index');
    Route::get('/expenses/create',       [ExpenseController::class, 'create'])->name('expenses.create');
    Route::post('/expenses',             [ExpenseController::class, 'store'])->name('expenses.store');
    Route::get('/expenses/{expense}/edit', [ExpenseController::class, 'edit'])->name('expenses.edit');
    Route::put('/expenses/{expense}',    [ExpenseController::class, 'update'])->name('expenses.update');
    Route::delete('/expenses/{expense}', [ExpenseController::class, 'destroy'])->name('expenses.destroy');

    // Income Routes
    Route::get('/incomes',               [IncomeController::class, 'index'])->name('incomes.index');
    Route::get('/incomes/create',        [IncomeController::class, 'create'])->name('incomes.create');
    Route::post('/incomes',              [IncomeController::class, 'store'])->name('incomes.store');
    Route::get('/incomes/{income}/edit', [IncomeController::class, 'edit'])->name('incomes.edit');
    Route::put('/incomes/{income}',      [IncomeController::class, 'update'])->name('incomes.update');
    Route::delete('/incomes/{income}',   [IncomeController::class, 'destroy'])->name('incomes.destroy');

    // Chart Routes
    Route::get('/charts', [ChartController::class, 'index'])->name('charts.index');

     Route::get('/users',   [AdminUserController::class, 'index'])->name('admin.users');
     Route::get('/admins',  [AdminUserController::class, 'admins'])->name('admin.admins');
     Route::delete('/users/{user}', [AdminUserController::class, 'destroy'])->name('admin.users.destroy');
     Route::post('/users/{id}/reset-limit', [AdminUserController::class, 'resetLimit'])->name('admin.users.reset-limit');

    Route::middleware(['auth', 'admin'])->prefix('atmin')->group(function () {
        Route::get('/',        [AdminDashboardController::class, 'index'])->name('admin.dashboard');
        Route::get('/users',   [AdminUserController::class, 'index'])->name('admin.users');
        Route::get('/admins',  [AdminUserController::class, 'admins'])->name('admin.admins');
        Route::delete('/users/{user}', [AdminUserController::class, 'destroy'])->name('admin.users.destroy');
        Route::post('/users/{id}/reset-limit', [AdminUserController::class, 'resetLimit'])->name('admin.users.reset-limit');
    });
});