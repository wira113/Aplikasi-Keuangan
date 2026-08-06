# 📌 KONTEKS PROYEK: M-walletku (Ekosistem Flutter & Laravel)

Dokumen ini berfungsi sebagai peta konteks utama proyek **M-walletku** agar AI Asisten di masa mendatang dapat langsung memahami arsitektur, fitur, keamanan, dan struktur kode tanpa perlu memindai seluruh direktori proyek, sehingga menghemat kuota token secara signifikan.

---

## 1. Ringkasan Ekosistem & Lokasi Proyek
M-walletku adalah aplikasi manajemen keuangan pribadi yang terdiri dari dua komponen utama:
1. **Frontend Mobile (Flutter)**
   - **Lokasi Direktori:** `d:\Tugas dan Porto Ngoding\Flutter\Porto Belajar\aplikasi_keuangan`
   - **Deskripsi:** Aplikasi Android/iOS untuk mencatat transaksi keuangan, mengelola target tabungan secara lokal, dan berinteraksi dengan asisten keuangan AI (Gemini).
2. **Backend & Admin Panel (Laravel + Inertia React)**
   - **Lokasi Direktori:** `c:\laragon\www\backend-M-wallet`
   - **Deskripsi:** API server untuk menyimpan data transaksi pengguna, memproses logika asisten AI (Gemini), serta panel admin web realtime untuk memantau pengguna dan sisa kuota AI mereka.

---

## 2. Tech Stack & Arsitektur

### A. Backend (Laravel)
- **Framework**: Laravel 11
- **Admin Panel**: Inertia.js (React + TypeScript) styled dengan TailwindCSS.
- **Database**: MySQL / PostgreSQL.
- **Fitur Utama**:
  - API Transaksi & Autentikasi Pengguna.
  - Integrasi AI Controller (menghubungkan ke Gemini/OpenRouter API).
  - Monitoring Dashboard Pengguna secara realtime (Polling 5 detik).

### B. Frontend Mobile (Flutter)
- **Framework**: Flutter (Dart)
- **State & Storage**:
  - `SharedPreferences` untuk database lokal instan:
    - `transactions_json` (riwayat transaksi offline).
    - `saving_targets_json` (data target tabungan pengguna).
    - `ai_free_percentage` & `ai_premium_percentage` (kuota limit harian AI).
- **Network Client**: `ApiService` dengan HTTP client bawaan untuk sinkronisasi data ke Laravel.

---

## 3. Berkas & Direktori Penting

### 📱 Frontend (Flutter)
- **`lib/main.dart`**: Entrypoint aplikasi dan inisialisasi awal.
- **`lib/beranda/beranda.dart`**: Halaman utama (>4000 baris) yang menangani Dashboard, interaksi Chat dengan Asisten AI, dan visualisasi list Target Tabungan (Expandable).
- **`lib/services/api_service.dart`**: Service layer penghubung API Backend (Login, Register, Sinkronisasi Transaksi, AI Chat/OCR).
- **`lib/Transaksi/transaksi.dart`**: Halaman pencatatan dan riwayat transaksi keuangan manual.

### 💻 Backend (Laravel)
- **`routes/api.php`**: Endpoint API untuk aplikasi mobile (autentikasi, transaksi, AI).
- **`routes/web.php`**: Routing dashboard web admin.
- **`app/Http/Controllers/Api/AiController.php`**: Controller utama pemrosesan instruksi AI, riwayat chat, dan OCR struk belanja.
- **`app/Http/Middleware/AiRateLimit.php`**: Gatekeeper kuota request AI harian.
- **`resources/js/pages/users/index.tsx`**: Dashboard web admin untuk melihat sisa kuota AI pengguna secara realtime.

---

## 4. Spesifikasi Mekanisme Fitur Utama

### A. Sistem Rate Limit AI (Persentase 100% -> 0%)
- **Mekanisme Kuota**: Free user dibatasi kuotanya menggunakan sistem persentase yang menurun (100% ke 0%).
- **Pengurangan Kuota**:
  - Kirim teks prompt biasa mengonsumsi persentase kecil.
  - Scan struk gambar/kamera mengonsumsi persentase besar.
  - Premium User memiliki batas terpisah dengan kuota yang jauh lebih besar/aman.
- **Tindakan 0%**: Jika kuota menyentuh 0%, aplikasi Flutter otomatis memblokir input prompt dan memunculkan pop-up modal penawaran "Upgrade Premium".
- **Dashboard Admin**: Panel web `/users` menampilkan sisa kuota pengguna secara realtime menggunakan pooling request otomatis setiap 5 detik.

### B. Target Tabungan (Savings Target)
- **Penyimpanan**: Disimpan di SharedPreferences (`saving_targets_json`).
- **Atribut Objek JSON**:
  ```json
  {
    "id": 1,
    "name": "Beli Monitor",
    "targetAmount": 2000000.0,
    "currentAmount": 500000.0,
    "icon": "computer"
  }
  ```
- **Pilihan Avatar/Ikon**: Didukung oleh helper `_getSavingIcon()` dengan opsi ikon: `savings` (Celengan/Umum), `car` (Mobil), `computer` (Komputer), `motorcycle` (Motor), `emergency` (Perisai/Darurat), `house` (Rumah), dan `travel` (Pesawat/Travel).
- **Pencegahan Duplikat**: Validasi nama target dilakukan sebelum penyimpanan (baik melalui Dialog manual maupun Asisten AI) agar tidak terjadi duplikasi instansiasi.
- **Nabung Manual**: Terdapat tombol "Tambah Tabungan" di detail tile yang di-expand untuk menambahkan nominal uang secara langsung ke target tabungan tersebut.

### C. Alur Alokasi Pemasukan via AI (Asisten AI)
```mermaid
sequenceDiagram
    User->>Flutter Chat: "Gaji masuk 5jt, tolong alokasikan 2jt ke Beli Monitor"
    Flutter Chat->>Laravel API: POST /api/ai/chat
    Laravel API->>Gemini API: Proses prompt alokasi
    Gemini API-->>Laravel API: Kembalikan JSON Alokasi
    Laravel API-->>Flutter Chat: JSON Alokasi parsed
    Flutter Chat->>User: "Apakah Anda setuju alokasi Rp2.000.000 ke Beli Monitor? (Ya/Tidak)"
    User->>Flutter Chat: "Ya"
    Flutter Chat->>SharedPreferences: Update currentAmount target Beli Monitor (+2jt)
    Flutter Chat->>Laravel API: POST /api/transactions (Simpan transaksi pemasukan & log alokasi)
```

---

## 5. Aturan Kerja AI (Workspace Rules)
AI Asisten harus selalu mematuhi aturan berikut demi efisiensi token dan keamanan kode:
1. **Jangan refactor tanpa diminta**: Jangan mengubah struktur folder, penamaan variabel, atau melakukan perbaikan kode di luar ruang lingkup tugas utama.
2. **Kirim Patch / Baris Berubah saja**: Selalu prioritaskan mengirim potongan kode spesifik (diff / baris yang diubah) daripada menuliskan ulang satu file penuh.
3. **Patuhi Batasan Modifikasi Proyek**: Jangan pernah memodifikasi berkas Dart di Flutter secara langsung kecuali setelah mendapatkan konfirmasi eksplisit dari pengguna (ikuti model asisten mandiri/panduan belajar).
4. **Gunakan Baseline Linter**: Masalah type checking PHPStan backend yang bersifat historis diatasi dengan file `phpstan-baseline.neon`.
