import { Head, Link, useForm } from '@inertiajs/react';
import { FormEventHandler } from 'react';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { Wallet, Briefcase, AlignLeft, Calendar } from 'lucide-react';

export default function Create() {
    const { data, setData, post, processing, errors } = useForm({
        source: '',
        amount: '',
        description: '',
        date: new Date().toISOString().split('T')[0],
    });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post('/incomes');
    };

    return (
        <AuthenticatedLayout header="Tambah Pemasukan">
            <Head title="Tambah Pemasukan" />

            <div className="max-w-2xl mx-auto">
                <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-8 pt-8">
                    <form onSubmit={submit} className="space-y-6">

                        {/* Sumber Pemasukan */}
                        <div>
                            <label className="block text-sm font-semibold text-gray-700 mb-2">
                                Sumber Pemasukan
                            </label>
                            <div className="relative">
                                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                                    <Briefcase className={`w-5 h-5 ${errors.source ? 'text-red-400' : 'text-gray-400'}`} />
                                </div>
                                <input
                                    type="text"
                                    value={data.source}
                                    onChange={(e) => setData('source', e.target.value)}
                                    placeholder="Contoh: Gaji, Bonus, Usaha"
                                    className={`w-full pl-12 pr-4 py-3 rounded-xl border text-gray-900 text-sm
                                        focus:outline-none focus:ring-2 focus:ring-indigo-500 transition-shadow
                                        ${errors.source ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-white shadow-sm'}`}
                                />
                            </div>
                            {errors.source && (
                                <p className="mt-2 text-sm text-red-500 font-medium flex items-center gap-1">⚠️ {errors.source}</p>
                            )}
                        </div>

                        {/* Nominal */}
                        <div>
                            <label className="block text-sm font-semibold text-gray-700 mb-2">
                                Nominal Pemasukan
                            </label>
                            <div className="relative">
                                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                                    <span className="text-gray-500 font-semibold text-lg">Rp</span>
                                </div>
                                <input
                                    type="number"
                                    value={data.amount}
                                    onChange={(e) => setData('amount', e.target.value)}
                                    placeholder="0"
                                    min="1"
                                    className={`w-full pl-14 pr-12 py-3.5 rounded-xl border text-gray-900 font-medium text-lg
                                        focus:outline-none focus:ring-2 focus:ring-green-500 transition-shadow
                                        ${errors.amount ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-white shadow-sm'}`}
                                />
                                <div className="absolute inset-y-0 right-0 pr-4 flex items-center pointer-events-none">
                                    <Wallet className={`w-6 h-6 ${errors.amount ? 'text-red-400' : 'text-gray-400'}`} />
                                </div>
                            </div>
                            {errors.amount && (
                                <p className="mt-2 text-sm text-red-500 font-medium">⚠️ {errors.amount}</p>
                            )}
                        </div>

                        {/* Keterangan */}
                        <div>
                            <label className="block text-sm font-semibold text-gray-700 mb-2">
                                Keterangan (Opsional)
                            </label>
                            <div className="relative">
                                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                                    <AlignLeft className={`w-5 h-5 ${errors.description ? 'text-red-400' : 'text-gray-400'}`} />
                                </div>
                                <input
                                    type="text"
                                    value={data.description}
                                    onChange={(e) => setData('description', e.target.value)}
                                    placeholder="Contoh: Bonus Q1 2026"
                                    className={`w-full pl-12 pr-4 py-3 rounded-xl border text-gray-900 text-sm
                                        focus:outline-none focus:ring-2 focus:ring-indigo-500 transition-shadow
                                        ${errors.description ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-white shadow-sm'}`}
                                />
                            </div>
                            {errors.description && (
                                <p className="mt-2 text-sm text-red-500 font-medium">⚠️ {errors.description}</p>
                            )}
                        </div>

                        {/* Tanggal */}
                        <div>
                            <label className="block text-sm font-semibold text-gray-700 mb-2">
                                Tanggal
                            </label>
                            <div className="relative">
                                <input
                                    type="date"
                                    value={data.date}
                                    onChange={(e) => setData('date', e.target.value)}
                                    className={`w-full px-4 py-3 rounded-xl border text-gray-900 text-sm
                                        focus:outline-none focus:ring-2 focus:ring-indigo-500 transition-shadow
                                        ${errors.date ? 'border-red-400 bg-red-50' : 'border-gray-200 bg-white shadow-sm'}`}
                                />
                            </div>
                            {errors.date && (
                                <p className="mt-2 text-sm text-red-500 font-medium">⚠️ {errors.date}</p>
                            )}
                        </div>

                        {/* Tombol */}
                        <div className="flex gap-4 pt-6 mt-6 border-t border-gray-100">
                            <Link
                                href="/incomes"
                                className="px-6 py-3.5 bg-gray-50 text-gray-700 font-semibold rounded-xl hover:bg-gray-100 transition-colors text-center border border-gray-200"
                            >
                                Batal
                            </Link>
                            <button
                                type="submit"
                                disabled={processing}
                                className="flex-1 py-3.5 px-4 bg-green-600 text-white font-semibold rounded-xl hover:bg-green-700 transition-all shadow-sm active:scale-[0.98] disabled:opacity-50 disabled:active:scale-100 flex justify-center items-center gap-2"
                            >
                                {processing ? (
                                    <>
                                        <svg className="animate-spin -ml-1 mr-2 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                                            <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                                            <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                        </svg>
                                        Menyimpan...
                                    </>
                                ) : (
                                    <>Simpan Pemasukan</>
                                )}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </AuthenticatedLayout>
    );
}
