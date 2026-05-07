import { Head } from '@inertiajs/react';
import AdminLayout from '@/Layouts/AdminLayouts';
import { PieChart, Pie, Cell, Tooltip, ResponsiveContainer, Legend } from 'recharts';

interface Props {
    totalUsers: number;
    totalExpenses: number;
    totalAmount: number;
    newUsersThisMonth: number;
    userChartData: { name: string; value: number }[];
}

const formatRupiah = (amount: number) =>
    new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        minimumFractionDigits: 0,
    }).format(amount);

const COLORS = ['#10b981', '#3b82f6', '#f59e0b', '#e85d04', '#8b5cf6', '#ec4899'];

export default function AdminDashboard({
    totalUsers,
    totalExpenses,
    totalAmount,
    newUsersThisMonth,
    userChartData,
}: Props) {
    return (
        <AdminLayout header="Dashboard Admin">
            <Head title="Admin Dashboard" />

            {/* Stat Cards */}
            <div className="mb-8 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
                {[
                    {
                        label: 'Total Users',
                        value: totalUsers,
                        icon: '👥',
                        suffix: 'user',
                        color: '#3b82f6',
                    },
                    {
                        label: 'User Baru Bulan Ini',
                        value: newUsersThisMonth,
                        icon: '🆕',
                        suffix: 'user baru',
                        color: '#10b981',
                    },
                    {
                        label: 'Total Transaksi',
                        value: totalExpenses,
                        icon: '📋',
                        suffix: 'transaksi',
                        color: '#f59e0b',
                    },
                    {
                        label: 'Total Pengeluaran',
                        value: null,
                        icon: '💰',
                        rupiah: totalAmount,
                        color: '#e85d04',
                    },
                ].map((card, i) => (
                    <div
                        key={i}
                        className="rounded-2xl border border-gray-100 bg-white p-6 shadow-sm"
                    >
                        <div className="mb-4 flex items-center justify-between">
                            <span className="text-sm font-medium text-gray-500">
                                {card.label}
                            </span>
                            <div
                                className="flex h-10 w-10 items-center justify-center rounded-xl text-xl"
                                style={{ backgroundColor: card.color + '20' }}
                            >
                                {card.icon}
                            </div>
                        </div>
                        <p className="text-2xl font-bold text-gray-900">
                            {card.rupiah !== undefined
                                ? formatRupiah(card.rupiah)
                                : `${card.value?.toLocaleString('id-ID')} ${card.suffix}`}
                        </p>
                    </div>
                ))}
            </div>

            <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
                {/* User Growth Chart */}
                <div className="rounded-2xl border border-gray-100 bg-white p-6 shadow-sm">
                    <div className="mb-4 flex items-center justify-between border-b border-gray-100 pb-4">
                        <div>
                            <h3 className="text-lg font-bold text-gray-900">Pertumbuhan User</h3>
                            <p className="text-xs text-gray-500">Pendaftaran user baru 6 bulan terakhir</p>
                        </div>
                        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-blue-50 text-xl text-blue-500">
                            📈
                        </div>
                    </div>
                    
                    <div className="h-64 w-full">
                        {userChartData && userChartData.length > 0 ? (
                            <ResponsiveContainer width="100%" height="100%">
                                <PieChart>
                                    <Pie
                                        data={userChartData}
                                        cx="50%"
                                        cy="50%"
                                        innerRadius={60}
                                        outerRadius={80}
                                        paddingAngle={5}
                                        dataKey="value"
                                    >
                                        {userChartData.map((entry, index) => (
                                            <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                                        ))}
                                    </Pie>
                                    <Tooltip 
                                        formatter={(value: any) => [`${value} User`, 'Baru']}
                                        contentStyle={{ borderRadius: '12px', border: 'none', boxShadow: '0 4px 6px -1px rgb(0 0 0 / 0.1)' }}
                                    />
                                    <Legend iconType="circle" />
                                </PieChart>
                            </ResponsiveContainer>
                        ) : (
                            <div className="flex h-full items-center justify-center text-sm text-gray-400">
                                Belum ada data pendaftaran user
                            </div>
                        )}
                    </div>
                </div>

                {/* Privacy Notice Panel */}
                <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-gray-200 bg-white p-12 text-center h-full">
                    <div className="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-orange-50 text-2xl">
                        🔒
                    </div>
                    <h3 className="text-lg font-bold text-gray-900">Mode Privasi Admin Aktif</h3>
                    <p className="mx-auto mt-2 max-w-sm text-sm text-gray-500">
                        Sesuai kebijakan keamanan baru, detail data transaksi individu dan grafik performa pengguna telah dinonaktifkan untuk menjaga privasi data pengguna.
                    </p>
                </div>
            </div>
        </AdminLayout>
    );
}
