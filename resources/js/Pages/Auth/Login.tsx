// resources/js/Pages/Auth/Login.tsx
 
import { Head, Link, useForm } from '@inertiajs/react';
import { FormEventHandler } from 'react';
 
export default function Login() {
    /**
     * useForm dari Inertia: Hook canggih untuk mengelola state form, 
     * validasi error, dan status loading (processing) secara otomatis.
     */
    const { data, setData, post, processing, errors, reset } = useForm({
        email: '',
        password: '',
        remember: false,
    });
 
    /**
     * Fungsi submit yang dipanggil saat form dikirim (onSubmit).
     */
    const submit: FormEventHandler = (e) => {
        e.preventDefault(); // Mencegah reload halaman bawaan browser.
        
        // Mengirim data ke route POST /login di Laravel.
        post('/login', {
            onFinish: () => reset('password'), // Reset field password setelah proses selesai.
        });
    };
 
    return (
        <>
            <Head title="Login" />
            <meta name="viewport" content="width=device-width, initial-scale=1" />
            <meta name="description" content="Aplikasi Keuangan" />

 
            <div className="min-h-screen bg-gradient-to-br from-indigo-50 via-white to-purple-50 flex items-center justify-center p-4">
                <div className="w-full max-w-md">
 
                    {/* Header */}
                    <div className="text-center mb-8">
                        <div className="inline-flex items-center justify-center w-16 h-16 bg-white rounded-2xl mb-4 shadow-lg overflow-hidden">
                            <img src="/logo.png" alt="Expense Tracker Logo" className="w-full h-full object-contain p-2" />
                        </div>
                        <h1 className="text-3xl font-bold text-gray-900">Expense Tracker</h1>
                        <p className="text-gray-500 mt-2">Masuk ke akun kamu</p>
                    </div>
 
                    {/* Card Form */}
                    <div className="bg-white rounded-2xl shadow-xl p-8 border border-gray-100">
                        <form onSubmit={submit} className="space-y-5">
 
                            <div>
                                <label
                                    htmlFor="email"
                                    className="block text-sm font-semibold text-gray-700 mb-1.5"
                                >
                                    Email
                                </label>
                                <input
                                    id="email"
                                    type="email"
                                    maxLength={255}
                                    value={data.email}
                                    onChange={(e) => setData('email', e.target.value)}
                                    placeholder="budi@example.com"
                                    autoComplete="email"
                                    autoFocus
                                    className={`
                                        w-full px-4 py-3 rounded-xl border text-gray-900
                                        placeholder-gray-400 transition-all duration-200
                                        focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent
                                        ${errors.email
                                            ? 'border-red-400 bg-red-50'
                                            : 'border-gray-200 bg-gray-50 hover:border-gray-300'
                                        }
                                    `}
                                />
                                {errors.email && (
                                    <p className="mt-1.5 text-sm text-red-500 flex items-center gap-1">
                                        <span>⚠️</span> {errors.email}
                                    </p>
                                )}
                            </div>
 
                            <div>
                                <label
                                    htmlFor="password"
                                    className="block text-sm font-semibold text-gray-700 mb-1.5"
                                >
                                    Password
                                </label>
                                <input
                                    id="password"
                                    type="password"
                                    maxLength={255}
                                    value={data.password}
                                    onChange={(e) => setData('password', e.target.value)}
                                    placeholder="••••••••"
                                    autoComplete="current-password"
                                    className={`
                                        w-full px-4 py-3 rounded-xl border text-gray-900
                                        placeholder-gray-400 transition-all duration-200
                                        focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent
                                        ${errors.password
                                            ? 'border-red-400 bg-red-50'
                                            : 'border-gray-200 bg-gray-50 hover:border-gray-300'
                                        }
                                    `}
                                />
                                {errors.password && (
                                    <p className="mt-1.5 text-sm text-red-500 flex items-center gap-1">
                                        <span>⚠️</span> {errors.password}
                                    </p>
                                )}
                            </div>
 
                            <div className="flex items-center">
                                <input
                                    id="remember"
                                    type="checkbox"
                                    checked={data.remember}
                                    onChange={(e) => setData('remember', e.target.checked)}
                                    className="w-4 h-4 text-indigo-600 border-gray-300 rounded cursor-pointer"
                                />
                                <label
                                    htmlFor="remember"
                                    className="ml-2 text-sm text-gray-600 cursor-pointer"
                                >
                                    Ingat saya
                                </label>
                            </div>
 
                            <button
                                type="submit"
                                disabled={processing}
                                className={`
                                    relative w-full py-3.5 px-4 rounded-xl font-bold text-white text-base
                                    transition-all duration-200
                                    ${processing
                                        ? 'bg-indigo-400 cursor-not-allowed opacity-80'
                                        : 'bg-gradient-to-r from-indigo-600 to-violet-600 hover:from-indigo-700 hover:to-violet-700 shadow-lg shadow-indigo-500/30 hover:shadow-indigo-500/50 active:scale-[0.98]'
                                    }
                                `}
                            >
                                {processing ? (
                                    <span className="flex items-center justify-center gap-2">
                                        <svg className="animate-spin h-4 w-4" viewBox="0 0 24 24" fill="none">
                                            <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"/>
                                            <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z"/>
                                        </svg>
                                        Sedang masuk...
                                    </span>
                                ) : (
                                    <span className="flex items-center justify-center gap-2">
                                        Masuk
                                        <svg xmlns="http://www.w3.org/2000/svg" className="h-4 w-4 transition-transform group-hover:translate-x-1" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2.5}>
                                            <path strokeLinecap="round" strokeLinejoin="round" d="M13 7l5 5m0 0l-5 5m5-5H6" />
                                        </svg>
                                    </span>
                                )}
                            </button>
 
                        </form>
 
                        {/* Divider */}
                        <div className="my-6 flex items-center gap-3">
                            <div className="flex-1 h-px bg-gray-200"></div>
                            <span className="text-sm text-gray-400">atau</span>
                            <div className="flex-1 h-px bg-gray-200"></div>
                        </div>
 
                        {/* Link ke Register */}
                        <p className="text-center text-sm text-gray-600">
                            Belum punya akun?{' '}
                            <Link
                                href="/register"
                                className="font-semibold text-indigo-600 hover:text-indigo-700 hover:underline"
                            >
                                Daftar sekarang
                            </Link>
                        </p>
                    </div>
 
                    {/* Info akun demo */}
                    <div className="mt-4 p-4 bg-amber-50 border border-amber-200 rounded-xl text-sm text-amber-700 text-center">
                        <strong>Akun Demo:</strong> user@gmail.com / password123
                    </div>
                </div>
            </div>
        </>
    );
}