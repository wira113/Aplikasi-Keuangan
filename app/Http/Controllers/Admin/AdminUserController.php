<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;

class AdminUserController extends Controller
{
    public function index(): Response
    {
        $users = User::where('is_admin', false)
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(fn($user) => [
                'id'             => $user->id,
                'name'           => $user->name,
                'email'          => $user->email,
                'joined'         => $user->created_at->format('d M Y'),
            ]);

        return Inertia::render('Admin/CekUser/Index', [
            'users' => $users,
        ]);
    }

    public function admins(): Response
    {
        $admins = User::where('is_admin', true)
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(fn($admin) => [
                'id'             => $admin->id,
                'name'           => $admin->name,
                'email'          => $admin->email,
                'joined'         => $admin->created_at->format('d M Y'),
            ]);

        return Inertia::render('Admin/Admins/Index', [
            'admins' => $admins,
        ]);
    }

    public function destroy(User $user): RedirectResponse
    {
        // Tidak boleh hapus diri sendiri
        if ($user->id === Auth::id()) {
            return back()->with('error', 'Tidak bisa menghapus akun sendiri!');
        }

        // Tidak boleh hapus admin lain
        if ($user->isAdmin()) {
            return back()->with('error', 'Tidak bisa menghapus akun admin!');
        }

        $user->delete();

        return back()->with('success', 'User berhasil dihapus!');
    }
}