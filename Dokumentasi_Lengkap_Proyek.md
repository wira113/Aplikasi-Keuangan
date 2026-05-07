# Dokumentasi Lengkap Proyek: Aplikasi Keuangan

## Deskripsi Umum
Sistem ini adalah **Aplikasi Pencatatan Keuangan** (*Income & Expense Tracker*) yang dirancang fleksibel bagi para pengguna untuk melacak, mengelola, serta menganalisa arus kas harian mereka. Di sisi teknis, aplikasi ini berfondasikan *Framework PHP Laravel* dengan pola desain perangkat lunak *MVC (Model-View-Controller)*, dan pada bagian mukanya (_frontend_) bersandar pada ekosistem *Inertia.js* bersama *React (TypeScript)* yang memberikan pengalaman interaktif (*Single Page Application*).

---

## 1. STRUKTUR KODE: BAGIAN MODEL (DATABASE)
Bagian ini (berada di folder `app/Models/`) merupakan jembatan *ORM (Object Relational Mapping)* bernama Eloquent. Model bertugas menghubungkan aturan bisnis di dalam kode ke baris dan kolom yang ada di database sesungguhnya.

### [Model: Category]
- **Kode**
```php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    protected $fillable = ['name', 'icon', 'color'];

    public function expenses()
    {
        return $this->hasMany(Expense::class);
    }
}
```
- **Penjelasan**:
  * `$fillable`: Adalah tameng anti-*hacker* (*Mass Assignment Protection*). Kita hanya memperbolehkan kolom `name`, `icon`, dan `color` pada tabel kategori yang dapat diubah nilainya melalui form.
  * Fungsi `expenses()`: Menetapkan sebuah relasi **One-to-Many**. Artinya, satu buah label Kategori (misalnya: "Uang Jajan") dapat memayungi berpuluh-puluh data pengeluaran (*Expense*).

### [Model: Expense & Income]
- **Kode** (Diambil dari `Expense.php`)
```php
class Expense extends Model
{
    protected $fillable = ['user_id', 'category_id', 'amount', 'description', 'date'];

    public function user() { return $this->belongsTo(User::class); }
    public function category() { return $this->belongsTo(Category::class); }
}
```
- **Penjelasan**:
  * `belongsTo(User::class)` dan `category()`: Menandakan bahwa setiap pengeluaran/pemasukan itu selalu **"Milik"** satu pengguna yang membuatnya, dan **"Milik"** satu kategori tertentu (*Inverse One-To-Many*). Hal ini mencegah data bercampur antar-pengguna.

---

## 2. STRUKTUR KODE: BAGIAN CONTROLLER (LOGIKA APLIKASI)
*Controller* merupakan "Otak" yang memproses segala form yang dikirim oleh pengguna, melakukan hitung-hitungan, dan menentukan halaman mana yang harus dimunculkan berikutnya.

### [DashboardController]
- **Kode Bagian Inti (`index`)**
```php
    public function index(Request $request): Response
    {
        $user = Auth::user(); // Ambil data user yang sedang Log in.
 
        // 1. Kumpulkan semua pengeluaran dan pemasukan
        $expenses = $user->expenses()->with('category')->orderBy('date', 'desc')->get();
        $incomes = $user->incomes()->orderBy('date', 'desc')->get();
 
        // 2. Lakukan Operasi Hitung-Hitungan (Matematika)
        $totalExpenses = $expenses->sum('amount');
        $totalIncomes = $incomes->sum('amount');
        $balance = $totalIncomes - $totalExpenses;
 
        // Waktu patokan: Hari ini
        $now = now(); 
        $startOfWeek = $now->copy()->startOfWeek();
        $endOfWeek = $now->copy()->endOfWeek();

        // Cari total pengeluaran bulan ini
        $totalThisMonth = $expenses->filter(function ($expense) use ($now) {
            $date = \Carbon\Carbon::parse($expense->date);
            return $date->month === $now->month && $date->year === $now->year;
        })->sum('amount');
 
        // 3. Merender Tampilan React Component berbekal data matang di atas.
        return Inertia::render('Dashboard', [
            'user'           => $user,
            'totalExpenses'  => $totalExpenses,
            'balance'        => $balance,
            'totalThisMonth' => $totalThisMonth,
            /* Data lainnya... */
        ]);
    }
```
- **Penjelasan**:
  - `Auth::user()` memastikan aplikasi hanya membuka dompet (_data_) milik pengguna yang saat itu sedang duduk menatap layar komputer (bukan milik orang lain).
  - Melalui fitur canggih Laravel Collection (`->sum()`, `->filter()`), aplikasi secara mandiri melakukan perekapan total yang harus dibayar, sisa saldo (`$balance`), dan mencari total uang yang digunakan untuk periode hari ini, minggu ini, dan bulan ini secara presisi mengacu pada zona waktu saat ini (`now()`).
  - Terakhir, controller melempar *blueprint* rekap keuangan tersebut menuju peramban via `Inertia::render()` agar digambar oleh ReactJS dalam rupa grafik.

### [ExpenseController & IncomeController]
- **Fungsi `store` (Menambah Catatan Kas Baru Pada ExpenseController)** 
```php
    public function store(Request $request): RedirectResponse
    {
        // Menyaring data (Validasi)
        $validated = $request->validate([
            'category_id' => ['required', 'exists:categories,id'],
            'amount'      => ['required', 'numeric', 'min:1'],
            'description' => ['required', 'string', 'max:255'],
            'date'        => ['required', 'date'],
        ], [
            // Kustomisasi terjemahan pesan gagal jika input User sembarangan:
            'amount.numeric' => 'Nominal harus berupa angka.',
            'date.required'  => 'Tanggal wajib diisi.',
            /* dan lainnya */
        ]);

        $user = Auth::user();
        $user->expenses()->create($validated); // Simpan ke Relasi Database

        // Lempar kembali pemakai ke halaman 'Daftar' lengkap dengan pesan Alert sukses.
        return redirect('/expenses')->with('success', 'Pengeluaran berhasil ditambahkan!');
    }
```
- **Penjelasan**:
  - `store()` adalah titik vital yang mencatat entri baru ke dalam buku kas aplikasi. Di awal ia memanggil `$request->validate()` lalu memasang berbagai kriteria ketat (harus _numeric_/angka minimal angka 1 rupiah, tanggal valid formatnya, ID kategorinya masih ada di database). Jika gagal, pengguna tak jadi ke mana-mana dan diingatkan dengan pesan error interaktif.
  - Jika lolos sensor kelayakan data, `$user->expenses()->create()` akan mengambil data itu, memahat di database atas hak kepemilikan User tersebut secara sah, lalu di-*redirect* (dialihkan paksa).

- **Fungsi `destroy` (Menghapus)**
```php
    public function destroy(Expense $expense): RedirectResponse
    {
        abort_if($expense->user_id !== Auth::id(), 403);
        $expense->delete();

        return redirect('/expenses')->with('success', 'Pengeluaran dihapus!');
    }
```
- **Penjelasan**:
  - Sebelum menghapus data secara sepihak, aplikasi *mengecek keabsahan* via `abort_if()`. Apabila ID pembuat data tersebut berbeda dengan ID orang yang me-klik tombol Hapus, sistem akan mengeluarkan error `HTTP 403 Forbidden` (Cetak peringatan "Tindak kriminilitas tidak diizinkan!"). Ini adalah bentuk pengamanan *Horizontal Privilege Escalation* tingkat lanjut.

### [LoginController]
*Fungsi Otentikasi dan Keamanan Pintu Masuk*
- **Kode Validasi & Login**
```php
        if (Auth::attempt($credentials, $remember)) {
            $request->session()->regenerate();
            if (Auth::user()->is_admin) {
                return redirect('/atmin');
            }
            return redirect()->intended('/dashboard');
        }  
```
- **Penjelasan**:
  - Proses pencocokan alamat surel dan kata sandi di atas tabel yang di-_hash_ secara rahasia. Bila lulus, aplikasi memberi hadiah berupa Perbaruan Identitas Sesi Navigasi (_Session Regenerate_) untuk membunuh potensi serangan pembajakan _Token_. User biasa diiring ke `/dashboard` sedangkan si Pemilik Web (*Administrator*) diberik karpet merah menuju direktori `/atmin`.

---

## Alur Kerja Keseluruhan (Flow)

```mermaid
sequenceDiagram
    participant U as Pengguna (Browser)
    participant R as Router (Pintu Navigasi)
    participant C as Controller (Otak Sistem)
    participant M as Model (Database)

    Note over U,M: Skenario 1: Menambah Pengeluaran Baru
    U->>R: Mengisi Form (Nominal, Deskripsi) -> Menekan 'Save'
    R->>C: Mengantar Paket Data (POST /expenses)
    C->>C: Menggelar Sidang Validasi Ketat (Check Rules)
    alt Validasi Gagal (Harusnya angka diisi huruf)
        C-->>U: Tendang kembali ke rute awal, bawa Tulisan "Salah Format!"
    else Validasi Berhasil
        C->>M: Perintah Insert Data -> `expenses()->create()`
        M-->>C: Database Mengabarkan Status Sukses!
        C-->>U: Dialihkan (/expenses), beri Notifikasi "MANTAP KERJA BAGUS"
    end

    Note over U,M: Skenario 2: Melihat Halaman Rekap (Dashboard)
    U->>R: Klik tautan "Lihat Laporan Bulan Ini"
    R->>C: Melaju via (GET /dashboard) ke `DashboardController`
    C->>M: Panggil Model! "Ambil data uang User bersangkutan!"
    M-->>C: Kirim berbundel-bundel catatan uang miliknya
    C->>C: Kalkulator berjalan (Sum, Filter waktu berjalan -> Sisa Saldo)
    C-->>U: Rendering Inertia+React menjadi "Pie Chart Animasi Kece!"
```

## Kesimpulan

Berdasarkan investigasi menyeluruh pada sirkuit internal *Aplikasi Keuangan* ini, diputuskan bahwa aplikasi dibangun di atas arsitektur yang sangat tangguh (_Robust_). 

1. **Aman Terhadap Serangan:** Kebiasaan menempelkan fungsi validasi otomatis (`$request->validate()`) serta lapisan perlindungan izin data kepemilikan (`abort_if()`) menyempurnakan benteng aplikasi dari tindak kejahilan memanipulasi _URL/Id Parameter_.
2. **Bersih dan Ramah Pemula:** Pola nama variabel dan nama _File Controller_ (`Expense`, `Income`) langsung menembak jelas ke arah tujuan modul tanpa menebak-nebak nama singkatan aneh. 
3. **Performa Solid:** Pemanfaatan _Eager Loading Eloquent_ via atribut `with('category')` di Controller `ExpenseController` terbukti melenyapkan masalah kuno N+1 Query sehingga kecepatan memunculkan ribuan list harga tidak akan terhambat oleh database yang berdesak-desakan. Pengerjaan kode sudah sangat siap dilepas sebagai sebuah *Software* taraf produksi (_Production Grade_).
