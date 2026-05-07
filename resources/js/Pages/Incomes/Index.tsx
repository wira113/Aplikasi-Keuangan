import { Head, Link, router } from '@inertiajs/react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { useState } from 'react';

interface Income {
    id: number;
    source: string;
    description: string;
    amount: number;
    date: string;
}

interface Props {
    incomes: Income[];
    total: number;
    filters: {
        month?: string;
        search?: string;
    };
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

export default function Index({ incomes, total, filters }: Props) {
    const [search, setSearch] = useState(filters.search ?? '');
    const [month, setMonth] = useState(filters.month ?? '');

    const handleFilter = () => {
        router.get('/incomes', {
            search,
            month,
        }, { preserveState: true });
    };

    const handleDelete = (id: number) => {
        if (confirm('Yakin ingin menghapus pemasukan ini?')) {
            router.delete(`/incomes/${id}`);
        }
    };

    const handleReset = () => {
        setSearch('');
        setMonth('');
        router.get('/incomes');
    };

    return (
        <AuthenticatedLayout header="Pemasukan">
            <Head title="Pemasukan" />

            {/* Header + Tombol Tambah */}
            <div className="flex items-center justify-between mb-6">
                <div>
                    <p className="text-gray-500 text-sm">
                        {incomes.length} transaksi · Total:{' '}
                        <span className="font-bold text-green-500">{formatRupiah(total)}</span>
                    </p>
                </div>
                <Link
                    href="/incomes/create"
                    className="flex items-center gap-2 px-4 py-2.5 bg-indigo-600 text-white text-sm font-semibold rounded-xl hover:bg-indigo-700 transition-colors shadow-sm"
                >
                    ➕ Tambah Pemasukan
                </Link>
            </div>

            {/* Filter */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-5 mb-6">
                <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                    {/* Search */}
                    <input
                        type="text"
                        placeholder="🔍 Cari sumber atau keterangan..."
                        value={search}
                        onChange={(e) => setSearch(e.target.value)}
                        onKeyDown={(e) => e.key === 'Enter' && handleFilter()}
                        className="px-4 py-2.5 rounded-xl border border-gray-200 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-gray-50"
                    />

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
                {incomes.length === 0 ? (
                    <div className="p-16 text-center">
                        <p className="text-5xl mb-4">📭</p>
                        <p className="text-gray-500 font-medium text-lg">Tidak ada pemasukan</p>
                        <p className="text-gray-400 text-sm mt-1 mb-6">
                            {Object.values(filters).some(Boolean)
                                ? 'Coba ubah filter pencarian'
                                : 'Mulai catat pemasukan pertamamu!'}
                        </p>
                        {!Object.values(filters).some(Boolean) && (
                            <Link
                                href="/incomes/create"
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
                                <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Sumber</th>
                                <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Keterangan</th>
                                <th className="text-right px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Nominal</th>
                                <th className="text-center px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Aksi</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-50">
                            {incomes.map((inc) => (
                                <tr key={inc.id} className="hover:bg-gray-50 transition-colors">
                                    <td className="px-6 py-4 text-sm text-gray-500 whitespace-nowrap">
                                        {formatDate(inc.date)}
                                    </td>
                                    <td className="px-6 py-4 text-sm font-medium text-gray-900">
                                        {inc.source}
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-600">
                                        {inc.description || '-'}
                                    </td>
                                    <td className="px-6 py-4 text-sm font-bold text-green-500 text-right whitespace-nowrap">
                                        +{formatRupiah(inc.amount)}
                                    </td>
                                    <td className="px-6 py-4">
                                        <div className="flex items-center justify-center gap-2">
                                            <Link
                                                href={`/incomes/${inc.id}/edit`}
                                                className="px-3 py-1.5 text-xs font-semibold text-indigo-600 bg-indigo-50 rounded-lg hover:bg-indigo-100 transition-colors"
                                            >
                                                ✏️ Edit
                                            </Link>
                                            <button
                                                onClick={() => handleDelete(inc.id)}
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
                                    Total ({incomes.length} transaksi)
                                </td>
                                <td className="px-6 py-4 text-sm font-bold text-green-500 text-right">
                                    +{formatRupiah(total)}
                                </td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                )}
            </div>
        </AuthenticatedLayout>
    );
}
