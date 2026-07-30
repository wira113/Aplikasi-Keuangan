import { Head, router } from '@inertiajs/react';
import AdminLayout from '@/Layouts/AdminLayouts';

interface User {
    id: number;
    name: string;
    email: string;
    joined: string;
}

interface Props {
    users: User[];
}

export default function AdminUsers({ users }: Props) {
    const handleDelete = (id: number, name: string) => {
        if (
            confirm(
                `Yakin ingin menghapus user "${name}"? Semua data pengeluarannya juga akan terhapus!`,
            )
        ) {
            router.delete(`/atmin/users/${id}`);
        }
    };

    const handleResetLimit = (userId: number, userName: string) => {
        if (confirm(`Apakah Anda yakin ingin me-reset batas kuota AI untuk pengguna ${userName}?`)) {
            router.post(`/users/${userId}/reset-limit`, {}, {
                onSuccess: () => {
                    // Halaman akan otomatis diperbarui oleh Inertia
                },
                onError: () => {
                    alert('Gagal mereset batas kuota pengguna.');
                }
            });
        }
    };

    return (
        <AdminLayout header="Kelola User">
            <Head title="Kelola User" />

            {/* Info */}
            <div className="mb-6">
                <p className="text-sm text-gray-500">
                    Total{' '}
                    <span className="font-bold text-gray-900">
                        {users.length}
                    </span>{' '}
                    pengguna terdaftar
                </p>
            </div>

            {/* Tabel */}
            <div className="overflow-hidden rounded-2xl border border-gray-100 bg-white shadow-sm">
                {users.length === 0 ? (
                    <div className="p-16 text-center">
                        <p className="mb-4 text-5xl">👥</p>
                        <p className="font-medium text-gray-500">
                            Belum ada pengguna
                        </p>
                    </div>
                ) : (
                    <table className="w-full">
                        <thead>
                            <tr
                                className="border-b border-gray-100"
                                style={{ backgroundColor: '#fef3e2' }}
                            >
                                <th className="px-6 py-4 text-left text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    #
                                </th>
                                <th className="px-6 py-4 text-left text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Nama
                                </th>
                                <th className="px-6 py-4 text-left text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Email
                                </th>
                                <th className="px-6 py-4 text-left text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Bergabung
                                </th>
                                <th className="px-6 py-4 text-center text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Aksi
                                </th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-50">
                            {users.map((user, index) => (
                                <tr
                                    key={user.id}
                                    className="transition-colors hover:bg-gray-50"
                                >
                                    <td className="px-6 py-4 text-sm text-gray-400">
                                        {index + 1}
                                    </td>
                                    <td className="px-6 py-4">
                                        <div className="flex items-center gap-3">
                                            <div
                                                className="flex h-9 w-9 flex-shrink-0 items-center justify-center rounded-xl text-sm font-bold text-white"
                                                style={{
                                                    backgroundColor: '#e85d04',
                                                }}
                                            >
                                                {user.name.charAt(0).toUpperCase()}
                                            </div>
                                            <span className="text-sm font-medium text-gray-900">
                                                {user.name}
                                            </span>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-500">
                                        {user.email}
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-400">
                                        {user.joined}
                                    </td>
                                    <td className="px-6 py-4 text-center">
                                        <div className="flex items-center justify-center gap-2">
                                            <button
                                                onClick={() => handleResetLimit(user.id, user.name)}
                                                className="rounded-lg bg-orange-50 px-3 py-1.5 text-xs font-semibold text-orange-600 transition-colors hover:bg-orange-100"
                                            >
                                                🔄 Reset Limit
                                            </button>
                                            <button
                                                onClick={() =>
                                                    handleDelete(user.id, user.name)
                                                }
                                                className="rounded-lg bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 transition-colors hover:bg-red-100"
                                            >
                                                🗑️ Hapus
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                )}
            </div>
        </AdminLayout>
    );
}
