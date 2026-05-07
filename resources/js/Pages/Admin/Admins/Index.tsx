import { Head } from '@inertiajs/react';
import AdminLayout from '@/Layouts/AdminLayouts';

interface AdminUser {
    id: number;
    name: string;
    email: string;
    joined: string;
}

interface Props {
    admins: AdminUser[];
}

export default function AdminAdmins({ admins }: Props) {
    return (
        <AdminLayout header="Kelola Admin">
            <Head title="Kelola Admin" />

            {/* Info */}
            <div className="mb-6">
                <p className="text-sm text-gray-500">
                    Total{' '}
                    <span className="font-bold text-gray-900">
                        {admins.length}
                    </span>{' '}
                    administrator
                </p>
            </div>

            {/* Tabel */}
            <div className="overflow-hidden rounded-2xl border border-gray-100 bg-white shadow-sm">
                {admins.length === 0 ? (
                    <div className="p-16 text-center">
                        <p className="mb-4 text-5xl">👑</p>
                        <p className="font-medium text-gray-500">
                            Belum ada admin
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
                                <th className="px-6 py-4 text-center text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Role
                                </th>
                                <th className="px-6 py-4 text-left text-xs font-semibold tracking-wider text-gray-500 uppercase">
                                    Bergabung
                                </th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-50">
                            {admins.map((admin, index) => (
                                <tr
                                    key={admin.id}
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
                                                    backgroundColor: '#10b981', // green for admin
                                                }}
                                            >
                                                {admin.name.charAt(0).toUpperCase()}
                                            </div>
                                            <span className="text-sm font-medium text-gray-900">
                                                {admin.name}
                                            </span>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-500">
                                        {admin.email}
                                    </td>
                                    <td className="px-6 py-4 text-center">
                                        <span
                                            className="inline-flex items-center rounded-full px-2.5 py-1 text-xs font-semibold"
                                            style={{
                                                backgroundColor: '#d1fae5',
                                                color: '#059669',
                                            }}
                                        >
                                            Administrator
                                        </span>
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-400">
                                        {admin.joined}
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
