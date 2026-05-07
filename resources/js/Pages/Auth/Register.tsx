// resources/js/Pages/Auth/Register.tsx

import { Head, Link, useForm } from '@inertiajs/react';
import { FormEventHandler } from 'react';

export default function Register() {
    /**
     * useForm: Mengelola data pendaftaran (nama, email, password).
     * password_confirmation otomatis digunakan Laravel untuk validasi 'confirmed'.
     */
    const { data, setData, post, processing, errors, reset } = useForm({
        name: '',
        email: '',
        password: '',
        password_confirmation: '',
    });
 
    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        
        // Mengirim data ke route POST /register
        post('/register', {
            // Reset field password jika proses pendaftaran selesai (baik sukses/gagal).
            onFinish: () => reset('password', 'password_confirmation'),
        });
    };

    return (
        <>
            <Head title="Daftar" />

            <div className="flex min-h-screen items-center justify-center bg-gradient-to-br from-indigo-50 via-white to-purple-50 p-4">
                <div className="w-full max-w-md">
                    {/* Header */}
                    <div className="mb-8 text-center">
                        <div className="mb-4 inline-flex h-16 w-16 items-center justify-center rounded-2xl shadow-lg bg-white overflow-hidden">
                            <img src="/logo.png" alt="Expense Tracker Logo" className="w-full h-full object-contain p-2" />
                        </div>
                        <h1 className="text-3xl font-bold text-gray-900">
                            Expense Tracker
                        </h1>
                        <p className="mt-2 text-gray-500">Buat akun baru</p>
                    </div>

                    {/* Card Form */}
                    <div className="rounded-2xl border border-gray-100 bg-white p-8 shadow-xl">
                        <form onSubmit={submit} className="space-y-5">
                            {/* Input Nama */}
                            <div>
                                <label
                                    htmlFor="name"
                                    className="mb-1.5 block text-sm font-semibold text-gray-700"
                                >
                                    Nama Lengkap
                                </label>
                                <input
                                    id="name"
                                    type="text"
                                    value={data.name}
                                    onChange={(e) =>
                                        setData('name', e.target.value)
                                    }
                                    placeholder="Budi Santoso"
                                    autoComplete="name"
                                    autoFocus
                                    className={`w-full rounded-xl border px-4 py-3 text-gray-900 placeholder-gray-400 transition-all duration-200 focus:border-transparent focus:ring-2 focus:ring-indigo-500 focus:outline-none ${errors.name ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-gray-50 hover:border-gray-300'} `}
                                />
                                {errors.name && (
                                    <p className="mt-1.5 flex items-center gap-1 text-sm text-red-500">
                                        <span>⚠️</span> {errors.name}
                                    </p>
                                )}
                            </div>

                            {/* Input Email */}
                            <div>
                                <label
                                    htmlFor="email"
                                    className="mb-1.5 block text-sm font-semibold text-gray-700"
                                >
                                    Email
                                </label>
                                <input
                                    id="email"
                                    type="email"
                                    value={data.email}
                                    onChange={(e) =>
                                        setData('email', e.target.value)
                                    }
                                    placeholder="budi@example.com"
                                    autoComplete="email"
                                    className={`w-full rounded-xl border px-4 py-3 text-gray-900 placeholder-gray-400 transition-all duration-200 focus:border-transparent focus:ring-2 focus:ring-indigo-500 focus:outline-none ${errors.email ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-gray-50 hover:border-gray-300'} `}
                                />
                                {errors.email && (
                                    <p className="mt-1.5 flex items-center gap-1 text-sm text-red-500">
                                        <span>⚠️</span> {errors.email}
                                    </p>
                                )}
                            </div>

                            {/* Input Password */}
                            <div>
                                <label
                                    htmlFor="password"
                                    className="mb-1.5 block text-sm font-semibold text-gray-700"
                                >
                                    Password
                                </label>
                                <input
                                    id="password"
                                    type="password"
                                    value={data.password}
                                    onChange={(e) =>
                                        setData('password', e.target.value)
                                    }
                                    placeholder="Minimal 6 karakter"
                                    autoComplete="new-password"
                                    className={`w-full rounded-xl border px-4 py-3 text-gray-900 placeholder-gray-400 transition-all duration-200 focus:border-transparent focus:ring-2 focus:ring-indigo-500 focus:outline-none ${errors.password ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-gray-50 hover:border-gray-300'} `}
                                />
                                {errors.password && (
                                    <p className="mt-1.5 flex items-center gap-1 text-sm text-red-500">
                                        <span>⚠️</span> {errors.password}
                                    </p>
                                )}
                            </div>

                            {/* Konfirmasi Password */}
                            <div>
                                <label
                                    htmlFor="password_confirmation"
                                    className="mb-1.5 block text-sm font-semibold text-gray-700"
                                >
                                    Konfirmasi Password
                                </label>
                                <input
                                    id="password_confirmation"
                                    type="password"
                                    value={data.password_confirmation}
                                    onChange={(e) =>
                                        setData(
                                            'password_confirmation',
                                            e.target.value,
                                        )
                                    }
                                    placeholder="Ulangi password"
                                    autoComplete="new-password"
                                    className={`w-full rounded-xl border px-4 py-3 text-gray-900 placeholder-gray-400 transition-all duration-200 focus:border-transparent focus:ring-2 focus:ring-indigo-500 focus:outline-none ${errors.password_confirmation ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-gray-50 hover:border-gray-300'} `}
                                />
                                {errors.password_confirmation && (
                                    <p className="mt-1.5 flex items-center gap-1 text-sm text-red-500">
                                        <span>⚠️</span>{' '}
                                        {errors.password_confirmation}
                                    </p>
                                )}
                            </div>

                            {/* Tombol Daftar */}
                            <button
                                type="submit"
                                disabled={processing}
                                className={`w-full rounded-xl px-4 py-3 font-semibold text-white shadow-md transition-all duration-200 ${
                                    processing
                                        ? 'cursor-not-allowed bg-indigo-400'
                                        : 'bg-indigo-600 hover:bg-indigo-700 hover:shadow-lg active:scale-[0.98]'
                                } `}
                            >
                                {processing ? (
                                    <span className="flex items-center justify-center gap-2">
                                        <svg
                                            className="h-4 w-4 animate-spin"
                                            viewBox="0 0 24 24"
                                            fill="none"
                                        >
                                            <circle
                                                className="opacity-25"
                                                cx="12"
                                                cy="12"
                                                r="10"
                                                stroke="currentColor"
                                                strokeWidth="4"
                                            />
                                            <path
                                                className="opacity-75"
                                                fill="currentColor"
                                                d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z"
                                            />
                                        </svg>
                                        Memproses...
                                    </span>
                                ) : (
                                    'Buat Akun'
                                )}
                            </button>
                        </form>

                        {/* Divider */}
                        <div className="my-6 flex items-center gap-3">
                            <div className="h-px flex-1 bg-gray-200"></div>
                            <span className="text-sm text-gray-400">atau</span>
                            <div className="h-px flex-1 bg-gray-200"></div>
                        </div>

                        {/* Link ke Login */}
                        <p className="text-center text-sm text-gray-600">
                            Sudah punya akun?{' '}
                            <Link
                                href="/login"
                                className="font-semibold text-indigo-600 hover:text-indigo-700 hover:underline"
                            >
                                Masuk di sini
                            </Link>
                        </p>
                    </div>
                </div>
            </div>
        </>
    );
}
