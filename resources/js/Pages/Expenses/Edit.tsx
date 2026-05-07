// resources/js/Pages/Expenses/Edit.tsx

import { Head, useForm } from '@inertiajs/react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';

interface Category {
    id: number;
    name: string;
    icon: string;
    color: string;
}

interface Expense {
    id: number;
    category_id: number;
    amount: number;
    description: string;
    date: string;
}

interface Props {
    expense: Expense;
    categories: Category[];
}

export default function Edit({ expense, categories }: Props) {
    const { data, setData, put, processing, errors } = useForm({
        category_id: String(expense.category_id),
        amount: String(expense.amount),
        description: expense.description,
        date: expense.date,
    });

    const handleSubmit = (e: React.FormEvent) => {
        e.preventDefault();
        put(`/expenses/${expense.id}`);
    };

    return (
        <AuthenticatedLayout header="Edit Pengeluaran">
            <Head title="Edit Pengeluaran" />

            <div className="mx-auto max-w-xl">
                <div className="overflow-hidden rounded-2xl border border-gray-100 bg-white shadow-sm">
                    <div className="border-b border-gray-100 px-6 py-5">
                        <h3 className="font-semibold text-gray-800">Edit Detail Pengeluaran</h3>
                    </div>

                    <form onSubmit={handleSubmit} className="space-y-5 p-6">
                        {/* Kategori */}
                        <div>
                            <label className="mb-1.5 block text-sm font-medium text-gray-700">
                                Kategori
                            </label>
                            <select
                                value={data.category_id}
                                onChange={(e) => setData('category_id', e.target.value)}
                                className="w-full rounded-xl border border-gray-200 px-4 py-2.5 text-sm focus:border-indigo-400 focus:outline-none"
                            >
                                <option value="">-- Pilih Kategori --</option>
                                {categories.map((c) => (
                                    <option key={c.id} value={String(c.id)}>
                                        {c.icon} {c.name}
                                    </option>
                                ))}
                            </select>
                            {errors.category_id && (
                                <p className="mt-1 text-xs text-red-500">{errors.category_id}</p>
                            )}
                        </div>

                        {/* Nominal */}
                        <div>
                            <label className="mb-1.5 block text-sm font-medium text-gray-700">
                                Nominal (Rp)
                            </label>
                            <input
                                type="number"
                                min="1"
                                value={data.amount}
                                onChange={(e) => setData('amount', e.target.value)}
                                className="w-full rounded-xl border border-gray-200 px-4 py-2.5 text-sm focus:border-indigo-400 focus:outline-none"
                            />
                            {errors.amount && (
                                <p className="mt-1 text-xs text-red-500">{errors.amount}</p>
                            )}
                        </div>

                        {/* Keterangan */}
                        <div>
                            <label className="mb-1.5 block text-sm font-medium text-gray-700">
                                Keterangan
                            </label>
                            <input
                                type="text"
                                value={data.description}
                                onChange={(e) => setData('description', e.target.value)}
                                className="w-full rounded-xl border border-gray-200 px-4 py-2.5 text-sm focus:border-indigo-400 focus:outline-none"
                            />
                            {errors.description && (
                                <p className="mt-1 text-xs text-red-500">{errors.description}</p>
                            )}
                        </div>

                        {/* Tanggal */}
                        <div>
                            <label className="mb-1.5 block text-sm font-medium text-gray-700">
                                Tanggal
                            </label>
                            <input
                                type="date"
                                value={data.date}
                                onChange={(e) => setData('date', e.target.value)}
                                className="w-full rounded-xl border border-gray-200 px-4 py-2.5 text-sm focus:border-indigo-400 focus:outline-none"
                            />
                            {errors.date && (
                                <p className="mt-1 text-xs text-red-500">{errors.date}</p>
                            )}
                        </div>

                        {/* Actions */}
                        <div className="flex items-center justify-end gap-3 pt-2">
                            <a
                                href="/expenses"
                                className="rounded-xl border border-gray-200 px-5 py-2 text-sm font-medium text-gray-600 hover:bg-gray-50"
                            >
                                Batal
                            </a>
                            <button
                                type="submit"
                                disabled={processing}
                                className="rounded-xl bg-indigo-600 px-5 py-2 text-sm font-medium text-white hover:bg-indigo-700 disabled:opacity-60"
                            >
                                {processing ? 'Menyimpan...' : 'Simpan Perubahan'}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </AuthenticatedLayout>
    );
}
