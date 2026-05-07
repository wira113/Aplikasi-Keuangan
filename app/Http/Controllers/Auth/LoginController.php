<?php
// app/Http/Controllers/Auth/LoginController.php
 
namespace App\Http\Controllers\Auth;
 
use App\Http\Controllers\Controller;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Inertia\Inertia;
use Inertia\Response;
 
class LoginController extends Controller
{
    /**
     * Menampilkan halaman login menggunakan Inertia.
     * GET /login
     */
    public function create(): Response
    {
        // Inertia::render akan mencari file .tsx di resources/js/Pages/
        return Inertia::render('Auth/Login');
    }
 
    /**
     * Memproses data login yang dikirim oleh user.
     * POST /login
     */
    public function store(Request $request): RedirectResponse
    {
        // 1. Validasi input: Memastikan email valid dan password minimal 6 karakter.
        $credentials = $request->validate([
            'email'    => ['required', 'email'],
            'password' => ['required', 'min:6'],
        ], [
            // Pesan error kustom untuk memberikan feedback yang jelas ke user.
            'email.required'    => 'Email wajib diisi.',
            'email.email'       => 'Format email tidak valid.',
            'password.required' => 'Password wajib diisi.',
            'password.min'      => 'Password minimal 6 karakter.',
        ]);

        $remember = $request->boolean('remember');
        
       if (Auth::attempt($credentials, $remember)) {
    $request->session()->regenerate();

    if (Auth::user()->is_admin) {
        return redirect('/atmin');
    }

    return redirect()->intended('/dashboard');
}  

        // 3. Jika gagal: Kembali ke halaman sebelumnya dengan pesan error.
        return back()->withErrors([
            'email' => 'Email atau password salah.',
        ]);
    }

    /**
     * Memproses logout (menghapus sesi user).
     * POST /logout
     */
    public function destroy(Request $request): RedirectResponse
    {
        // Keluar dari sistem autentikasi
        Auth::logout();

        // Hapus data session dan token CSRF untuk keamanan
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        // Kembali ke halaman login
        return redirect('/login');
    }
}