import { ReactNode } from 'react';
import { Link, usePage } from '@inertiajs/react';

interface Props {
    children: ReactNode;
    header?: string;
}

const menuItems = [
    { href: '/atmin',        icon: '📊', label: 'Dashboard' },
    { href: '/atmin/users',  icon: '👥', label: 'Kelola User' },
    { href: '/atmin/admins', icon: '👑', label: 'Kelola Admin' },
];

export default function AdminLayout({ children, header }: Props) {
    const { url } = usePage();
    const { auth } = usePage().props as any;

    return (
        <div className="flex min-h-screen bg-gray-50">
            {/* Sidebar Admin */}
            <aside className="w-64 min-h-screen flex flex-col" style={{ backgroundColor: '#1a1a2e' }}>
                {/* Logo */}
                <div className="p-6 border-b border-white/10">
                    <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-xl flex items-center justify-center text-xl"
                             style={{ backgroundColor: '#e85d04' }}>
                            👑
                        </div>
                        <div>
                            <h1 className="font-bold text-white text-sm">Admin Panel</h1>
                            <p className="text-xs" style={{ color: '#f48c06' }}>Expense Tracker</p>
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
                                className="flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium transition-all duration-150"
                                style={{
                                    backgroundColor: isActive ? '#e85d04' : 'transparent',
                                    color: isActive ? '#ffffff' : '#9ca3af',
                                }}
                            >
                                <span className="text-lg">{item.icon}</span>
                                {item.label}
                                {isActive && (
                                    <span className="ml-auto w-1.5 h-1.5 bg-white rounded-full"></span>
                                )}
                            </Link>
                        );
                    })}
                </nav>

                {/* Divider + Link ke User Area */}
                <div className="p-4 border-t border-white/10 space-y-2">
                    <Link
                        href="/dashboard"
                        className="flex items-center gap-3 px-4 py-2.5 rounded-xl text-sm font-medium transition-all"
                        style={{ color: '#9ca3af' }}
                    >
                        <span>🏠</span> Kembali ke App
                    </Link>

                    {/* User Info */}
                    <div className="flex items-center gap-3 px-2 pt-2">
                        <div className="w-8 h-8 rounded-lg flex items-center justify-center text-sm font-bold text-white"
                             style={{ backgroundColor: '#e85d04' }}>
                            {auth?.user?.name?.charAt(0).toUpperCase() ?? 'A'}
                        </div>
                        <div className="flex-1 min-w-0">
                            <p className="text-xs font-medium text-white truncate">{auth?.user?.name}</p>
                            <p className="text-xs" style={{ color: '#f48c06' }}>Administrator</p>
                        </div>
                        <Link
                            href="/logout"
                            method="post"
                            as="button"
                            className="text-xs px-2 py-1 rounded-lg transition-colors"
                            style={{ color: '#9ca3af' }}
                            title="Logout"
                        >
                            🚪
                        </Link>
                    </div>
                </div>
            </aside>

            {/* Main Content */}
            <div className="flex-1 flex flex-col">
                {/* Top Bar */}
                <header className="bg-white border-b border-gray-100 px-8 py-4 flex items-center justify-between">
                    <h2 className="text-lg font-bold text-gray-900">{header}</h2>
                    <div className="flex items-center gap-2">
                        <span className="text-xs px-3 py-1 rounded-full font-semibold text-white"
                              style={{ backgroundColor: '#e85d04' }}>
                            👑 Admin
                        </span>
                    </div>
                </header>

                {/* Content */}
                <main className="flex-1 p-8">
                    {children}
                </main>
            </div>
        </div>
    );
}