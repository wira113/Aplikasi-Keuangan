import { Head, Link, router } from '@inertiajs/react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { useState } from 'react';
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
    expenses: Expense[];
    categories: Category[];
    total: number;
    filters: {
        category_id?: string;
        month?: string;
        search?: string;
    };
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
        month: 'long',
        year: 'numeric',
    });

export default function Index({ expenses, categories, total, filters, pieChartData }: Props) {
    const [search, setSearch] = useState(filters.search ?? '');
    const [categoryId, setCategoryId] = useState(filters.category_id ?? '');
    const [month, setMonth] = useState(filters.month ?? '');

    const handleFilter = () => {
        router.get('/expenses', {
            search,
            category_id: categoryId,
            month,
        }, { preserveState: true });
    };

    const handleDelete = (id: number) => {
        if (confirm('Yakin ingin menghapus pengeluaran ini?')) {
            router.delete(`/expenses/${id}`);
        }
    };

    const handleReset = () => {
        setSearch('');
        setCategoryId('');
        setMonth('');
        router.get('/expenses');
    };

    return (
        <AuthenticatedLayout header="Pengeluaran">
            <Head title="Pengeluaran" />

            {/* Header + Tombol Tambah */}
            <div className="flex items-center justify-between mb-6">
                <div>
                    <p className="text-gray-500 text-sm">
                        {expenses.length} transaksi · Total:{' '}
                        <span className="font-bold text-red-500">{formatRupiah(total)}</span>
                    </p>
                </div>
                <Link
                    href="/expenses/create"
                    className="flex items-center gap-2 px-4 py-2.5 bg-indigo-600 text-white text-sm font-semibold rounded-xl hover:bg-indigo-700 transition-colors shadow-sm"
                >
                    ➕ Tambah Pengeluaran
                </Link>
            </div>

            {/* Filter */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-5 mb-6">
                <div className="grid grid-cols-1 sm:grid-cols-4 gap-3">
                    {/* Search */}
                    <input
                        type="text"
                        placeholder="🔍 Cari keterangan..."
                        value={search}
                        onChange={(e) => setSearch(e.target.value)}
                        onKeyDown={(e) => e.key === 'Enter' && handleFilter()}
                        className="px-4 py-2.5 rounded-xl border border-gray-200 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-gray-50"
                    />

                    {/* Filter Kategori */}
                    <select
                        value={categoryId}
                        onChange={(e) => setCategoryId(e.target.value)}
                        className="px-4 py-2.5 rounded-xl border border-gray-200 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-gray-50"
                    >
                        <option value="">Semua Kategori</option>
                        {categories.map((cat) => (
                            <option key={cat.id} value={cat.id}>
                                {cat.icon} {cat.name}
                            </option>
                        ))}
                    </select>

                    {/* Filter Bulan */}
                    <input
                        type="month"
                        value={month}
                        onChange={(e) => setMonth(e.target.value)}
                        className="px-4 py-2.5 rounded-xl border border-gray-200 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-gray-50"
                    />

                    {/* Tombol Filter & Reset */}
                    <div className="flex gap-2">
                        <button
                            onClick={handleFilter}
                            className="flex-1 px-4 py-2.5 bg-indigo-600 text-white text-sm font-semibold rounded-xl hover:bg-indigo-700 transition-colors"
                        >
                            Filter
                        </button>
                        <button
                            onClick={handleReset}
                            className="px-4 py-2.5 bg-gray-100 text-gray-600 text-sm font-semibold rounded-xl hover:bg-gray-200 transition-colors"
                        >
                            Reset
                        </button>
                    </div>
                </div>
            </div>

            {/* Tabel */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden mb-6">
                {expenses.length === 0 ? (
                    <div className="p-16 text-center">
                        <p className="text-5xl mb-4">📭</p>
                        <p className="text-gray-500 font-medium text-lg">Tidak ada pengeluaran</p>
                        <p className="text-gray-400 text-sm mt-1 mb-6">
                            {Object.values(filters).some(Boolean)
                                ? 'Coba ubah filter pencarian'
                                : 'Mulai catat pengeluaran pertamamu!'}
                        </p>
                        {!Object.values(filters).some(Boolean) && (
                            <Link
                                href="/expenses/create"
                                className="inline-block px-5 py-2.5 bg-indigo-600 text-white text-sm font-semibold rounded-xl hover:bg-indigo-700"
                            >
                                + Tambah Sekarang
                            </Link>
                        )}
                    </div>
                ) : (
                    <table className="w-full">
                        <thead>
                            <tr className="bg-gray-50 border-b border-gray-100">
                                <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Tanggal</th>
                                <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Keterangan</th>
                                <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Kategori</th>
                                <th className="text-right px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Nominal</th>
                                <th className="text-center px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Aksi</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-50">
                            {expenses.map((expense) => (
                                <tr key={expense.id} className="hover:bg-gray-50 transition-colors">
                                    <td className="px-6 py-4 text-sm text-gray-500 whitespace-nowrap">
                                        {formatDate(expense.date)}
                                    </td>
                                    <td className="px-6 py-4 text-sm font-medium text-gray-900">
                                        {expense.description}
                                    </td>
                                    <td className="px-6 py-4">
                                        <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                                            {expense.category.icon} {expense.category.name}
                                        </span>
                                    </td>
                                    <td className="px-6 py-4 text-sm font-bold text-red-500 text-right whitespace-nowrap">
                                        -{formatRupiah(expense.amount)}
                                    </td>
                                    <td className="px-6 py-4">
                                        <div className="flex items-center justify-center gap-2">
                                            <Link
                                                href={`/expenses/${expense.id}/edit`}
                                                className="px-3 py-1.5 text-xs font-semibold text-indigo-600 bg-indigo-50 rounded-lg hover:bg-indigo-100 transition-colors"
                                            >
                                                ✏️ Edit
                                            </Link>
                                            <button
                                                onClick={() => handleDelete(expense.id)}
                                                className="px-3 py-1.5 text-xs font-semibold text-red-600 bg-red-50 rounded-lg hover:bg-red-100 transition-colors"
                                            >
                                                🗑️ Hapus
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                        {/* Total */}
                        <tfoot>
                            <tr className="bg-gray-50 border-t border-gray-200">
                                <td colSpan={3} className="px-6 py-4 text-sm font-bold text-gray-700">
                                    Total ({expenses.length} transaksi)
                                </td>
                                <td className="px-6 py-4 text-sm font-bold text-red-500 text-right">
                                    -{formatRupiah(total)}
                                </td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                )}
            </div>

            {/* Pie Chart Distribusi Pengeluaran */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-6 mb-6">
                <h3 className="font-bold text-gray-900 border-b border-gray-100 pb-4 mb-4">
                    Distribusi Kategori
                </h3>
                {pieChartData.length === 0 ? (
                    <div className="p-8 text-center flex-1 flex flex-col justify-center">
                        <p className="text-sm text-gray-400">Belum ada data</p>
                    </div>
                ) : (
                    <div className="h-[300px]">
                        <ResponsiveContainer width="100%" height="100%">
                            <PieChart>
                                <Pie
                                    data={pieChartData}
                                    cx="50%"
                                    cy="45%"
                                    innerRadius={65}
                                    outerRadius={90}
                                    paddingAngle={5}
                                    dataKey="value"
                                >
                                    {pieChartData.map((entry, index) => (
                                        <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                                    ))}
                                </Pie>
                                <Tooltip
                                    formatter={(value: any) => formatRupiah(Number(value))}
                                    contentStyle={{ borderRadius: '12px', border: 'none', boxShadow: '0 4px 6px -1px rgb(0 0 0 / 0.1)' }}
                                />
                                <Legend verticalAlign="bottom" height={36} iconType="circle" />
                            </PieChart>
                        </ResponsiveContainer>
                    </div>
                )}
            </div>
        </AuthenticatedLayout>
    );
}