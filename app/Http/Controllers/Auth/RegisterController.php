<?php
// app/Http/Controllers/Auth/RegisterController.php
 
namespace App\Http\Controllers\Auth;
 
use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Auth\Events\Registered;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Inertia\Inertia;
use Inertia\Response;
 
class RegisterController extends Controller
{
    /**
     * Menampilkan halaman registrasi.
     * GET /register
     */
    public function create(): Response
    {
        return Inertia::render('Auth/Register');
    }
 
    /**
     * Memproses data pendaftaran akun baru.
     * POST /register
     */
    public function store(Request $request): RedirectResponse
    {
        // 1. Validasi: Memastikan nama, email unik, dan password cocok dengan konfirmasi.
        $validated = $request->validate([
            'name'     => ['required', 'string', 'max:255'],
            'email'    => ['required', 'string', 'email', 'max:255', 'unique:users'],
            'password' => ['required', 'min:6', 'confirmed'],
        ], [
            'name.required'      => 'Nama wajib diisi.',
            'email.required'     => 'Email wajib diisi.',
            'email.email'        => 'Format email tidak valid.',
            'email.unique'       => 'Email sudah terdaftar.',
            'password.required'  => 'Password wajib diisi.',
            'password.min'       => 'Password minimal 6 karakter.',
            'password.confirmed' => 'Konfirmasi password tidak cocok.',
        ]);
 
        // 2. Eloquent Create: Menyimpan data user baru ke tabel 'users'.
        $user = User::create([
            'name'     => $validated['name'],
            'email'    => $validated['email'],
            'password' => Hash::make($validated['password']), // Enkripsi password sebelum disimpan.
        ]);
 
        // 3. Auto Login: Setelah akun dibuat, user langsung masuk ke sistem.
        Auth::login($user);
 
        // Arahkan ke dashboard.
        return redirect('/dashboard');
    }
}