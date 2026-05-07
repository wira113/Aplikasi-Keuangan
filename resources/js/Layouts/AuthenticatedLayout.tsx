// resources/js/Layouts/AuthenticatedLayout.tsx

import { ReactNode } from 'react';
import Sidebar from '@/components/Sidebar';

interface Props {
    children: ReactNode;
    header?: string;
}

export default function AuthenticatedLayout({ children, header }: Props) {
    return (
        <div className="flex min-h-screen bg-gray-50">
            {/* Sidebar */}
            <Sidebar />

            {/* Main Content */}
            <div className="flex flex-1 flex-col">
                {/* Top Header */}
                {header && (
                    <header className="border-b border-gray-100 bg-white px-8 py-5">
                        <h2 className="text-xl font-bold text-gray-900">
                            {header}
                        </h2>
                    </header>
                )}

                {/* Page Content */}
                <main className="flex-1 p-8">{children}</main>
            </div>
        </div>
    );
}
