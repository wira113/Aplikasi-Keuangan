import { Head, Link, router } from '@inertiajs/react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { useState } from 'react';
import { PieChart, Pie, Cell, ResponsiveContainer, Tooltip, Legend } from 'recharts';

interface Transaction {
    id: number;
    type: 'income' | 'expense';
    source?: string;
    description?: string;
    amount: number;
    date: string;
    category?: {
        name: string;
        icon: string;
    };
}

interface Props {
    transactions: Transaction[];
    totalIncomes: number;
    totalExpenses: number;
    filters: {
        month?: string;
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

export default function Index({ transactions, totalIncomes, totalExpenses, filters }: Props) {
    const [month, setMonth] = useState(filters.month ?? '');

    const handleFilter = () => {
        router.get('/charts', { month }, { preserveState: true });
    };

    const handleReset = () => {
        setMonth('');
        router.get('/charts');
    };

    const balance = totalIncomes - totalExpenses;

    return (
        <AuthenticatedLayout header="Ringkasan Chart">
            <Head title="Chart Ringkasan" />

            <div className="flex items-center justify-between mb-6">
                <div>
                    <p className="text-gray-500 text-sm">
                        Total {transactions.length} transaksi
                    </p>
                </div>
                <div className="flex gap-2 items-center">
                    <input
                        type="month"
                        value={month}
                        onChange={(e) => setMonth(e.target.value)}
                        className="px-4 py-2 border border-gray-200 rounded-xl text-sm outline-none focus:ring-2 focus:ring-indigo-500"
                    />
                    <button onClick={handleFilter} className="px-4 py-2 bg-indigo-600 text-white rounded-xl text-sm font-semibold hover:bg-indigo-700">Filter</button>
                    {month && <button onClick={handleReset} className="px-4 py-2 bg-gray-100 rounded-xl text-sm font-semibold hover:bg-gray-200 text-gray-700">Reset</button>}
                </div>
            </div>

            {/* Donut Chart Pemasukan vs Pengeluaran */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-6 mb-6">
                <h3 className="font-bold text-gray-900 border-b border-gray-100 pb-4 mb-4">
                    Ringkasan Pemasukan vs Pengeluaran
                </h3>
                {totalIncomes === 0 && totalExpenses === 0 ? (
                    <div className="p-8 text-center flex-1 flex flex-col justify-center">
                        <p className="text-sm text-gray-400">Belum ada data transaksi</p>
                    </div>
                ) : (
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-8 items-center">
                        <div className="h-[250px]">
                            <ResponsiveContainer width="100%" height="100%">
                                <PieChart>
                                    <Pie
                                        data={[
                                            { name: 'Pemasukan', value: totalIncomes },
                                            { name: 'Pengeluaran', value: totalExpenses }
                                        ].filter(item => item.value > 0)}
                                        cx="50%"
                                        cy="50%"
                                        innerRadius={65}
                                        outerRadius={85}
                                        paddingAngle={5}
                                        dataKey="value"
                                    >
                                        {[
                                            { name: 'Pemasukan', value: totalIncomes, color: '#22c55e' },
                                            { name: 'Pengeluaran', value: totalExpenses, color: '#ef4444' }
                                        ].filter(item => item.value > 0).map((entry, index) => (
                                            <Cell key={`cell-${index}`} fill={entry.color} />
                                        ))}
                                    </Pie>
                                    <Tooltip
                                        formatter={(value: any) => formatRupiah(Number(value))}
                                        contentStyle={{ borderRadius: '12px', border: 'none', boxShadow: '0 4px 6px -1px rgb(0 0 0 / 0.1)' }}
                                    />
                                </PieChart>
                            </ResponsiveContainer>
                        </div>
                        <div className="flex flex-col gap-4 bg-gray-50 p-6 rounded-xl border border-gray-100">
                            <h4 className="font-semibold text-gray-700 mb-2">Detail Balance</h4>
                            <div className="flex justify-between items-center border-b border-gray-200 pb-2">
                                <span className="text-gray-600 flex items-center gap-2">
                                    <span className="w-3 h-3 rounded-full bg-green-500"></span> Total Pemasukan
                                </span>
                                <span className="font-bold text-green-600">+{formatRupiah(totalIncomes)}</span>
                            </div>
                            <div className="flex justify-between items-center border-b border-gray-200 pb-2">
                                <span className="text-gray-600 flex items-center gap-2">
                                    <span className="w-3 h-3 rounded-full bg-red-500"></span> Total Pengeluaran
                                </span>
                                <span className="font-bold text-red-600">-{formatRupiah(totalExpenses)}</span>
                            </div>
                            <div className="flex justify-between items-center pt-2">
                                <span className="text-gray-800 font-bold">Saldo Bersih</span>
                                <span className={`font-bold ${balance >= 0 ? 'text-indigo-600' : 'text-red-500'}`}>
                                    {formatRupiah(balance)}
                                </span>
                            </div>
                        </div>
                    </div>
                )}
            </div>

            {/* Tabel Detail Transaksi Gabungan */}
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden mb-6">
                 <div className="border-b border-gray-100 p-6">
                     <h3 className="font-bold text-gray-900">
                         Semua Transaksi
                     </h3>
                 </div>
                 {transactions.length === 0 ? (
                     <div className="p-12 text-center">
                         <p className="text-gray-500">Tidak ada riwayat transaksi.</p>
                     </div>
                 ) : (
                     <table className="w-full">
                         <thead>
                             <tr className="bg-gray-50 border-b border-gray-100">
                                 <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Tanggal</th>
                                 <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Tipe</th>
                                 <th className="text-left px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Keterangan</th>
                                 <th className="text-right px-6 py-4 text-xs font-semibold text-gray-500 uppercase tracking-wider">Nominal</th>
                             </tr>
                         </thead>
                         <tbody className="divide-y divide-gray-50">
                             {transactions.map((trx) => (
                                 <tr key={`${trx.type}-${trx.id}`} className="hover:bg-gray-50 transition-colors">
                                     <td className="px-6 py-4 text-sm text-gray-500 whitespace-nowrap">
                                         {formatDate(trx.date)}
                                     </td>
                                     <td className="px-6 py-4">
                                        <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                                            trx.type === 'income' 
                                                ? 'bg-green-100 text-green-800' 
                                                : 'bg-red-100 text-red-800'
                                        }`}>
                                            {trx.type === 'income' ? 'Pemasukan' : 'Pengeluaran'}
                                        </span>
                                     </td>
                                     <td className="px-6 py-4 text-sm font-medium text-gray-900">
                                        {trx.type === 'income' ? (trx.source || trx.description) : trx.description}
                                        {trx.type === 'expense' && trx.category && (
                                            <span className="block mt-0.5 text-xs text-gray-400 font-normal flex items-center gap-1">
                                                {trx.category.icon} {trx.category.name}
                                            </span>
                                        )}
                                     </td>
                                     <td className={`px-6 py-4 text-sm font-bold text-right whitespace-nowrap ${
                                         trx.type === 'income' ? 'text-green-500' : 'text-red-500'
                                     }`}>
                                         {trx.type === 'income' ? '+' : '-'}{formatRupiah(trx.amount)}
                                     </td>
                                 </tr>
                             ))}
                         </tbody>
                     </table>
                 )}
            </div>

        </AuthenticatedLayout>
    );
}
