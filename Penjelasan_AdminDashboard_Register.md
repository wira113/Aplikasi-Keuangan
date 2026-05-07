# 📖 Penjelasan Kode Dasar: Belajar React JS dan Laravel

Dokumen ini berisi penjelasan mendetail bergaya mentor mengenai dua file utama di dalam proyek Aplikasi Keuangan, mewakili sisi Backend dan Frontend.

---

## 1️⃣ Backend (Laravel): `AdminDashboardController.php`

**Lokasi File:** `app/Http/Controllers/Admin/AdminDashboardController.php`

### 1. Fungsi Utama
File ini adalah sebuah **Controller** di Laravel yang bertugas untuk menyiapkan dan mengirimkan data statistik ke halaman Dashboard Admin. Ibarat pelayan di restoran, file ini pergi ke dapur (Database), mengambil rekap pesanan (total pengguna, total pengeluaran), lalu menyajikannya ke meja tamu (halaman React).

### 2. Penjelasan Per Bagian / Baris

```php
<?php
// Baris 3-9: Mengimpor "alat-alat" yang dibutuhkan.
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use App\Models\Expense;
use App\Models\User;
use Inertia\Inertia;
use Inertia\Response;
```
- **`namespace`**: Menandakan lokasi file ini agar mudah ditemukan oleh Laravel (berada di folder `Http/Controllers/Admin`).
- **`use ...`**: Memanggil Model (seperti `User` dan `Expense`) yang berfungsi untuk membaca tabel database, serta memanggil `Inertia` untuk menghubungkan Laravel ke halaman React JS.

```php
    public function index(): Response
    {
        // Baris 16-22: Mengambil angka statistik keseluruhan
        $totalUsers      = User::where('is_admin', false)->count();
        $totalExpenses   = Expense::count();
        $totalAmount     = Expense::sum('amount');
        $newUsersThisMonth = ... // (kode menghitung user baru bulan ini)
```
- **`User::where('is_admin', false)->count()`**: Perintah untuk menghitung total jumlah pengguna biasa (bukan pelanggan admin) di dalam sistem.
- **`Expense::sum('amount')`**: Perintah untuk menjumlahkan total nominal uang dari kolom `amount` di tabel pengeluaran.

```php
        // Baris 25-36: Menyiapkan data untuk Grafik (Chart)
        $userChartData = User::where('is_admin', false)
            ->selectRaw('MONTH(created_at) as month... ')
            // ... grouping dan get ...
```
- Bagian ini digunakan untuk menghitung jumlah pendaftar baru setiap bulannya selama 5 bulan terakhir. Datanya nanti dikirim ke Frontend untuk digambar menjadi *Donut Chart* atau *Bar Chart*.

```php
        // Baris 38-44: Mengirimkan hasil hitungan ke React JS
        return Inertia::render('Admin/Dashboard', [
            'totalUsers'        => $totalUsers,
            'totalExpenses'     => $totalExpenses,
            // ... dan data lainnya
        ]);
```
- **`Inertia::render`**: Ini adalah fungsi sakti dari library Inertia.js untuk me-render/menampilkan halaman React JS bernama `Admin/Dashboard.tsx`. Ia dikirim bersama paket data (variabel) yang sudah dihitung di atas.

### 3. Konsep yang Digunakan (Laravel)
- **Controller**: Tempat menaruh logika bisnis dan menjadi jembatan lalu lintas antara Database dan Tampilan (View/React).
- **Model / Eloquent ORM** (seperti `User::count()`): Fitur andalan Laravel untuk berbicara ke database menggunakan instruksi pendek ala "bahasa manusia", sehingga kita tidak wajib menulis syntax SQL murni yang panjang.

### 4. Analogi Sederhana 💡
Bayangkan controller ini adalah seorang **Kepala Gudang**. Bos (halaman web React) meminta update laporan bulanan. Kepala gudang lalu masuk ke ruangan, menghitung total barang A (`$totalUsers`), menghitung nilai barang B (`$totalAmount`), merangkum datanya di buku catatan, lalu memberikannya kembali ke sang Bos (`Inertia::render`).

### 5. Best Practice & Potensi Error
- **N+1 Query Problem**: Di file ini sangat bagus karena hanya menggunakan instruksi agregat seperti `count()` dan `sum()`, jadi ini sangat cepat dan ringan bagi kerja databasenya.
- **Saran Mendesain**: Jika ke depannya logika perhitungannya makin panjang dan rumit (ratusan baris kode), disarankan untuk memisahkan hitung-hitungannya ke dalam sebuah file terpisah yang disebut *Service Class*, agar Controller ini tetap ramping.

---

## 2️⃣ Frontend (React JS): `Register.tsx`

**Lokasi File:** `resources/js/Pages/Auth/Register.tsx`

### 1. Fungsi Utama
File ini merupakan halaman **Pendaftaran (Register)** untuk mendata pengguna baru. Komponen ini bertugas menampilkan formulir UI di layar (Nama, Email, dan Password), menangkap setiap huruf yang diketik pengguna, dan memroses lalu mengirimkannya ke Backend Laravel untuk disimpan secara aman ke dalam database.

### 2. Penjelasan Per Bagian / Baris

```tsx
import { Head, Link, useForm } from '@inertiajs/react';

// Mendefinisikan Komponen fungsional (UI) React bernama 'Register'
export default function Register() {
```
- Di sini kita mengimpor komponen dari bawaan library Inertia.
- **`Head`**: Digunakan untuk mengubah teks judul tab (`<title>`) pada browser.
- **`Link`**: Digunakan untuk berpindah ke halaman lain secepat kilat tanpa terjadi proses *loading* berkedip dari browser (berbeda dari tag `<a>` HTML jadul).
- **`useForm`**: Alat rahasia bagi React modern untuk menangani dan merekam isian formulir.

```tsx
    // Menggunakan Hook useForm dari Inertia
    const { data, setData, post, processing, errors, reset } = useForm({
        name: '',
        email: '',
        password: '',
        password_confirmation: '',
    });
```
- **`data`**: Berfungsi sebagai penyimpanan teks yang sedang diketik user (contoh: *budi@email.com*).
- **`setData`**: Tuas kendali untuk mengubah atau memperbarui variabel *data* setiap kali user mengetik.
- **`post`**: Fungsi eksekusi utama untuk menembak/mengirim isian *data* tersebut supaya ditangkap oleh URL backend Laravel (`/register`).
- **`errors`**: Keranjang informasi berisi pesan peringatan dari Laravel jika isian user ternyata ada yang keliru (misalnya format huruf salah atau *Email sudah pernah dipakai*).
- **`processing`**: Tombol otomatis yang akan berubah menjad `true` apabila form sedang berada di fase menembak atau memuat *loading*. Gunanya untuk 'mematikan' tombol klik selagi proses berjalan.

```tsx
    // Fungsi ini dipanggil ketika user selesai mengeklik tombol "Buat Akun"
    const submit: FormEventHandler = (e) => {
        e.preventDefault(); // Sangat penting! (Mencegah halaman memuat ulang layar penuh)
        
        post('/register', {
            onFinish: () => reset('password', 'password_confirmation'),
        });
    };
```
- Fungsi **`submit`** terpicu saat *form* dikirim oleh tombol pendaftaran.
- **`onFinish`**: Apabila proses sudah berakhir—entah itu ditolak atau sukses—program akan menghapus isi teks di kotak sandi dan biarkan field nama emailnya utuh agar user tak perlu capek mengetik kembali kalau ternyata sistem menolaknya awal-awal tadi.

```tsx
    // Form HTML di dalam baris tampilan antarmuka (JSX)
    <form onSubmit={submit} className="space-y-5">
        
        {/* Potongan input textbox untuk nama */}
        <input
            id="name"
            type="text"
            value={data.name}
            onChange={(e) => setData('name', e.target.value)}
        />
        {errors.name && (<p>⚠️ {errors.name}</p>)}
```
- **`value={data.name}`**: Memaksa paksa kondisi kolom tulis nama yang tampil di monitor harus 100% sama dengan ingatan data di otak React.
- **`onChange`**: Setiap sang pengguna mengetik walau cuma satu huruf, elemen inputan ini akan langsung "melapor" secepat kilat ke React (melakukan instruksi `setData`) ke bank memori React.
- Jika Laravel nantinya mengembalikan adanya peringatan error di input nama (seperi kurang panjang), maka tag peringatan merah XML (`<p>⚠️ ...</p>`) ini bakal otomatis nongol di tampilan bawah *textbox* nama ini.

### 3. Konsep yang Digunakan (React JS)
- **Komponen (Component)**: Cara React memecah tampilan layar jadi balok-balok susun berukuran mikro agar mudah digunakan kembali (file ini adalah salah satu balok/halamannya).
- **State** (`useForm` / `useState`): Bisa dibayangkan sebagai "Memori Lengan Cepat Diri Sendiri (RAM)" dari sang komponen untuk merekam info dinamis hasil interaksin pengguna tanpa melibatkan database server (lokal *real-time*).
- **Event Handling** (`onSubmit`, `onChange`): Radar pendeteksi aktivitas ketika sang pengguna mengeklik atau mengetik suatu interaksi tombol yang nyata di browser.

### 4. Analogi Sederhana 💡
Bayangkan halaman formulir (FrontEnd Form) ini tak ubahnya adalah **Kertas Formulir Fisik Pendaftaran di Sebuah Bank**, di mana di depannya dijaga penjaga otomatis yang pintar. 
- Saat kamu belum mulai menulis, lembarannya bersih tak terisi (`data` bernilai kosong `''`).
-  **`onChange`** adalah petugas mata tajam di loket keamanan yang menatap serta mengingat *setiap kali pergerakan pena-mu* mencoret secuil alfabet seketika ke bank memorinya (`setData`). 
- Pada akhirnya saat kamu menyodorkan selembar utuh berkas itu (`submit`) ke konter di loket utama. Kalau ternyata kolom tanda tangan tidak diisi, si petugas tadi seketika sigap menyilang merah berkasnya dengan penanda dari `errors` lalu meminta kamu lengkapi.

### 5. Best Practice & Potensi Error Utama
- **Lupa `e.preventDefault()`**: Cacat program terbesar bagi *Frontend Framework Single Page Application (SPA)*. Jika lupa disertakan sewaktu pemicu *submit*, halaman internet akan termuat-ulang penuh layar secara usang khas gaya HTML tahun 2000an! Rasa aplikasi sekilat kedipan ala ponsel pintar jadi lenyap; beserta melayang semua isian ketikan karena layar utamanya ter-refresh mentah-mentah.
- **Tombol Klik ganda / *Double Submit***: Karena file ini tangguh dari pabrikannya (Inertia Auth), maka ia sudah menggunakan *kondisi perlindungan loading* pada atribut tombol *submit*-nya: `disabled={processing}`. Ini efektif memberhentikan sikap gegabah peselancar web yang tidak sabaran kerap memencet *"Daftar, Daftar, Daftar"* tombol di klik beruntun sebelum server backend bereaksi di ujung sana!
