// resources/js/Components/StatCard.tsx
 
interface StatCardProps {
    title: string;
    amount: number;
    icon: string;
    color: string;
    subtitle?: string;
}
 
export default function StatCard({ title, amount, icon, color, subtitle }: StatCardProps) {
    const formatRupiah = (amount: number) => {
        return new Intl.NumberFormat('id-ID', {
            style: 'currency',
            currency: 'IDR',
            minimumFractionDigits: 0,
        }).format(amount);
    };
 
    return (
        <div className="bg-white rounded-2xl p-6 border border-gray-100 shadow-sm hover:shadow-md transition-shadow duration-200">
            <div className="flex items-center justify-between mb-4">
                <span className="text-sm font-medium text-gray-500">{title}</span>
                <div className={`w-10 h-10 rounded-xl flex items-center justify-center text-xl ${color}`}>
                    {icon}
                </div>
            </div>
            <p className="text-2xl font-bold text-gray-900">
                {formatRupiah(amount)}
            </p>
            {subtitle && (
                <p className="text-xs text-gray-400 mt-1">{subtitle}</p>
            )}
        </div>
    );
}