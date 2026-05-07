<?php

namespace App\Http\Middleware;

use Illuminate\Http\Request;
use Inertia\Middleware;

class HandleInertiaRequests extends Middleware
{
    /**
     * The root template that's loaded on the first page visit.
     *
     * @see https://inertiajs.com/server-side-setup#root-template
     *
     * @var string
     */
    protected $rootView = 'app';

    /**
     * Determines the current asset version.
     *
     * @see https://inertiajs.com/asset-versioning
     */
    public function version(Request $request): ?string
    {
        return parent::version($request);
    }

    /**
     * Fungsi share: Mendefinisikan data yang akan dibagikan secara GLOBAL 
     * ke SELURUH komponen React tanpa perlu dikirim manual dari Controller.
     */
    public function share(Request $request): array
    {
        return [
            ...parent::share($request), // Data bawaan Inertia (errors, flash messages)
            
            // Nama aplikasi dari .env
            'name' => config('app.name'),
            
            // Data Autentikasi: Sangat berguna untuk mengecek user yang login di UI.
            'auth' => [
                'user' => $request->user(),
            ],
            
            // Status sidebar (terbuka/tertutup) disimpan di cookie
            'sidebarOpen' => ! $request->hasCookie('sidebar_state') || $request->cookie('sidebar_state') === 'true',
        ];
    }
}
