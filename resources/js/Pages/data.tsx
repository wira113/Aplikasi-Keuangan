export const categories_data = [
    { id: 1, name: "Makan & Minum", icon: "🍜", color: "#f97316" },
    { id: 2, name: "Transport", icon: "🚗", color: "#3b82f6" },
    { id: 3, name: "Belanja", icon: "🛒", color: "#8b5cf6" },
    { id: 4, name: "Hiburan", icon: "🎮", color: "#ec4899" },
    { id: 5, name: "Kesehatan", icon: "💊", color: "#22c55e" },
]


export const expense_data = [
    { id: 1, category_id: 1, title: "Makan siang nasi padang", amount: 35000, expense_date: "2025-03-12", payment_method: "cash" },
    { id: 2, category_id: 2, title: "Grab ke kantor", amount: 22000, expense_date: "2025-03-12", payment_method: "transfer" },
    { id: 3, category_id: 3, title: "Belanja mingguan", amount: 280000, expense_date: "2025-03-11", payment_method: "kartu_debit" },
    { id: 4, category_id: 4, title: "Netflix bulan ini", amount: 65000, expense_date: "2025-03-10", payment_method: "kartu_kredit" },
    { id: 5, category_id: 5, title: "Beli obat flu", amount: 45000, expense_date: "2025-03-09", payment_method: "cash" },
    { id: 6, category_id: 1, title: "Kopi & snack", amount: 28000, expense_date: "2025-03-08", payment_method: "cash" },
    { id: 7, category_id: 2, title: "Bensin motor", amount: 60000, expense_date: "2025-03-07", payment_method: "cash" },
    { id: 8, category_id: 3, title: "Beli baju", amount: 150000, expense_date: "2025-03-05", payment_method: "kartu_debit" },
];



export const payment_labels = {
    cash: "Tunai",
    bank: "Bank",
    ovo: "Ovo",
    gopay: "Gopay",
    debit_card: "Kartu Debit",
}
export const ICON_OPTIONS = ["🍜", "🚗", "🛒", "🎮", "💊", "📚", "✈️", "🏠", "👗", "⚡", "💻", "🎵"];
export const fmt = (n: number) => new Intl.NumberFormat("id-ID", { style: "currency", currency: "IDR", maximumFractionDigits: 0 }).format(n);
export const fmtDate = (d: string | number | Date) => new Date(d).toLocaleDateString("id-ID", { day: "numeric", month: "short", year: "numeric" });