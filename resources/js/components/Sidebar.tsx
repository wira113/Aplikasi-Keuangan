// resources/js/Components/Sidebar.tsx

import { Link, usePage } from '@inertiajs/react';

const menuItems = [
    { href: '/dashboard',        icon: '📊', label: 'Dashboard'    },
    { href: '/incomes',          icon: '💰', label: 'Pemasukan'    },
    { href: '/expenses',         icon: '💸', label: 'Pengeluaran'  },
    { href: '/charts',           icon: '📈', label: 'Chart'        },
];

export default function Sidebar() {
    const { url } = usePage();

    return (
        <aside className="w-64 min-h-screen bg-white border-r border-gray-100 flex flex-col">
            {/* Logo */}
            <div className="p-6 border-b border-gray-100">
                <div className="flex items-center gap-3">
                    <img src="/logo.png" alt="FinansialKu Logo" className="w-10 h-10 object-contain rounded-xl" />
                    <div>
                        <h1 className="font-bold text-gray-900 text-sm">FinansialKu</h1>
                        <p className="text-xs text-gray-400">Kelola keuangan anda</p>
                    </div>
                </div>
            </div>

            {/* Menu */}
            <nav className="flex-1 p-4 space-y-1">
                {menuItems.map((item) => {
                    const isActive = url === item.href;
                    return (
                        <Link
                            key={item.href}
                            href={item.href}
                            className={`
                                flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium
                                transition-all duration-150
                                ${isActive
                                    ? 'bg-indigo-50 text-indigo-700'
                                    : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'
                                }
                            `}
                        >
                            <span className="text-lg">{item.icon}</span>
                            {item.label}
                            {isActive && (
                                <span className="ml-auto w-1.5 h-1.5 bg-indigo-600 rounded-full"></span>
                            )}
                        </Link>
                    );
                })}
            </nav>

            {/* User Info + Logout */}
            <div className="p-4 border-t border-gray-100">
                <UserMenu />
            </div>
        </aside>
    );
}

function UserMenu() {
    const { auth } = usePage().props as any;

    return (
        <div className="flex items-center gap-3">
            {/* Avatar */}
            <div className="w-9 h-9 bg-indigo-100 rounded-xl flex items-center justify-center text-indigo-700 font-bold text-sm">
                {auth?.user?.name?.charAt(0).toUpperCase() ?? 'U'}
            </div>
            <div className="flex-1 min-w-0">
                <p className="text-sm font-medium text-gray-900 truncate">
                    {auth?.user?.name ?? 'User'}
                </p>
                <p className="text-xs text-gray-400 truncate">
                    {auth?.user?.email ?? ''}
                </p>
            </div>
            {/* Tombol Logout */}
            <Link
                href="/logout"
                method="post"
                as="button"
                className="flex items-center gap-1.5 px-3 py-1.5 text-sm font-medium text-red-500 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                title="Logout"
            >
                <svg xmlns="http://www.w3.org/2000/svg" className="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                    <path strokeLinecap="round" strokeLinejoin="round" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a2 2 0 01-2 2H5a2 2 0 01-2-2V7a2 2 0 012-2h6a2 2 0 012 2v1" />
                </svg>
                Keluar
            </Link>
        </div>
    );
}