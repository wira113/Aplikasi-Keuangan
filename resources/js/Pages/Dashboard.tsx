// resources/js/Pages/Dashboard.tsx

import { Head } from '@inertiajs/react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import StatCard from '@/components/Statcard';
import { PieChart, Pie, Cell, ResponsiveContainer, Tooltip, Legend } from 'recharts';

const COLORS = ['#f97316', '#3b82f6', '#8b5cf6', '#ec4899', '#22c55e', '#ef4444', '#f59e0b', '#10b981'];

interface Category {
    id: number;
    name: string;
    icon: string;
    color: string;
}

interface Expense {
    id: number;
    description: string;
    amount: number;
    date: string;
    category: Category;
}

interface Props {
    user: { name: string; email: string };
    totalExpenses: number;
    totalIncomes: number;
    balance: number;
    totalThisMonth: number;
    totalThisWeek: number;
    totalToday: number;
    recentExpenses: Expense[];
    pieChartData: { name: string; value: number }[];
}

const formatRupiah = (amount: number) =>
    new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        minimumFractionDigits: 0,
    }).format(amount);

const formatDate = (dateStr: string) =>
    new Date(dateStr).toLocaleDateString('id-ID', {
        day: 'numeric',
        month: 'short',
        year: 'numeric',
    });

export default function Dashboard({
    user,
    totalExpenses,
    totalIncomes,
    balance,
    totalThisMonth,
    totalThisWeek,
    totalToday,
    recentExpenses,
    pieChartData,
}: Props) {
    return (
        <AuthenticatedLayout header={`Selamat datang, ${user.name} 👋`}>
            <Head title="Dashboard" />

            {/* Stat Cards */}
            <div className="mb-8 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
                <StatCard
                    title="Total Saldo"
                    amount={balance}
                    icon="💳"
                    color="bg-indigo-50"
                    subtitle="Pemasukan - Pengeluaran"
                />
                <StatCard
                    title="Pemasukan"
                    amount={totalIncomes}
                    icon="📥"
                    color="bg-green-50"
                    subtitle="Total pemasukan"
                />
                <StatCard
                    title="Pengeluaran"
                    amount={totalExpenses}
                    icon="📤"
                    color="bg-red-50"
                    subtitle="Total pengeluaran"
                />
                <StatCard
                    title="Bulan Ini"
                    amount={totalThisMonth}
                    icon="📅"
                    color="bg-blue-50"
                    subtitle={new Date().toLocaleDateString('id-ID', {
                        month: 'long',
                        year: 'numeric',
                    })}
                />
                <StatCard
                    title="Minggu Ini"
                    amount={totalThisWeek}
                    icon="📆"
                    color="bg-green-50"
                    subtitle="7 hari terakhir"
                />
                <StatCard
                    title="Hari Ini"
                    amount={totalToday}
                    icon="🕐"
                    color="bg-orange-50"
                    subtitle={new Date().toLocaleDateString('id-ID', {
                        weekday: 'long',
                    })}
                />
            </div>

            <div className="grid grid-cols-1 gap-6">
                {/* Tabel Pengeluaran Terbaru */}
                <div className="rounded-2xl border border-gray-100 bg-white shadow-sm">
                    <div className="flex items-center justify-between border-b border-gray-100 p-6">
                        <h3 className="font-bold text-gray-900">
                            Pengeluaran Terbaru
                        </h3>
                        <a
                            href="/expenses"
                            className="text-sm font-medium text-indigo-600 hover:text-indigo-700"
                        >
                            Lihat semua →
                        </a>
                    </div>

                    {recentExpenses.length === 0 ? (
                        <div className="p-12 text-center">
                            <p className="mb-3 text-4xl">📭</p>
                            <p className="font-medium text-gray-500">
                                Belum ada pengeluaran
                            </p>
                            <p className="mt-1 text-sm text-gray-400">
                                Mulai catat pengeluaran pertamamu!
                            </p>
                            <a
                                href="/expenses/create"
                                className="mt-4 inline-block rounded-xl bg-indigo-600 px-4 py-2 text-sm text-white hover:bg-indigo-700"
                            >
                                + Tambah Sekarang
                            </a>
                        </div>
                    ) : (
                        <div className="divide-y divide-gray-50">
                            {recentExpenses.map((expense) => (
                                <div
                                    key={expense.id}
                                    className="flex items-center gap-4 p-5 transition-colors hover:bg-gray-50"
                                >
                                    {/* Icon Kategori */}
                                    <div className="flex h-10 w-10 flex-shrink-0 items-center justify-center rounded-xl bg-gray-100 text-xl">
                                        {expense.category.icon}
                                    </div>

                                    {/* Info */}
                                    <div className="min-w-0 flex-1">
                                        <p className="truncate font-medium text-gray-900">
                                            {expense.description}
                                        </p>
                                        <p className="mt-0.5 text-xs text-gray-400">
                                            {expense.category.name} •{' '}
                                            {formatDate(expense.date)}
                                        </p>
                                    </div>

                                    {/* Amount */}
                                    <p className="flex-shrink-0 font-bold text-red-500">
                                        -{formatRupiah(expense.amount)}
                                    </p>
                                </div>
                            ))}
                        </div>
                    )}
                </div>
            </div>
        </AuthenticatedLayout>
    );
}

