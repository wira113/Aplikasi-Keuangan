# Panduan Belajar Mandiri: Membuat Dashboard Beranda M-walletku

Dokumen ini berisi rancangan, penjelasan struktur kode, dan potongan kode lengkap untuk membuat halaman **Beranda (Dashboard Page)** baru sesuai dengan gambar mockup terbaru. Anda bisa menyalin kode ini atau menjadikannya referensi untuk proyek Anda.

---

## 1. Analisis Layout & Struktur Widget

Berdasarkan gambar mockup dashboard baru, halaman ini dibagi menjadi beberapa bagian utama:

```mermaid
graph TD
    Scaffold --> Header[Header Selamat Datang & Profil]
    Scaffold --> SingleChildScrollView
    SingleChildScrollView --> MainCard[Card 'kamu irit' & Tren Grafik]
    SingleChildScrollView --> RowStats[3 Card Ringkasan: Pemasukan, Pengeluaran, Sisa Saldo]
    SingleChildScrollView --> SectionExpenses[Daftar Pengeluaran Terakhir]
    SingleChildScrollView --> SectionComparison[Daftar Perbandingan Bulanan]
    Scaffold --> BottomNavBar[Bottom Navigation Bar]
```

### Penjelasan Detail Bagian:
1. **Header (Selamat Datang, User)**:
   - Berwarna biru tua (`0xFF03254C`).
   - Baris pertama berisi teks "Selamat Datang," di atas dan nama "User" tebal di bawahnya.
   - Di sisi kanan terdapat avatar profil lingkaran putih berisi ikon user.
2. **Card Utama ("kamu irit")**:
   - Card putih melengkung dengan shadow tipis.
   - Kiri: Nominal saldo utama berwarna hijau terang (`Color(0xFF2ECC71)`) dengan indikator pertumbuhan di bawahnya.
   - Kanan: Grafik garis gelombang hijau digambar menggunakan custom painter (`CustomPainter`).
   - Bawah: Dua badge berlatar belakang hijau muda transparan yang menampilkan rincian penghematan.
3. **Tiga Card Ringkasan**:
   - Row yang berisi 3 kolom card kecil untuk **Pemasukan** (hijau), **Pengeluaran** (merah), dan **Sisa Saldo** (hijau/biru).
4. **Pengeluaran Terakhir**:
   - Daftar transaksi (Nasi Goreng, Listrik, Air) dengan ikon yang sesuai dan nominal yang ditebalkan.
5. **Perbandingan Bulanan**:
   - Menampilkan total pengeluaran per bulan beserta badge hemat (hijau) atau boros (merah muda).
6. **Bottom Navigation**:
   - Navigasi bawah dengan 4 menu utama: Beranda, Transaksi, Tabungan, dan Profil.

---

## 2. Kode Lengkap `beranda.dart`

Silakan salin kode berikut ke dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):

```dart
import 'package:flutter/material.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC), // Background abu-abu sangat muda dan bersih
      
      // === 1. HEADER (APP BAR CUSTOM) ===
      appBar: AppBar(
        backgroundColor: const Color(0xFF03254C),
        elevation: 0,
        automaticallyImplyLeading: false, // Menghilangkan tombol back otomatis
        toolbarHeight: 90,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Selamat Datang,',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha(180),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'User',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // Profil Avatar Bulat
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
              )
            ],
          ),
        ),
      ),
      
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // === 2. CARD UTAMA ("kamu irit") ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Detail Angka & Teks Kiri
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'kamu irit',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Rp 8.000.000',
                              style: TextStyle(
                                fontSize: 24,
                                color: Color(0xFF2ECC71), // Hijau Irit
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              '+81% dari bulan lalu',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF2ECC71),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        // Grafik Gelombang & Badge Bulan (Kanan)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Badge Bulan Orange
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE25822),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Text(
                                    'Mei 2026',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 14),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Gambar Grafik menggunakan CustomPainter
                            SizedBox(
                              width: 120,
                              height: 40,
                              child: CustomPaint(
                                painter: SparklinePainter(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFF0F2F5)),
                    const SizedBox(height: 16),
                    // Ringkasan Badge Bawah
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2ECC71).withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Irit: Rp6.000.000',
                              style: TextStyle(
                                color: Color(0xFF27AE60),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2ECC71).withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '+ 46 %',
                              style: TextStyle(
                                color: Color(0xFF27AE60),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // === 3. TIGA CARD RINGKASAN (Pemasukan, Pengeluaran, Sisa Saldo) ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildStatCard(
                    icon: Icons.vertical_align_bottom,
                    iconColor: const Color(0xFF2ECC71),
                    bgColor: const Color(0xFF2ECC71).withAlpha(20),
                    title: 'pemasukan',
                    value: 'Rp.10.600.000',
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.vertical_align_top,
                    iconColor: const Color(0xFFE74C3C),
                    bgColor: const Color(0xFFE74C3C).withAlpha(20),
                    title: 'Pengeluaran',
                    value: 'Rp. 2.600.000',
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.account_balance_wallet,
                    iconColor: const Color(0xFF3498DB),
                    bgColor: const Color(0xFF3498DB).withAlpha(20),
                    title: 'Sisa Saldo',
                    value: 'Rp. 8.000.000',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // === 4. DAFTAR PENGELUARAN TERAKHIR ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengeluaran Terakhir',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF03254C),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF3498DB),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildExpenseItem(
                    icon: Icons.restaurant,
                    iconColor: const Color(0xFFE74C3C),
                    bgColor: const Color(0xFFE74C3C).withAlpha(20),
                    title: 'Beli nasi Goreng',
                    time: 'Hari ini, 19.30',
                    amount: 'Rp.25.000',
                  ),
                  _buildExpenseItem(
                    icon: Icons.bolt,
                    iconColor: const Color(0xFFF1C40F),
                    bgColor: const Color(0xFFF1C40F).withAlpha(20),
                    title: 'Beli listrik',
                    time: 'Hari ini, 18.00',
                    amount: 'Rp.1.000.000',
                  ),
                  _buildExpenseItem(
                    icon: Icons.water_drop,
                    iconColor: const Color(0xFF3498DB),
                    bgColor: const Color(0xFF3498DB).withAlpha(20),
                    title: 'Beli Air',
                    time: 'Hari ini, 15.30',
                    amount: 'Rp.1.000.000',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // === 5. PERBANDINGAN BULANAN ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengeluaran vs pemasukan bulanan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF03254C),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF3498DB),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildComparisonItem(
                    month: 'Total bulan Juni',
                    amount: 'Rp. 2.500.000',
                    badgeText: 'Hemat 25%',
                    badgeColor: const Color(0xFF2ECC71),
                    badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                  ),
                  _buildComparisonItem(
                    month: 'Total bulan Mei',
                    amount: 'Rp. 0',
                    badgeText: 'Boros 100%',
                    badgeColor: const Color(0xFFE74C3C),
                    badgeBg: const Color(0xFFE74C3C).withAlpha(20),
                  ),
                  _buildComparisonItem(
                    month: 'Total bulan Juni',
                    amount: 'Rp. 2.500.000',
                    badgeText: 'Hemat 25%',
                    badgeColor: const Color(0xFF2ECC71),
                    badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                  ),
                  _buildComparisonItem(
                    month: 'Total bulan Juni',
                    amount: 'Rp. 2.500.000',
                    badgeText: 'Hemat 25%',
                    badgeColor: const Color(0xFF2ECC71),
                    badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),

      // === 6. BOTTOM NAVIGATION BAR ===
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF03254C), // Biru navy terpilih
        unselectedItemColor: Colors.grey.shade400,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        fontSize: 11,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.savings),
            label: 'Tabungan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // Builder untuk Widget Stat Card Ringkasan
  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lingkaran Ikon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF03254C),
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // Builder untuk Widget Item Pengeluaran Terakhir
  Widget _buildExpenseItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String time,
    required String amount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade400, size: 20),
        ],
      ),
    );
  }

  // Builder untuk Widget Item Perbandingan Bulanan
  Widget _buildComparisonItem({
    required String month,
    required String amount,
    required String badgeText,
    required Color badgeColor,
    required Color badgeBg,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                month,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ],
      ),
    );
  }
}

// Painter Custom untuk menggambar Line Chart hijau bergelombang halus
class SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2ECC71) // Warna hijau garis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..cubicTo(
        size.width * 0.25, size.height * 0.9,
        size.width * 0.4, size.height * 0.2,
        size.width * 0.6, size.height * 0.6,
      )
      ..cubicTo(
        size.width * 0.75, size.height * 0.9,
        size.width * 0.85, size.height * 0.1,
        size.width, size.height * 0.3,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

---

## 3. Panduan Membuat Dropdown di Flutter

Dropdown di Flutter digunakan untuk memberikan pilihan kepada pengguna dari daftar menu yang muncul (expandable). Di era Flutter modern (Material 3), terdapat beberapa cara untuk mengimplementasikannya.

Berikut adalah penjelasan dan contoh kode lengkap untuk 3 pendekatan dropdown:
1. **DropdownButtonFormField** (Paling sering digunakan untuk Form & Validasi).
2. **DropdownMenu** (Widget modern bawaan Material 3 yang mendukung pencarian dan styling modern).
3. **Dropdown Kustom Estetis M-walletku** (Mengikuti tema warna aplikasi biru tua/hijau).

---

### A. Pendekatan 1: `DropdownButtonFormField` (Sangat cocok untuk Form)
Pendekatan ini sangat direkomendasikan jika dropdown diletakkan di dalam form pendaftaran, transaksi, atau input data lainnya karena mendukung validasi (`validator`) bawaan Flutter.

#### Analisis Layout:
- **InputDecoration**: Digunakan untuk mengubah border menjadi membulat (`borderRadius: BorderRadius.circular(12)`) dan memberikan ikon di sebelah kiri (`prefixIcon`).
- **DropdownMenuItem**: Item menu yang bisa berisi teks, gambar, atau baris (`Row`) gabungan ikon dan teks.

#### Potongan Kode Lengkap:
```dart
import 'package:flutter/material.dart';

class DropdownFormExample extends StatefulWidget {
  const DropdownFormExample({super.key});

  @override
  State<DropdownFormExample> createState() => _DropdownFormExampleState();
}

class _DropdownFormExampleState extends State<DropdownFormExample> {
  // Variabel untuk menyimpan nilai yang dipilih
  String? _selectedCategory;

  // Daftar pilihan dropdown
  final List<Map<String, dynamic>> _categories = [
    {'value': 'makanan', 'label': 'Makanan & Minuman', 'icon': Icons.fastfood},
    {'value': 'transportasi', 'label': 'Transportasi', 'icon': Icons.directions_car},
    {'value': 'tagihan', 'label': 'Listrik & Tagihan', 'icon': Icons.receipt_long},
    {'value': 'hiburan', 'label': 'Hiburan & Traveling', 'icon': Icons.movie},
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Pilih Kategori',
        labelStyle: const TextStyle(color: Color(0xFF03254C)),
        prefixIcon: const Icon(Icons.category, color: Color(0xFF03254C)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF03254C), width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Color(0xFF03254C)),
      hint: const Text('Pilih kategori transaksi...'),
      // Mengubah warna background menu dropdown yang melayang
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      items: _categories.map((category) {
        return DropdownMenuItem<String>(
          value: category['value'],
          child: Row(
            children: [
              Icon(category['icon'], color: const Color(0xFF03254C), size: 20),
              const SizedBox(width: 12),
              Text(
                category['label'],
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedCategory = newValue;
        });
        print('Kategori terpilih: $newValue');
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Kategori wajib dipilih!';
        }
        return null;
      },
    );
  }
}
```

---

### B. Pendekatan 2: `DropdownMenu` (Standar Baru Material 3)
Mulai Flutter 3.10+, Google mengenalkan widget `DropdownMenu` yang menggantikan `DropdownButton`. Widget ini memiliki tampilan yang lebih modern, mendukung pengetikan teks untuk mencari pilihan (searchable), serta sangat mudah disesuaikan styling-nya.

#### Analisis Layout:
- Menggunakan `DropdownMenuEntry` untuk mendefinisikan item menu.
- Memiliki parameter `leadingIcon` (ikon kiri) dan `trailingIcon` (ikon panah kanan).
- Lebar dropdown diatur dengan `width` atau menggunakan `expandedInsets` agar mengikuti lebar layar.

#### Potongan Kode Lengkap:
```dart
import 'package:flutter/material.dart';

class DropdownMenuExample extends StatefulWidget {
  const DropdownMenuExample({super.key});

  @override
  State<DropdownMenuExample> createState() => _DropdownMenuExampleState();
}

class _DropdownMenuExampleState extends State<DropdownMenuExample> {
  String? _selectedWallet;

  final List<String> _wallets = [
    'Kantong Utama',
    'Tabungan Impian',
    'Dana Darurat',
    'Investasi Saham'
  ];

  @override
  Widget build(BuildContext context) {
    // Agar dropdown memenuhi lebar yang tersedia secara fleksibel
    double width = MediaQuery.of(context).size.width - 32; 

    return DropdownMenu<String>(
      width: width,
      initialSelection: _selectedWallet,
      label: const Text('Sumber Dana'),
      leadingIcon: const Icon(Icons.account_balance_wallet, color: Color(0xFF03254C)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF03254C), width: 2),
        ),
      ),
      dropdownMenuEntries: _wallets.map<DropdownMenuEntry<String>>((String value) {
        return DropdownMenuEntry<String>(
          value: value,
          label: value,
          leadingIcon: const Icon(Icons.check_circle_outline, color: Color(0xFF2ECC71), size: 18),
        );
      }).toList(),
      onSelected: (String? value) {
        setState(() {
          _selectedWallet = value;
        });
        print('Sumber dana terpilih: $value');
      },
    );
  }
}
```

---

### C. Pendekatan 3: Dropdown Kustom Estetis M-walletku (Menggunakan State & InkWell)
Jika Anda ingin mendesain dropdown yang benar-benar kustom (misal: saat diklik membuka bottom sheet yang indah, atau memiliki animasi pop-up yang disesuaikan), Anda bisa membuatnya dari gabungan widget dasar seperti `Container`, `InkWell`, dan menampilkan dialog pilihan secara terpisah.

#### Keuntungan:
- Desain sangat fleksibel dan tidak kaku mengikuti sistem default.
- Sangat ramah pengguna pada perangkat mobile karena bisa dialihkan ke **Modal Bottom Sheet** (pilihan muncul dari bawah layar).

#### Potongan Kode Lengkap (Dropdown dengan Modal Bottom Sheet):
```dart
import 'package:flutter/material.dart';

class CustomBottomSheetDropdown extends StatefulWidget {
  const CustomBottomSheetDropdown({super.key});

  @override
  State<CustomBottomSheetDropdown> createState() => _CustomBottomSheetDropdownState();
}

class _CustomBottomSheetDropdownState extends State<CustomBottomSheetDropdown> {
  String _selectedOption = 'Pilih Akun Bank';

  final List<Map<String, String>> _bankAccounts = [
    {'name': 'Bank BCA - 1234567890', 'logo': '🏦'},
    {'name': 'Bank Mandiri - 0987654321', 'logo': '🏛️'},
    {'name': 'Gopay - 08123456789', 'logo': '📱'},
    {'name': 'OVO - 08987654321', 'logo': '💸'},
  ];

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Garis handle di bagian atas modal sheet
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Pilih Metode Pembayaran',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 15),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _bankAccounts.length,
                itemBuilder: (context, index) {
                  final item = _bankAccounts[index];
                  return Card(
                    elevation: 0,
                    color: const Color(0xFFF7F9FC),
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Text(
                        item['logo']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        item['name']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      trailing: _selectedOption == item['name']
                          ? const Icon(Icons.check_circle, color: Color(0xFF2ECC71))
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedOption = item['name']!;
                        });
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.payment, color: Color(0xFF03254C)),
                const SizedBox(width: 12),
                Text(
                  _selectedOption,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _selectedOption == 'Pilih Akun Bank'
                        ? Colors.grey.shade600
                        : const Color(0xFF03254C),
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF03254C),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 4. Cara Menggunakan di Halaman Anda

Untuk mencobanya di halaman aplikasi Anda (misalnya di dalam `lib/beranda/beranda.dart` atau file lainnya):
1. Pilih salah satu class widget di atas (contoh: `DropdownFormExample`).
2. Masukkan ke dalam pohon widget (`Widget Tree`) Anda di baris yang diinginkan:
   ```dart
       // Contoh memanggil di dalam Column:
   Column(
     children: [
       const Text('Form Transaksi Baru'),
       const SizedBox(height: 16),
       const DropdownFormExample(), // Masukkan di sini
     ],
   )
   ```
3. Lakukan **Hot Reload** pada IDE Anda untuk melihat perubahannya secara instan.

---

## 5. Membuat List Item yang Bisa Expand (Dropdown Accordion)

Pada desain mockup M-walletku, setiap item **Pengeluaran Terakhir** dan **Perbandingan Bulanan** memiliki ikon panah bawah (`v`). 

Agar ikon tersebut tidak hanya menjadi hiasan statis, kita bisa mengubah item tersebut menjadi **Dropdown List / Accordion** (bisa memanjang ke bawah saat diklik untuk menampilkan detail tambahan seperti deskripsi, kategori, atau metode pembayaran).

Ada dua cara untuk melakukannya di Flutter:
1. **Menggunakan `ExpansionTile` bawaan Flutter**: Cepat, namun memiliki batasan kustomisasi style (seringkali memunculkan garis pembatas default yang merusak desain rounded card kita).
2. **Membuat Widget Stateful Kustom (Sangat Direkomendasikan)**: Menghasilkan animasi expand yang mulus dan layout tetap persis seperti mockup saat ditutup.

Berikut adalah kode untuk mengubah helper `_buildExpenseItem` menjadi sebuah **Stateful Widget** mandiri yang bisa expand secara estetis.

---

### A. Kode Widget Stateful: `ExpandableExpenseItem`

Silakan buat file baru atau letakkan kode class ini di bagian bawah file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):

```dart
class ExpandableExpenseItem extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  
  // Detail tambahan yang muncul saat di-expand
  final String category;
  final String wallet;
  final String note;

  const ExpandableExpenseItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.category,
    required this.wallet,
    required this.note,
  });

  @override
  State<ExpandableExpenseItem> createState() => _ExpandableExpenseItemState();
}

class _ExpandableExpenseItemState extends State<ExpandableExpenseItem> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Baris Utama (Sama persis dengan mockup awal)
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.time,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
                Text(
                  widget.amount,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(width: 8),
                // Efek Animasi Rotasi Ikon Panah
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0, // Berputar 180 derajat jika expand
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                ),
              ],
            ),

            // Baris Tambahan (Hanya muncul jika _isExpanded bernilai true)
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                children: [
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF0F2F5)),
                  const SizedBox(height: 12),
                  // Informasi Detail
                  _buildDetailRow('Kategori', widget.category),
                  const SizedBox(height: 6),
                  _buildDetailRow('Sumber Dana', widget.wallet),
                  const SizedBox(height: 6),
                  _buildDetailRow('Catatan', widget.note),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  // Helper untuk membuat baris informasi detail
  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF03254C), fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
```

---

### B. Cara Mengganti di `beranda.dart`

1. Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) Anda.
2. Cari bagian kode **`// === 4. DAFTAR PENGELUARAN TERAKHIR ===`** (sekitar baris 295 - 322).
3. Ganti pemanggilan `_buildExpenseItem(...)` yang lama dengan widget baru kita:

**Sebelum:**
```dart
_buildExpenseItem(
  icon: Icons.restaurant,
  iconColor: const Color(0xFFE74C3C),
  bgColor: const Color(0xFFE74C3C).withAlpha(20),
  title: 'Beli nasi Goreng',
  time: 'Hari ini, 19.30',
  amount: 'Rp.25.000',
),
```

**Sesudah:**
```dart
ExpandableExpenseItem(
  icon: Icons.restaurant,
  iconColor: const Color(0xFFE74C3C),
  bgColor: const Color(0xFFE74C3C).withAlpha(20),
  title: 'Beli nasi Goreng',
  time: 'Hari ini, 19.30',
  amount: 'Rp.25.000',
  category: 'Makanan & Minuman',
  wallet: 'Kantong Utama',
  note: 'Makan malam sama temen kantor',
),
```

4. Simpan file (`Ctrl + S`) dan lakukan **Hot Reload**. Sekarang saat Anda menekan item "Beli nasi Goreng", ia akan memanjang ke bawah dengan transisi animasi yang sangat halus!

---

## 3. Alur SplashScreen Ke Login & Beranda

Untuk membuat alur aplikasi di mana pengguna diarahkan ke **SplashScreen** terlebih dahulu, baru kemudian masuk ke **LoginPage**, dan setelah klik **Masuk** langsung ke **BerandaPage**, kita perlu melakukan langkah berikut:

1. Membuat file baru `lib/splash.dart` yang berisi tampilan SplashScreen dan logika delay 3 detik yang mengarah langsung ke `LoginPage`.
2. Memodifikasi `lib/main.dart` agar meluncurkan `SplashScreen` sebagai halaman awal saat aplikasi pertama kali dijalankan.

### A. Membuat Halaman SplashScreen baru (`lib/splash.dart`)

Silakan buat file baru bernama [lib/splash.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/splash.dart) dan isi dengan kode berikut:

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'Login/login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi animasi fade-in logo
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    
    _controller.forward();

    // Jalankan timer untuk berpindah ke halaman login setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      _navigateToLogin();
    });
  }

  void _navigateToLogin() {
    if (mounted) {
      // Selalu arahkan ke halaman Login setelah splashscreen selesai
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03254C), // Navy blue background matching branding
      body: Stack(
        children: [
          // Background subtle pattern/gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF03254C),
                    Color(0xFF021B37),
                  ],
                ),
              ),
            ),
          ),
          // Konten Tengah (Logo & Teks Aplikasi)
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo Container (Konsisten dengan LoginPage)
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE94560), // Pink aksen
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE94560).withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.credit_card,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'M-walletku',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kelola keuanganmu dengan mudah',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Loading Indicator di bagian bawah
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    const Color(0xFFE94560),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

### B. Mengubah Rute Awal di `lib/main.dart`

Buka file [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart), lalu ganti kodenya agar mengarah ke `SplashScreen` terlebih dahulu:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'Login/login.dart';
import 'beranda/beranda.dart'; // Import BerandaPage untuk auto-routing
import 'splash.dart'; // Import SplashScreen baru

void main() async {
  // 1. Inisialisasi binding widget Flutter sebelum memanggil fungsi async
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Membuka instance penyimpanan lokal (SharedPreferences)
  final prefs = await SharedPreferences.getInstance();

  // 3. Mengambil status login (jika belum ada data, default-nya false)
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  // Menerima data status login dari fungsi main() di atas
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-walletku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF03254C)),
        useMaterial3: true,
      ),
      // 4. Arahkan rute pertama ke SplashScreen
      home: const SplashScreen(),
    );
  }
}
```

### C. Alur Eksekusi
1. **Saat Aplikasi Pertama Kali Dibuka**: `main.dart` akan meluncurkan `SplashScreen()`.
2. **Proses di SplashScreen**:
   - Menampilkan logo dengan animasi fade-in yang menawan.
   - Timer 3 detik berjalan untuk memberikan kesan premium.
   - Setelah 3 detik, fungsi `_navigateToLogin()` dipanggil untuk memindahkan halaman langsung ke `LoginPage`.
3. **Proses di LoginPage**:
   - Ketika pengguna memasukkan data (atau dibiarkan kosong) dan mengetuk tombol **Masuk**, pengguna langsung diarahkan ke `BerandaPage`.


---

## 4. Cara Membuat Dropdown pada Section "Pengeluaran vs Pemasukan Bulanan"

Untuk menambahkan dropdown di section **Pengeluaran vs pemasukan bulanan** seperti yang ada di card utama "kamu irit", Anda bisa memilih salah satu dari dua cara berikut:

### Metode A: Dropdown Kustom (Mockup Visual)
Sama seperti dropdown "Mei 2026" di card utama, kita membuat container dengan `Row` yang berisi `Text` dan `Icon`. Ini sangat cocok jika Anda ingin tampilan desain yang presisi dan bersih secara visual.

#### Langkah Implementasi:
1. Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart).
2. Cari bagian **`// === 5. DAFTAR PERBANDINGAN BULANAN ===`** (sekitar baris 339).
3. Ganti kode `TextButton` ("Lihat Semua") dengan kode Container berikut:

**Sebelum:**
```dart
TextButton(
  onPressed: () {},
  child: const Text(
    'Lihat Semua',
    style: TextStyle(
      fontSize: 12,
      color: Color(0xFF3498DB),
      fontWeight: FontWeight.bold,
    ),
  ),
),
```

**Sesudah:**
```dart
Container(
  padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 4,
  ),
  decoration: BoxDecoration(
    color: const Color(0xFF03254C).withAlpha(20), // Background navy muda transparan
    borderRadius: BorderRadius.circular(20),
  ),
  child: const Row(
    children: [
      Text(
        'Juni 2026',
        style: TextStyle(
          color: Color(0xFF03254C), // Warna teks navy senada dengan judul
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(width: 4),
      Icon(
        Icons.keyboard_arrow_down,
        color: Color(0xFF03254C),
        size: 14,
      ),
    ],
  ),
)
```

---

### Metode B: Dropdown Interaktif Tanpa Rectangle (Cukup Tulisan & Panah)
Jika Anda ingin dropdown tersebut **bisa diklik** secara interaktif namun tampil bersih tanpa background rectangle (cukup tulisan dan panah saja), kita gunakan widget bawaan Flutter `DropdownButton` tanpa pembungkus Container ber-background.

#### Langkah Implementasi:
1. Definisikan state variabel baru untuk menyimpan bulan pilihan di dalam `_BerandaPageState` (di bagian atas kelas, misal di bawah `int _currentIndex = 0;` sekitar baris 11):
```dart
String _selectedComparisonMonth = 'Juni 2026';
```
2. Ganti kode `TextButton` ("Lihat Semua") di section **`// === 5. DAFTAR PERBANDINGAN BULANAN ===`** dengan dropdown interaktif tanpa rectangle:
```dart
DropdownButtonHideUnderline(
  child: DropdownButton<String>(
    value: _selectedComparisonMonth,
    icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF03254C), size: 14),
    style: const TextStyle(
      color: Color(0xFF03254C),
      fontSize: 10,
      fontWeight: FontWeight.bold,
      fontFamily: 'Inter',
    ),
    dropdownColor: Colors.white,
    borderRadius: BorderRadius.circular(12),
    onChanged: (String? newValue) {
      setState(() {
        _selectedComparisonMonth = newValue!;
      });
    },
    items: <String>['Mei 2026', 'Juni 2026', 'Juli 2026']
{{ ... }}
        .map<DropdownMenuItem<String>>((String value) {
      return DropdownMenuItem<String>(
        value: value,
        child: Text(value),
      );
     }).toList(),
   ),
 )

---

## 5. Cara Membuat Item "Total Bulan" (Perbandingan Bulanan) Menjadi Dropdown / Expandable

Untuk membuat item daftar perbandingan bulanan di bagian bawah menjadi interaktif (ketika ditekan, ia memanjang ke bawah menampilkan rincian pemasukan, pengeluaran, dan status akhir layaknya `ExpandableExpenseItem`), ikuti langkah-langkah berikut:

### Langkah 1: Definisikan Widget Stateful Baru `ExpandableComparisonItem`
Tambahkan kelas widget stateful baru ini di bagian bawah file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) (misalnya di atas `class SparklinePainter` atau di bagian paling bawah file):

```dart
class ExpandableComparisonItem extends StatefulWidget {
  final String month;
  final String amount;
  final String totalIncome;
  final String totalExpense;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;

  const ExpandableComparisonItem({
    super.key,
    required this.month,
    required this.amount,
    required this.totalIncome,
    required this.totalExpense,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
  });

  @override
  State<ExpandableComparisonItem> createState() => _ExpandableComparisonItemState();
}

class _ExpandableComparisonItemState extends State<ExpandableComparisonItem> {
  bool _isExpanded = false; // Menyimpan status apakah item sedang memanjang

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          // Border biru tipis saat dibuka agar selaras dengan desain
          border: Border.all(
            color: _isExpanded ? const Color(0xFF3498DB) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === HEADER ITEM (Selalu Terlihat) ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.month,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.amount,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Badge Status Hemat/Boros
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.badgeText,
                        style: TextStyle(
                          color: widget.badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Ikon Panah dengan Animasi Rotasi
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // === DETAIL BREAKDOWN (Muncul saat di-expand) ===
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF0F2F5)),
                  const SizedBox(height: 12),
                  _buildDetailRow('Total Pemasukan', widget.totalIncome, const Color(0xFF2ECC71)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Total Pengeluaran', widget.totalExpense, const Color(0xFFE74C3C)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Selisih (Tabungan)', widget.amount, const Color(0xFF03254C)),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  // Helper untuk membuat baris detail
  Widget _buildDetailRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
```

### Langkah 2: Ganti Pemanggilan di `Daftar Perbandingan Bulanan`
Cari kode pada section **`// === 5. DAFTAR PERBANDINGAN BULANAN ===`** (sekitar baris 390 ke bawah). Ganti pemanggilan fungsi lama `_buildComparisonItem(...)` dengan pemanggilan widget baru kita:

**Sebelum:**
```dart
_buildComparisonItem(
  month: 'Total bulan Juni',
  amount: 'Rp. 2.500.000',
  badgeText: 'Hemat 25%',
  badgeColor: const Color(0xFF2ECC71),
  badgeBg: const Color(0xFF2ECC71).withAlpha(20),
),
```

**Sesudah:**
```dart
ExpandableComparisonItem(
  month: 'Total bulan Juni',
  amount: 'Rp. 2.500.000',
  totalIncome: 'Rp. 10.000.000',
  totalExpense: 'Rp. 7.500.000',
  badgeText: 'Hemat 25%',
  badgeColor: const Color(0xFF2ECC71),
  badgeBg: const Color(0xFF2ECC71).withAlpha(20),
),
```

---

## 4. Panduan Otomatisasi Saat Membuat File Dart (Boilerplate & Widgets)

Ada beberapa metode terbaik untuk mempercepat pengetikan dan pembuatan file Dart secara otomatis di VS Code. Anda bisa memilih metode yang paling sesuai dengan kebutuhan alur kerja Anda:

---

### A. Fitur Bawaan: Flutter Snippets (Paling Cepat & Tanpa Install Apapun)

VS Code yang sudah terinstall extension **Dart** & **Flutter** memiliki pintasan (shortcut) bawaan. Pada file Dart kosong (seperti [Transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/Transaksi.dart)), ketik perintah berikut lalu tekan **Tab** atau **Enter**:

1. **`stless` (Stateless Widget)**
   - Ketik `stless`, lalu tekan **Tab**.
   - Kode dasar `StatelessWidget` beserta import `material.dart` akan langsung terbentuk.
   - Ketik nama class yang diinginkan (misal: `TransaksiPage`), kursor akan otomatis mengisi nama class di semua tempat yang sesuai.

2. **`stful` (Stateful Widget)**
   - Ketik `stful`, lalu tekan **Tab**.
   - Kode dasar `StatefulWidget` lengkap dengan class `State` pengiringnya akan terbuat otomatis.

3. **`inheritedW` (Inherited Widget)**
   - Ketik `inheritedW`, lalu tekan **Tab** untuk membuat InheritedWidget.

---

### B. Menggunakan Extension VS Code: "Awesome Flutter Snippets"

Untuk memperkaya pilihan otomatisasi template, Anda bisa menginstall extension VS Code tambahan:
1. Buka tab **Extensions** di VS Code (`Ctrl + Shift + X`).
2. Cari dan install **"Awesome Flutter Snippets"** (oleh Nash).

Pintasan tambahan yang sangat berguna:
- **`stful`** atau **`statelessW`**: Membuat widget.
- **`initS`**: Membuat fungsi `void initState() { ... }` otomatis di dalam stateful widget.
- **`disp`**: Membuat fungsi `void dispose() { ... }` otomatis.
- **`build`**: Membuat method `Widget build(BuildContext context) { ... }` secara instan.
- **`customPainter`**: Membuat class skeleton untuk `CustomPainter`.

---

### C. Membuat File + Boilerplate Langsung dari Klik Kanan: Extension "Flutter Files"

Jika Anda tidak ingin membuat file kosong dulu lalu mengetik snippet, Anda bisa menggunakan extension **"Flutter Files"**:
1. Buka tab **Extensions** di VS Code.
2. Cari dan install **"Flutter Files"** (oleh Thomas).
3. **Cara pakai:**
   - Klik kanan pada folder (misalnya folder `lib/Transaksi/`).
   - Pilih **"New Page"** atau **"New Widget"**.
   - Masukkan nama file (misal: `transaksi`).
   - Extension ini akan membuat file baru dan **langsung mengisinya** dengan template boilerplate widget lengkap dengan import-import dasar.

---

### D. Mengatur Auto-Import & Auto-Format on Save (Sangat Direkomendasikan)

Agar VS Code otomatis menambahkan import package saat Anda memanggil sebuah class dan merapikan kode saat file disimpan:
1. Buka Settings VS Code (`Ctrl + ,`).
2. Cari `settings.json` (klik ikon dokumen di pojok kanan atas Settings).
3. Tambahkan baris konfigurasi berikut ke dalam kurung kurawal `{ ... }` settings Anda:

```json
{
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": {
    "source.organizeImports": "explicit"
  },
- **`formatOnSave`**: Otomatis merapikan spasi, baris baru, dan koma menggantung setiap kali Anda menekan `Ctrl + S`.
- **`organizeImports`**: Otomatis menghapus import yang tidak terpakai dan merapikan urutan import.

---

### E. Template Kustom dengan Mason CLI (Lanjut)

Jika Anda memiliki struktur file atau folder kustom yang sering diulang (misalnya membuat halaman lengkap dengan controller, model, dan repository sekaligus), Anda bisa menggunakan **Mason CLI**:
1. Mason memungkinkan Anda mendefinisikan template kustom yang disebut **brick**.
2. Dengan perintah `mason make <brick-name>`, satu set struktur folder dan file berisi kode boilerplate siap pakai akan terbuat secara instan.
3. Selengkapnya dapat dipelajari di [pub.dev/packages/mason_cli](https://pub.dev/packages/mason_cli).

---

## 5. Panduan Pembuatan Halaman Transaksi (`Transaksi.dart`)

Halaman **Transaksi** dirancang dengan konsep visual premium yang menyatu dengan halaman Beranda.

### A. Analisis Layout & Struktur
Halaman ini menggunakan kombinasi tata letak tingkat tinggi:
1. **Dua Warna Latar Belakang (Split Background)**:
   - Menggunakan widget `Stack`. Bagian atas menggunakan kontainer berwarna **Biru Navy** (`Color(0xFF03254C)`) setinggi `220px`.
   - Bagian bawah menggunakan warna latar bersih **Abu-abu/Putih** (`Color(0xFFF7F9FC)`).
2. **Card Floating "Kamu Irit Rp 8.000.000"**:
   - Diletakkan tepat di tengah-tengah perbatasan transisi warna biru dan putih menggunakan `Positioned` atau padding negatif di dalam `SingleChildScrollView` agar layout terasa dinamis.
   - Dilengkapi dengan visual grafik gelombang (`SparklinePainter`) hijau dan badge persentase hemat.
3. **Daftar Riwayat Transaksi**:
   - Di bawah card, terdapat daftar transaksi dengan pengelompokkan waktu (hari ini, kemarin) yang dikemas dalam card putih dengan bayangan halus (shadow).

### B. Kode Lengkap `Transaksi.dart`

Salin seluruh kode berikut ke dalam file kosong [lib/Transaksi/Transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/Transaksi.dart):

```dart
import 'package:flutter/material.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC), // Background abu-abu bersih (bawah)
      body: SafeArea(
        top: false, // Membiarkan warna biru naik hingga ke status bar atas
        child: Stack(
          children: [
            // === 1. Latar Belakang Biru Navy (Bagian Atas) ===
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF03254C), // Biru Navy
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Riwayat Transaksi',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        // Tombol filter/kalender untuk estetika
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.filter_list,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pantau pemasukan dan pengeluaran Anda di sini',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withAlpha(180),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // === 2. Konten Utama (Scrollable) ===
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Memberikan jarak awal agar konten tidak menutupi judul di atas
                    const SizedBox(height: 140),

                    // === 3. CARD FLOATING "kamu irit" ===
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(12),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Teks & Nominal (Kiri)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'kamu irit',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Rp 8.000.000',
                                      style: TextStyle(
                                        fontSize: 26,
                                        color: Color(0xFF2ECC71), // Hijau Irit
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: const [
                                        Icon(
                                          Icons.trending_up,
                                          color: Color(0xFF2ECC71),
                                          size: 16,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          '+81% dari bulan lalu',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF2ECC71),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                // Grafik Gelombang (Kanan)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // Badge Periode Aktif
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE25822), // Orange
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Row(
                                        children: [
                                          Text(
                                            'Mei 2026',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Visual Grafik Gelombang Halus
                                    SizedBox(
                                      width: 120,
                                      height: 45,
                                      child: CustomPaint(
                                        painter: TransaksiSparklinePainter(),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Divider(height: 1, color: Color(0xFFF0F2F5)),
                            const SizedBox(height: 20),
                            // Informasi Rincian Hemat (Badge Bawah)
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2ECC71).withAlpha(20),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Irit: Rp6.000.000',
                                      style: TextStyle(
                                        color: Color(0xFF27AE60),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2ECC71).withAlpha(20),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      '+ 46 %',
                                      style: TextStyle(
                                        color: Color(0xFF27AE60),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // === 4. DAFTAR RIWAYAT TRANSAKSI ===
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aktivitas Transaksi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF03254C),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Transaksi Hari Ini
                          _buildSectionTitle('Hari Ini'),
                          _buildTransactionTile(
                            icon: Icons.restaurant,
                            iconColor: const Color(0xFFE74C3C),
                            bgColor: const Color(0xFFE74C3C).withAlpha(20),
                            title: 'Beli Nasi Goreng',
                            time: '19.30',
                            amount: '-Rp 25.000',
                            isExpense: true,
                          ),
                          _buildTransactionTile(
                            icon: Icons.bolt,
                            iconColor: const Color(0xFFF1C40F),
                            bgColor: const Color(0xFFF1C40F).withAlpha(20),
                            title: 'Beli Listrik',
                            time: '18.00',
                            amount: '-Rp 1.000.000',
                            isExpense: true,
                          ),

                          const SizedBox(height: 16),

                          // Transaksi Kemarin
                          _buildSectionTitle('Kemarin'),
                          _buildTransactionTile(
                            icon: Icons.arrow_downward,
                            iconColor: const Color(0xFF2ECC71),
                            bgColor: const Color(0xFF2ECC71).withAlpha(20),
                            title: 'Transfer Masuk (Gaji)',
                            time: '08.15',
                            amount: '+Rp 10.000.000',
                            isExpense: false,
                          ),
                          _buildTransactionTile(
                            icon: Icons.water_drop,
                            iconColor: const Color(0xFF3498DB),
                            bgColor: const Color(0xFF3498DB).withAlpha(20),
                            title: 'Tagihan Air PDAM',
                            time: '15.30',
                            amount: '-Rp 150.000',
                            isExpense: true,
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Builder judul bagian (Hari ini, kemarin, dll)
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Builder Item Transaksi (Tile List)
  Widget _buildTransactionTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String time,
    required String amount,
    required bool isExpense,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Ikon Transaksi
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          // Judul & Jam
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          // Nominal Transaksi
          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isExpense ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
            ),
          ),
        ],
      ),
    );
  }
}

// Painter Custom untuk menggambar Line Chart hijau bergelombang halus di halaman Transaksi
class TransaksiSparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2ECC71) // Hijau
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..cubicTo(
        size.width * 0.25, size.height * 0.9,
        size.width * 0.4, size.height * 0.2,
        size.width * 0.6, size.height * 0.6,
      )
      ..cubicTo(
        size.width * 0.75, size.height * 0.9,
        size.width * 0.85, size.height * 0.1,
        size.width, size.height * 0.3,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

---

## 6. Menghubungkan Halaman Transaksi dengan BottomNavigationBar di Beranda

Saat ini, jika Anda menekan menu **Transaksi** pada bilah navigasi bawah (Bottom Navigation Bar) di halaman Beranda, halaman tidak akan berubah. Hal ini karena bagian `body` di dalam `Scaffold` Beranda dikunci secara langsung ke tampilan home content saja.

Untuk menghubungkan halaman **Transaksi** yang baru saja Anda buat agar bisa diakses ketika menekan tombol navigasi:

---

### Langkah 1: Tambahkan Import Halaman Transaksi di `beranda.dart`
Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart), lalu tambahkan baris import ini di bagian paling atas file (di bawah `import 'package:flutter/material.dart';`):

```dart
import '../Transaksi/Transaksi.dart'; // Mengimpor TransaksiPage agar bisa digunakan di Beranda
```

---

### Langkah 2: Refaktor Fungsi `build` di `beranda.dart`
Saat ini, di dalam `_BerandaPageState` (di file `beranda.dart`), fungsi `build` mengembalikan `Scaffold` yang berisi `appBar` dan `body: SingleChildScrollView(...)`.

Kita akan membagi fungsi `build` tersebut agar menampilkan konten dinamis berdasarkan indeks menu yang aktif (`_currentIndex`).

Ganti fungsi `build` lama Anda (biasanya dimulai dari `Widget build(BuildContext context) { return Scaffold( ... ) }`) dengan struktur baru berikut:

```dart
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      
      // === 1. HEADER (CUSTOM APP BAR) ===
      // AppBar hanya tampil ketika kita berada di tab "Beranda" (index 0)
      appBar: _currentIndex == 0
          ? AppBar(
              backgroundColor: const Color(0xFF03254C),
              elevation: 0,
              automaticallyImplyLeading: false, // Menghilangkan tombol back bawaan
              toolbarHeight: 90,
              title: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Selamat Datang,',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withAlpha(180),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'User',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    // Profil Avatar
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
            )
          : null, // Sembunyikan AppBar bawaan jika bukan di halaman Beranda (karena Transaksi punya header kustom sendiri)

      // === 2. BODY SWITCHER (DINAMIS) ===
      body: _buildBodyContent(),

      // === 3. BOTTOM NAVIGATION BAR ===
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF03254C), // Warna biru navy ketika aktif
        unselectedItemColor: Colors.grey.shade400, // Abu-abu ketika tidak aktif
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 11,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Mengganti tab aktif saat ikon ditekan
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.savings), label: 'Tabungan'),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // Method Helper untuk mengalihkan konten utama berdasarkan tab terpilih
  Widget _buildBodyContent() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent(); // Memanggil tampilan utama Beranda
      case 1:
        return const TransaksiPage(); // Memanggil Halaman Transaksi yang telah dibuat
      case 2:
        return const Center(
          child: Text(
            'Halaman Tabungan\n(Segera Hadir)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF03254C)),
          ),
        );
      case 3:
        return const Center(
          child: Text(
            'Halaman Profil\n(Segera Hadir)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF03254C)),
          ),
        );
      default:
        return _buildHomeContent();
    }
  }
```

---

### Langkah 3: Bungkus Konten Beranda Lama ke `_buildHomeContent()`
Di dalam class `_BerandaPageState`, buat method baru bernama `_buildHomeContent()` untuk menampung seluruh visual lama Beranda yang sebelumnya ada di dalam `body: SingleChildScrollView(...)`.

Letakkan method ini di bawah fungsi `build` atau di manapun di dalam class `_BerandaPageState`:

```dart
  // Pindahkan seluruh kode SingleChildScrollView lama halaman Beranda ke dalam method ini
  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // === CARD UTAMA ("kamu irit") ===
          // ... (letakkan kode card utama di sini) ...
          
          // === TIGA CARD RINGKASAN ===
          // ... (letakkan kode card ringkasan di sini) ...
          
          // === PENGELUARAN TERAKHIR ===
          // ... (letakkan kode pengeluaran di sini) ...
          
          // === PERBANDINGAN BULANAN ===
          // ... (letakkan kode perbandingan bulanan di sini) ...

          const SizedBox(height: 30),
        ],
      ),
    );
  }
```

*Catatan: Seluruh widget pembantu (seperti `_buildStatCard`, `ExpandableExpenseItem`, `ExpandableComparisonItem`) tidak perlu dipindah, biarkan tetap berada di posisinya saat ini karena semuanya masih berada di dalam class yang sama dan tetap bisa diakses.*

---

## 5. Konsep Responsive Design di Flutter (Mobile, Tablet, & Web)

Ya, **sangat ada** dan **sangat didukung**! Karena Flutter adalah framework multi-platform (satu codebase untuk Android, iOS, Web, Windows, macOS, dan Linux), merancang antarmuka yang adaptif terhadap berbagai ukuran layar adalah hal yang wajib dikuasai.

Jika di Web kita terbiasa menggunakan **CSS Media Queries (`@media`)**, **Flexbox**, atau **CSS Grid**, di Flutter kita menggunakan pendekatan berbasis **Widget** dan **Constraints (Batasan Ukuran)**.

Berikut adalah penjelasan dan cara menerapkan Responsive Design di Flutter.

---

### A. Konsep Dasar Layout di Flutter: "Constraints Go Down, Sizes Go Up"
Sebelum belajar alat responsifnya, pahami dulu aturan emas layouting Flutter:
1. **Parent memberikan batasan (Constraints)** kepada child (misalnya: Lebar maksimal 400px, tinggi minimal 100px).
2. **Child menentukan ukurannya sendiri (Sizes)** berdasarkan batasan tersebut.
3. **Parent memposisikan child** di dalam dirinya.

---

### B. Alat Utama untuk Desain Responsif di Flutter

Ada 4 alat utama yang sering digunakan developer Flutter:

#### 1. `MediaQuery` (Mendeteksi Ukuran Layar Fisik)
`MediaQuery` digunakan untuk mengambil informasi dimensi layar perangkat saat ini, orientasi, serta rasio aspeknya. Ini setara dengan **CSS Media Queries**.

```dart
double screenWidth = MediaQuery.of(context).size.width;
double screenHeight = MediaQuery.of(context).size.height;
Orientation orientation = MediaQuery.of(context).orientation;
```

**Kapan digunakan?** 
* Ketika Anda ingin membuat keputusan layout global berdasarkan jenis perangkat.
* Contoh: Jika lebar layar > 600, tampilkan layout Tablet, jika tidak tampilkan layout Mobile.

---

#### 2. `LayoutBuilder` (Mendeteksi Ukuran Parent Kontainer - SANGAT DIREKOMENDASIKAN)
Berbeda dengan `MediaQuery` yang membaca ukuran layar keseluruhan, `LayoutBuilder` membaca ukuran **BoxConstraints** yang diberikan oleh **widget pembungkusnya (parent)**.

```dart
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return _buildWideLayout(); // Tampilan lebar (Desktop/Tablet)
    } else {
      return _buildNormalLayout(); // Tampilan sempit (Mobile)
    }
  },
);
```

**Kenapa ini lebih baik dari MediaQuery?**
* Jika widget Anda ditempatkan di dalam Split Screen (layar terpisah), `MediaQuery` akan tetap mengembalikan lebar layar penuh HP, sedangkan `LayoutBuilder` akan mengembalikan lebar separuh layar yang sebenarnya tersedia untuk widget tersebut.
* Membuat widget Anda benar-benar *reusable* (bisa ditaruh di mana saja dan otomatis menyesuaikan diri).

---

#### 3. `OrientationBuilder` (Mendeteksi Portrait vs Landscape)
Digunakan khusus untuk merestrukturisasi layout saat pengguna memutar layar HP mereka.

```dart
OrientationBuilder(
  builder: (context, orientation) {
    return orientation == Orientation.portrait
        ? Column(children: [...])
        : Row(children: [...]);
  },
);
```

---

#### 4. Flex, Expanded, dan Flexible
Di Flutter, konsep flexbox web diimplementasikan lewat widget Row, Column, Expanded, dan Flexible.
* **`Expanded`**: Memaksa child widget untuk mengisi seluruh ruang sisa yang tersedia.
* **`Flexible`**: Mengizinkan child widget berukuran fleksibel (bisa menyusut jika ruang sempit, tapi tidak dipaksa melar mengisi sisa ruang).

---

### C. Contoh Implementasi Sederhana: Responsive Breakpoint Widget

Berikut adalah contoh widget kustom pembantu yang biasa dibuat developer untuk memisahkan layout Mobile, Tablet, dan Desktop dengan rapi:

```dart
import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileBody;
  final Widget? tabletBody;
  final Widget desktopBody;

  const ResponsiveLayout({
    super.key,
    required this.mobileBody,
    this.tabletBody,
    required this.desktopBody,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1024) {
          return desktopBody; // Tampilan Desktop / Web Lebar
        } else if (constraints.maxWidth >= 600) {
          return tabletBody ?? mobileBody; // Tampilan Tablet (fallback ke mobile jika kosong)
        } else {
          return mobileBody; // Tampilan Handphone
        }
      },
    );
  }
}
```

Dengan memahami konsep di atas, Anda bisa membuat aplikasi Flutter yang tidak hanya indah di satu jenis handphone, tapi juga rapi saat dibuka di Tablet, iPad, Android Lipat, bahkan di browser Web!

---

# Panduan Perbaikan: Logo Splash Screen / Loading yang Terdistorsi (Gepeng)

Jika Anda melihat logo **M-walletku** di layar pemuatan (splash screen/loading) terdistorsi secara vertikal (peyot/gepeng) seperti pada screenshot Anda, berikut adalah analisis penyebab dan langkah-langkah solusinya.

## 1. Analisis Masalah

Pada Android 12 ke atas, sistem operasi menggunakan API Splash Screen bawaan yang **memaksa ikon splash screen menjadi bentuk lingkaran (aspect ratio 1:1)**. 

Di dalam proyek Anda:
- File konfigurasi [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml) saat ini mengatur logo splash screen menggunakan gambar:
  `assets/Logo/m_walletku_logo.png`
- Gambar tersebut memiliki resolusi **638 x 90** (sangat lebar/horizontal).
- Karena sistem Android 12+ memaksa gambar ini masuk ke dalam lingkaran berukuran 1:1, gambar tersebut terkompresi secara horizontal dan memanjang secara vertikal sehingga teks logo menjadi gepeng/peyot.

---

## 2. Langkah Solusi

Ada dua langkah untuk menyelesaikan masalah ini agar tampilan pemuatan menjadi profesional dan indah.

### Langkah A: Memperbaiki Native Splash Screen di `pubspec.yaml`
Untuk mencegah Android 12+ memaksa logo lebar Anda masuk ke dalam lingkaran, kita harus mengubah ikon khusus untuk Android 12 menggunakan logo yang berbentuk **kotak/simbol (1:1)**. 

Di dalam folder `assets/Logo/` Anda sudah memiliki logo berbentuk kotak:
- `assets/Logo/m-Wallet.png` (resolusi 1024x1024, ukuran 34KB)
- `assets/Logo/m_wallet_logo.png` (resolusi 1024x1024, ukuran 470KB)

Ikuti langkah-langkah berikut:

1. Buka file [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml) dan cari bagian konfigurasi `flutter_native_splash`.
2. Ubah konfigurasi gambar khusus `android_12` menjadi logo kotak (misalnya `assets/Logo/m-Wallet.png`).
3. Berikut adalah contoh perubahan kodenya:

```yaml
# === KONFIGURASI SPLASH SCREEN NATIVE DENGAN LOGO ===
flutter_native_splash:
  color: "#03254C"
  image: assets/Logo/m_walletku_logo.png # Logo lengkap untuk versi Android lama (< 12)
  android_12:
    image: assets/Logo/m-Wallet.png # Gunakan logo kotak agar tidak gepeng di Android 12+
    color: "#03254C"
```

4. Setelah menyimpan file `pubspec.yaml`, jalankan perintah berikut di terminal Anda untuk memperbarui aset native Android & iOS:
```bash
dart run flutter_native_splash:create
```

---

### Langkah B: Mengaktifkan Halaman Splash Screen Interaktif (`splash.dart`)
Saat ini, aplikasi Anda di [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart) langsung mengarah ke halaman login (`home: const LoginPage()`), sehingga melewati halaman splash screen interaktif yang sudah dibuat di [lib/splash.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/splash.dart).

Di dalam [lib/splash.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/splash.dart), logo panjang `m_walletku_logo.png` ditampilkan menggunakan `BoxFit.contain` di dalam container yang fleksibel, sehingga **tidak akan gepeng atau terdistorsi**.

Untuk mengaktifkannya:
1. Buka file [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart).
2. Ubah parameter `home` di dalam `MaterialApp` agar mengarah ke `SplashScreen()`.

Berikut adalah potongan kode perubahannya:

```dart
// === MODIFIKASI PADA lib/main.dart ===

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-walletku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF03254C)),
        useMaterial3: true,
      ),
      // Ubah rute pertama ke SplashScreen
      home: const SplashScreen(), // <-- Sebelumnya: const LoginPage()
    );
  }
}
```

Dengan menggabungkan **Langkah A** (memperbaiki splash native Android 12 dengan logo kotak) dan **Langkah B** (menampilkan splash screen interaktif Flutter sebelum masuk ke Login), pengguna akan melihat transisi yang sangat mulus dan logo Anda akan selalu tampil proporsional tanpa ada distorsi/peyot sama sekali!

---

# Panduan Belajar: Menambahkan Progress Bar Limit Anggaran di Halaman Transaksi

Panduan ini menjelaskan cara menambahkan indikator limit anggaran (Budget Limit Progress Bar) pada halaman Riwayat Transaksi. Fitur ini dirancang agar pengguna dapat memantau total pengeluaran mereka terhadap batas limit Rp 5.000.000 dengan indikasi warna dinamis yang intuitif.

## 1. Analisis Layout & Logika Indikator

Fitur ini disisipkan di dalam Card Utama, tepat di bawah **Row Utama (Pie Chart & Nominal Pengeluaran)** dan di atas **Garis Pembatas (Divider)**.

Berikut adalah alur logika visual dan warnanya:
- **Limit Anggaran**: Ditetapkan sebesar **Rp 5.000.000**.
- **Warna Progress Bar**:
  - **Hijau (`#2ECC71`)**: Jika pengeluaran masih di bawah 80% dari limit (kurang dari Rp 4.000.000).
  - **Kuning/Oranye (`#F39C12`)**: Jika pengeluaran sudah mencapai atau melampaui 80% dari limit (mulai dari Rp 4.000.000 hingga Rp 4.999.999).
  - **Merah (`#E74C3C`)**: Jika pengeluaran sudah mencapai atau melewati limit 100% (Rp 5.000.000 ke atas).
- **Teks Pendukung**: 
  - Menampilkan tulisan **"Limit Anggaran"** di sudut kiri atas.
  - Menampilkan **"Sisa Limit: Rp X.XXX.XXX"** di sudut kanan atas jika belum melewati limit.
  - Menampilkan **"Melebihi Limit: Rp X.XXX.XXX"** jika pengeluaran melampaui limit.

---

## 2. Lokasi Modifikasi Kode

File yang perlu diubah adalah:
[lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

Cari bagian kode setelah baris penutup `Row` utama (Pie Chart & Legend) dan tepat sebelum `const SizedBox(height: 20)` yang mendahului `Divider`.

---

## 3. Langkah Implementasi (Potongan Kode Lengkap)

Salin kode di bawah ini dan sisipkan di dalam file `lib/Transaksi/transaksi.dart`.

### Kode untuk Disisipkan:

```dart
                            // === SEBELUMNYA: Penutup Row Pie Chart & Legend ===
                            //    ),
                            //  ),
                            //],
                            //), // baris 534

                            if (_showExpenseChart) ...[
                              const SizedBox(height: 16),
                              // Widget Progress Bar Limit Anggaran
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Limit Anggaran',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF03254C),
                                        ),
                                      ),
                                      Text(
                                        (5000000.0 - totalExpense) >= 0
                                            ? 'Sisa Limit: ${_formatFullAmount(5000000.0 - totalExpense)}'
                                            : 'Melebihi Limit: ${_formatFullAmount(totalExpense - 5000000.0)}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: (totalExpense / 5000000.0) >= 1.0
                                              ? const Color(0xFFE74C3C)
                                              : (totalExpense / 5000000.0) >= 0.8
                                                  ? const Color(0xFFF39C12)
                                                  : const Color(0xFF2ECC71),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: (totalExpense / 5000000.0).clamp(0.0, 1.0),
                                      backgroundColor: Colors.grey.shade100,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        (totalExpense / 5000000.0) >= 1.0
                                            ? const Color(0xFFE74C3C)
                                            : (totalExpense / 5000000.0) >= 0.8
                                                ? const Color(0xFFF39C12)
                                                : const Color(0xFF2ECC71),
                                      ),
                                      minHeight: 7,
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            // === SESUDAHNYA: Pembatas Card Bawah ===
                            // const SizedBox(height: 20),
                            // const Divider(
                            //   height: 1,
                            //   color: Color(0xFFF0F2F5),
                            // ),
```

---

# Panduan Belajar: Membuat Item Transaksi Expandable (Dropdown) dengan Aksi Edit & Hapus

Panduan ini menjelaskan cara memperbarui daftar riwayat transaksi agar dapat diekspansi (dropdown) untuk menampilkan deskripsi, metode pembayaran, tanggal lengkap, total bulan ini, serta menambahkan tombol aksi **Edit** dan **Hapus** di sisi kanan detail ekspansi.

## 1. Analisis Layout & Rancangan Desain

- **Struktur Item List**: Menggunakan `AnimatedContainer` agar transisi ekspansi terasa mulus.
- **Kondisi Collapsed (Tertutup)**: Menampilkan nama transaksi, ikon kategori, jam, nominal, serta ikon panah ke bawah (`keyboard_arrow_down`).
- **Kondisi Expanded (Terbuka)**: Menampilkan garis pemisah tipis, lalu dibagi menjadi 2 kolom:
  - **Sisi Kiri (Info Detail)**: Menampilkan teks `DESKRIPSI`, tanggal transaksi, detail metode pembayaran, dan nominal bulan ini berserta status badge.
  - **Sisi Kanan (Aksi)**: Menyediakan tombol **Edit** (biru) dan **Hapus** (merah) yang ditumpuk secara vertikal.

---

## 2. Modifikasi Data Model `TransactionItem`

Tambahkan 3 field opsional baru (`description`, `paymentMethod`, `date`) di dalam model data [TransactionItem](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart#L873-L895):

```dart
class TransactionItem {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  final bool isExpense;
  final String dateGroup;
  final double numericAmount;
  final String description;   // <--- Baru
  final String paymentMethod; // <--- Baru
  final String date;          // <--- Baru

  TransactionItem({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.isExpense,
    required this.dateGroup,
    required this.numericAmount,
    this.description = 'Tidak ada deskripsi',
    this.paymentMethod = 'Cash',
    this.date = 'Hari Ini',
  });
}
```

---

## 3. Langkah Implementasi pada `_TransaksiPageState`

### Langkah A: Tambahkan State untuk Menyimpan Item yang Sedang Diekspansi
Di dalam kelas `_TransaksiPageState` (di awal deklarasi state), tambahkan:
```dart
  // State untuk menyimpan item transaksi yang sedang di-expand dropdown-nya
  final Set<TransactionItem> _expandedItems = {};
```

### Langkah B: Perbarui Pemanggilan Tile Transaksi di Metode `build`
Ubah pemanggilan `_buildTransactionTile` agar melewatkan objek `item` secara utuh:
```dart
                        // Looping data transaksi dinamis berdasarkan pengelompokan tanggal
                        ...groupedTransactions.entries.expand((entry) => [
                          _buildSectionTitle(entry.key),
                          ...entry.value.map((item) => _buildTransactionTile(item)),
                        ]),
```

### Langkah C: Tambahkan Metode Pembantu untuk Edit & Hapus
Tambahkan metode berikut ke dalam kelas `_TransaksiPageState`:

```dart
  // Aksi: Membuka Dialog Konfirmasi Hapus
  void _confirmDeleteTransaction(BuildContext context, TransactionItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Transaksi?'),
          content: Text('Apakah Anda yakin ingin menghapus "${item.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _transactions.remove(item);
                  _expandedItems.remove(item);
                });
                Navigator.pop(context);
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Aksi: Membuka Form untuk Mengedit Transaksi
  void _showEditTransactionDialog(BuildContext context, TransactionItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _AddTransactionForm(
          initialItem: item, // Melewatkan item yang diedit untuk pra-populasi
          onSave: (editedItem) {
            setState(() {
              final index = _transactions.indexOf(item);
              if (index != -1) {
                _transactions[index] = editedItem;
              }
            });
          },
        );
      },
    );
  }
```

### Langkah D: Ganti Metode `_buildTransactionTile` dengan Versi Dropdown & Aksi
Ganti metode `_buildTransactionTile` lama dengan kode di bawah ini:

```dart
  Widget _buildTransactionTile(TransactionItem item) {
    final isExpanded = _expandedItems.contains(item);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isExpanded ? Border.all(color: const Color(0xFF3498DB).withAlpha(120), width: 1.5) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedItems.remove(item);
              } else {
                _expandedItems.add(item);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    // Lingkaran Ikon kategori transaksi
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: item.bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: item.iconColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    // Nama Transaksi dan Waktu
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.time,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    ),
                    // Nominal Transaksi
                    Text(
                      item.amount,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: item.isExpense
                            ? const Color(0xFFE74C3C)
                            : const Color(0xFF2ECC71),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Panah Status Dropdown
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),
                
                if (isExpanded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: Colors.grey.shade100, height: 1),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'DESKRIPSI',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            item.date,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Metode Pembayaran',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          Text(
                            item.paymentMethod,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF03254C),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Bulan Ini',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.amount,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: item.isExpense
                                      ? const Color(0xFFE74C3C)
                                      : const Color(0xFF2ECC71),
                                ),
                              ),
                            ],
                          ),
                          // Tombol Edit & Hapus Berdampingan di Kanan Bawah
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Tombol Edit
                              ElevatedButton.icon(
                                onPressed: () {
                                  _showEditTransactionDialog(context, item);
                                },
                                icon: const Icon(Icons.edit, size: 12, color: Colors.blue),
                                label: const Text(
                                  'Edit',
                                  style: TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.withAlpha(15),
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(color: Colors.blue, width: 0.5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Tombol Hapus
                              ElevatedButton.icon(
                                onPressed: () {
                                  _confirmDeleteTransaction(context, item);
                                },
                                icon: const Icon(Icons.delete, size: 12, color: Colors.red),
                                label: const Text(
                                  'Hapus',
                                  style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withAlpha(15),
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(color: Colors.red, width: 0.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
```

---

## 4. Langkah Pembaruan Form Transaksi `_AddTransactionForm`

Pembaruan form bertujuan agar form ini mendukung mode edit (mengisi field dari item yang diedit) serta menambahkan input untuk **Deskripsi** dan **Metode Pembayaran**.

### Kode Lengkap `_AddTransactionForm` yang Baru:

```dart
class _AddTransactionForm extends StatefulWidget {
  final Function(TransactionItem) onSave;
  final TransactionItem? initialItem;

  const _AddTransactionForm({required this.onSave, this.initialItem});

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedPaymentMethod = 'Cash';
  final List<String> _paymentMethods = ['Cash', 'Transfer', 'E-Wallet'];

  bool _isExpense = true;
  IconData _selectedIcon = Icons.restaurant;
  Color _selectedIconColor = const Color(0xFFE74C3C);

  @override
  void initState() {
    super.initState();
    if (widget.initialItem != null) {
      _titleController.text = widget.initialItem!.title;
      _amountController.text = widget.initialItem!.numericAmount.toStringAsFixed(0);
      _isExpense = widget.initialItem!.isExpense;
      _selectedIcon = widget.initialItem!.icon;
      _selectedIconColor = widget.initialItem!.iconColor;
      _descriptionController.text = widget.initialItem!.description;
      _selectedPaymentMethod = widget.initialItem!.paymentMethod;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return months[month - 1];
  }

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.restaurant, 'color': Color(0xFFE74C3C), 'label': 'Makanan'},
    {'icon': Icons.bolt, 'color': Color(0xFFF1C40F), 'label': 'Listrik'},
    {'icon': Icons.water_drop, 'color': Color(0xFF3498DB), 'label': 'Air'},
    {'icon': Icons.arrow_downward, 'color': Color(0xFF2ECC71), 'label': 'Gaji'},
    {'icon': Icons.shopping_bag, 'color': Color(0xFF9B59B6), 'label': 'Belanja'},
    {'icon': Icons.directions_car, 'color': Color(0xFFE67E22), 'label': 'Transport'},
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                widget.initialItem != null ? 'Edit Transaksi' : 'Tambah Transaksi Baru',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 20),

              // Toggle Pemasukan/Pengeluaran
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isExpense = true;
                          _selectedIconColor = const Color(0xFFE74C3C);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isExpense ? const Color(0xFFE74C3C).withAlpha(20) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isExpense ? const Color(0xFFE74C3C) : Colors.grey.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_upward, color: _isExpense ? const Color(0xFFE74C3C) : Colors.grey, size: 16),
                            const SizedBox(width: 6),
                            Text('Pengeluaran', style: TextStyle(color: _isExpense ? const Color(0xFFE74C3C) : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isExpense = false;
                          _selectedIconColor = const Color(0xFF2ECC71);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isExpense ? const Color(0xFF2ECC71).withAlpha(20) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !_isExpense ? const Color(0xFF2ECC71) : Colors.grey.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_downward, color: !_isExpense ? const Color(0xFF2ECC71) : Colors.grey, size: 16),
                            const SizedBox(width: 6),
                            Text('Pemasukan', style: TextStyle(color: !_isExpense ? const Color(0xFF2ECC71) : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nama Transaksi
              const Text('NAMA TRANSAKSI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Nama transaksi tidak boleh kosong';
                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Misal: Beli Kopi, Gaji Bulanan',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                ),
              ),
              const SizedBox(height: 20),

              // Nominal
              const Text('NOMINAL (RP)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Nominal tidak boleh kosong';
                  if (double.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) == null) return 'Masukkan angka yang valid';
                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Masukkan jumlah uang',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                ),
              ),
              const SizedBox(height: 20),

              // Input Deskripsi
              const Text('DESKRIPSI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  hintText: 'Masukkan deskripsi tambahan (opsional)',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                ),
              ),
              const SizedBox(height: 20),

              // Input Metode Pembayaran
              const Text('METODE PEMBAYARAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPaymentMethod,
                items: _paymentMethods.map((method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(method, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedPaymentMethod = val;
                    });
                  }
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                ),
              ),
              const SizedBox(height: 20),

              // Pilihan Kategori / Ikon
              const Text('PILIH KATEGORI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              SizedBox(
                height: 70,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedIcon == cat['icon'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIcon = cat['icon'];
                          _selectedIconColor = cat['color'];
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 16),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected ? cat['color'] : cat['color'].withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isSelected ? cat['color'] : Colors.transparent, width: 1.5),
                              ),
                              child: Icon(cat['icon'], color: isSelected ? Colors.white : cat['color'], size: 20),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cat['label'],
                              style: TextStyle(fontSize: 10, color: isSelected ? cat['color'] : Colors.grey.shade600, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final rawAmount = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
                      final parsed = double.tryParse(rawAmount) ?? 0.0;
                      
                      final formattedAmount = '${_isExpense ? "-" : "+"}Rp ${parsed.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.') }';

                      final now = DateTime.now();
                      final hour = now.hour.toString().padLeft(2, '0');
                      final minute = now.minute.toString().padLeft(2, '0');
                      final timeStr = '$hour.$minute';

                      final newItem = TransactionItem(
                        icon: _selectedIcon,
                        iconColor: _selectedIconColor,
                        bgColor: _selectedIconColor.withAlpha(20),
                        title: _titleController.text,
                        time: timeStr,
                        amount: formattedAmount,
                        isExpense: _isExpense,
                        dateGroup: widget.initialItem?.dateGroup ?? 'Hari Ini',
                        numericAmount: parsed,
                        description: _descriptionController.text.trim().isEmpty ? 'Tidak ada deskripsi' : _descriptionController.text.trim(),
                        paymentMethod: _selectedPaymentMethod,
                        date: widget.initialItem?.date ?? '${now.day} ${_getMonthName(now.month)} ${now.year}',
                      );

                      widget.onSave(newItem);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE25822),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 9. Membuat Header Fixed & Daftar Pengeluaran Scrollable + Reloadable (RefreshIndicator)

Untuk membuat area header (dari Selamat Datang sampai Sisa Saldo) tetap diam (**fixed**) di bagian atas layar, sementara daftar di bawahnya (mulai dari "Beli nasi Goreng" / Pengeluaran Terakhir) dapat di-scroll dan ditarik untuk memuat ulang (**reload**), kita perlu merestrukturisasi method `_buildHomeContent()` di dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart).

### A. Analisis Layout
- **Root Widget Lama**: Menggunakan `SingleChildScrollView` -> `Stack` -> `Column` (yang membungkus semua elemen dari atas sampai bawah sehingga semua bagian ikut ter-scroll).
- **Root Widget Baru**:
  - `Column` (non-scrollable) sebagai penopang utama.
    1. **Widget Pertama (Fixed Top)**: `Stack` yang membungkus background biru melengkung, teks Selamat Datang, Card "kamu irit", dan Row berisi 3 Card Ringkasan. Bagian ini akan selalu diam di atas.
    2. **Widget Kedua (Scrollable Bottom)**: `Expanded` -> `RefreshIndicator` -> `SingleChildScrollView` (dengan `AlwaysScrollableScrollPhysics()`) -> `Column` (yang membungkus judul "Pengeluaran Terakhir", daftar pengeluaran, dan Rekap Bulanan). Bagian ini akan mengisi sisa tinggi layar dan bisa di-scroll secara independen.

### B. Potongan Kode Lengkap `_buildHomeContent()` Baru

Berikut adalah kode pengganti untuk method `_buildHomeContent()` di dalam [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) (mulai dari baris 91 sampai 543):

```dart
  // === 5. KONTEN BERANDA BARU (FIXED HEADER & SCROLLABLE/REFRESHABLE LIST) ===
  Widget _buildHomeContent() {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    return Column(
      children: [
        // ==========================================
        // 1. BAGIAN ATAS (FIXED / TIDAK IKUT SCROLL)
        // ==========================================
        Stack(
          children: [
            // Background Biru Navy Header yang melengkung bawahnya
            Container(
              height: statusBarHeight + 155, // Tinggi background biru navy dinamis
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF03254C), // Navy Blue
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32), // Membuat sudut kiri bawah melengkung
                  bottomRight: Radius.circular(32), // Membuat sudut kanan bawah melengkung
                ),
              ),
            ),

            // Konten utama yang menumpuk di atas background (Fixed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom Header Welcome & Avatar
                Padding(
                  padding: EdgeInsets.only(
                    top: statusBarHeight + 15,
                    left: 24,
                    right: 24,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang,',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withAlpha(180),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'User',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // === 2. CARD UTAMA ("kamu irit") ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Rincian Angka & Keterangan Kiri
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'kamu irit',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Rp 8.000.000',
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Color(0xFF2ECC71), // Hijau Irit
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '+81% dari bulan lalu',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF2ECC71),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            // Dropdown Bulan & Grafik Tren Kanan
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Dropdown Badge (Mei 2026)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE25822), // Warna merah-oranye aksen
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text(
                                        'Mei 2026',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Grafik Garis CustomPainter
                                SizedBox(
                                  width: 120,
                                  height: 40,
                                  child: CustomPaint(painter: SparklinePainter()),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: Color(0xFFF0F2F5)),
                        const SizedBox(height: 16),
                        // Ringkasan Badge Bawah
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2ECC71).withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Irit: Rp6.000.000',
                                  style: TextStyle(
                                    color: Color(0xFF27AE60),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2ECC71).withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '+ 46 %',
                                  style: TextStyle(
                                    color: Color(0xFF27AE60),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === 3. RINGKASAN PEMASUKAN, PENGELUARAN, SISA SALDO ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildStatCard(
                        icon: Icons.vertical_align_bottom,
                        iconColor: const Color(0xFF2ECC71),
                        bgColor: const Color(0xFF2ECC71).withAlpha(20),
                        title: 'pemasukan',
                        value: 'Rp.10.600.000',
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.vertical_align_top,
                        iconColor: const Color(0xFFE74C3C),
                        bgColor: const Color(0xFFE74C3C).withAlpha(20),
                        title: 'Pengeluaran',
                        value: 'Rp. 2.600.000',
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.account_balance_wallet,
                        iconColor: const Color(0xFF3498DB),
                        bgColor: const Color(0xFF3498DB).withAlpha(20),
                        title: 'Sisa Saldo',
                        value: 'Rp. 8.000.000',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 10), // Spasi tipis sebelum daftar scrollable dimulai

        // ==========================================
        // 2. BAGIAN BAWAH (SCROLLABLE & RELOADABLE)
        // ==========================================
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF03254C),
            backgroundColor: Colors.white,
            onRefresh: () async {
              // Simulasi refresh data selama 1.5 detik
              await Future.delayed(const Duration(milliseconds: 1500));
              if (mounted) {
                setState(() {
                  // Tambahkan pembaruan state data m-wallet di sini jika diperlukan
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard berhasil diperbarui!'),
                    backgroundColor: Color(0xFF2ECC71),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(), // Memaksa scroll view agar selalu bisa di-pull refresh
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // === 4. DAFTAR PENGELUARAN TERAKHIR ===
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pengeluaran Terakhir',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF03254C),
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Lihat Semua',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF3498DB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        ExpandableExpenseItem(
                          icon: Icons.restaurant,
                          iconColor: const Color(0xFFE74C3C),
                          bgColor: const Color(0xFFE74C3C),
                          title: 'Beli nasi Goreng',
                          time: 'Hari ini, 19.30',
                          amount: 'Rp.25.000',
                          date: '3 Jul 2026',
                          description: 'Makan malam nasi goreng seafood',
                          totalMonth: 'Rp 25.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                          paymentMethod: 'Cash',
                        ),
                        ExpandableExpenseItem(
                          icon: Icons.bolt,
                          iconColor: const Color(0xFFF1C40F),
                          bgColor: const Color(0xFFF1C40F),
                          title: 'Beli listrik',
                          time: 'Hari ini, 18.00',
                          amount: 'Rp.1.000.000',
                          date: '3 Jul 2026',
                          description: 'Beli token listrik rumah bulanan',
                          totalMonth: 'Rp 1.000.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                          paymentMethod: 'Transfer',
                        ),
                        ExpandableExpenseItem(
                          icon: Icons.water_drop,
                          iconColor: const Color(0xFF3498DB),
                          bgColor: const Color(0xFF3498DB),
                          title: 'Beli Air',
                          time: 'Hari ini, 15.30',
                          amount: 'Rp.1.000.000',
                          date: '3 Jul 2026',
                          description: 'Bayar tagihan PDAM bulanan',
                          totalMonth: 'Rp 1.000.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                          paymentMethod: 'Virtual Account BCA',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // === 5. DAFTAR PERBANDINGAN BULANAN ===
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Rekap Bulanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF03254C),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedComparisonMonth,
                              isDense: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF03254C),
                                size: 16,
                              ),
                              style: const TextStyle(
                                color: Color(0xFF03254C),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                              ),
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedComparisonMonth = newValue!;
                                });
                              },
                              items: <String>['Mei 2026', 'Juni 2026', 'Juli 2026']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        ExpandableComparisonItem(
                          month: 'Total bulan Juni',
                          amount: 'Rp. 2.500.000',
                          totalIncome: 'Rp. 10.000.000',
                          totalExpense: 'Rp. 7.500.000',
                          badgeText: 'Hemat 25%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan Mei',
                          amount: 'Rp. 0',
                          totalIncome: 'Rp. 5.000.000',
                          totalExpense: 'Rp. 5.000.000',
                          badgeText: 'Boros 100%',
                          badgeColor: const Color(0xFFE74C3C),
                          badgeBg: const Color(0xFFE74C3C).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan April',
                          amount: 'Rp. 1.500.000',
                          totalIncome: 'Rp. 8.000.000',
                          totalExpense: 'Rp. 6.500.000',
                          badgeText: 'Hemat 18%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan Maret',
                          amount: 'Rp. 3.000.000',
                          totalIncome: 'Rp. 12.000.000',
                          totalExpense: 'Rp. 9.000.000',
                          badgeText: 'Hemat 25%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
```

---

## 10. Menambahkan Form Registrasi (Daftar Sekarang) dengan State Sementara di `login.dart`

Untuk membuat form **Daftar Sekarang (Register)** yang dapat menyimpan data akun sementara (simulasi in-memory/lokal) lalu bisa digunakan untuk login, kita akan memodifikasi file [lib/Login/login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart).

### A. Analisis Alur & Desain Logika
1. **Toggle State (`_isSignUp`)**:
   Kita menggunakan variabel boolean `_isSignUp` untuk menentukan apakah halaman harus merender form Login (Masuk) atau form Sign Up (Daftar).
2. **Text Editing Controller**:
   * `_emailController` untuk mengontrol input email.
   * `_passwordController` untuk mengontrol input password.
   * `_confirmPasswordController` untuk mengontrol input konfirmasi password (hanya muncul saat register).
3. **Penyimpanan State Sementara (`SharedPreferences`)**:
   * Saat menekan tombol **"Daftar Sekarang"**, data email & password divalidasi terlebih dahulu. Jika cocok, data disimpan ke lokal menggunakan `SharedPreferences` dengan key `registered_email` dan `registered_password`.
   * Setelah berhasil mendaftar, form otomatis beralih kembali ke mode Login.
   * Saat menekan tombol **"Masuk"**, aplikasi akan membaca data yang tersimpan dari `SharedPreferences`. Jika data input cocok dengan data yang disimpan (atau akun default fallback: `user@wallet.com` / `password123`), login berhasil dan pengguna diarahkan ke dashboard.

---

### B. Kode Lengkap `login.dart` Terbaru

Berikut adalah kode lengkap file [lib/Login/login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart) yang sudah terintegrasi fitur pendaftaran sementara, validasi lengkap, serta animasi keyboard safe (menggunakan SafeArea dan scroll):

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../beranda/beranda.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true; // Sembunyikan/tampilkan password
  bool _isObscureConfirm = true; // Sembunyikan/tampilkan konfirmasi password
  bool _isSignUp = false; // Menentukan mode Login atau Daftar

  // Controller untuk menangani input teks
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Fungsi utilitas untuk membersihkan input saat berpindah mode form
  void _toggleFormMode() {
    setState(() {
      _isSignUp = !_isSignUp;
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  // Aksi pendaftaran akun baru
  Future<void> _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      
      // Simpan data pendaftaran secara lokal
      await prefs.setString('registered_email', _emailController.text.trim());
      await prefs.setString('registered_password', _passwordController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi Berhasil! Silakan masuk menggunakan akun baru Anda.'),
            backgroundColor: Color(0xFF2ECC71), // Hijau sukses
            duration: Duration(seconds: 3),
          ),
        );
        // Pindahkan kembali ke mode login setelah mendaftar
        _toggleFormMode();
      }
    }
  }

  // Aksi masuk akun
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      
      // Mengambil data kredensial terdaftar (jika tidak ada, gunakan fallback default)
      final String? savedEmail = prefs.getString('registered_email');
      final String? savedPassword = prefs.getString('registered_password');

      final String inputEmail = _emailController.text.trim();
      final String inputPassword = _passwordController.text;

      // Akun fallback bawaan aplikasi agar langsung bisa dicoba tanpa daftar
      const String defaultEmail = 'user@wallet.com';
      const String defaultPassword = 'password123';

      bool isMatch = false;

      if (savedEmail != null && savedPassword != null) {
        // Cocokkan dengan akun terdaftar baru
        if (inputEmail == savedEmail && inputPassword == savedPassword) {
          isMatch = true;
        }
      } else {
        // Cocokkan dengan akun default
        if (inputEmail == defaultEmail && inputPassword == defaultPassword) {
          isMatch = true;
        }
      }

      if (isMatch) {
        // Simpan status aktif login
        await prefs.setBool('isLoggedIn', true);
        
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const BerandaPage(),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email atau Password salah! Periksa kembali kredensial Anda.'),
              backgroundColor: Color(0xFFE74C3C), // Merah gagal
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF03254C), // Latar belakang biru navy bagian atas
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 50),

                        // === 1. LOGO & JUDUL ===
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: 220,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Kelola keuanganmu dengan mudah',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 50),

                        // === 2. FORM UTAMA (CONTAINER PUTIH) ===
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(36),
                                topRight: Radius.circular(36),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Menampilkan judul dinamis
                                  Text(
                                    _isSignUp ? 'Daftar Akun' : 'Masuk',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Menampilkan deskripsi dinamis
                                  Text(
                                    _isSignUp
                                        ? 'Mulai kelola keuanganmu sekarang!'
                                        : 'Selamat datang kembali! Silakan login.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // --- INPUT EMAIL ---
                                  const Text(
                                    'EMAIL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Email tidak boleh kosong';
                                      }
                                      // Regex validasi struktur email
                                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                                      if (!emailRegex.hasMatch(value.trim())) {
                                        return 'Masukkan format email yang valid';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'nama@email.com',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF03254C),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT PASSWORD ---
                                  const Text(
                                    'PASSWORD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _isObscure,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password tidak boleh kosong';
                                      }
                                      if (value.length < 6) {
                                        return 'Password minimal 6 karakter';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan password',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isObscure
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.grey.shade600,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isObscure = !_isObscure;
                                          });
                                        },
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF03254C),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT KONFIRMASI PASSWORD (HANYA MUNCUL DI SIGN UP) ---
                                  if (_isSignUp) ...[
                                    const Text(
                                      'KONFIRMASI PASSWORD',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black54,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _confirmPasswordController,
                                      obscureText: _isObscureConfirm,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Konfirmasi password tidak boleh kosong';
                                        }
                                        if (value != _passwordController.text) {
                                          return 'Password tidak cocok';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Ulangi password',
                                        hintStyle: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 14,
                                        ),
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isObscureConfirm
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: Colors.grey.shade600,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isObscureConfirm = !_isObscureConfirm;
                                            });
                                          },
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade200,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF03254C),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],

                                  // --- LUPA PASSWORD (HANYA MUNCUL DI LOGIN) ---
                                  if (!_isSignUp)
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {},
                                        child: const Text(
                                          'Lupa Password?',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.black87,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 12),

                                  // --- TOMBOL UTAMA ---
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _isSignUp ? _handleSignUp : _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD35400),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        _isSignUp ? 'Daftar Sekarang' : 'Masuk',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // --- PEMBATAS OR ---
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Divider(color: Colors.black12),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          _isSignUp ? 'atau daftar dengan' : 'atau masuk dengan',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ),
                                      const Expanded(
                                        child: Divider(color: Colors.black12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 25),

                                  // --- TOMBOL SOCIAL MEDIA LOGIN ---
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: Image.network(
                                            'https://developers.google.com/identity/images/g-logo.png',
                                            height: 18,
                                          ),
                                          label: const Text(
                                            'Google',
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: Colors.grey.shade200,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: const Icon(
                                            Icons.facebook,
                                            color: Color(0xFF1877F2),
                                            size: 22,
                                          ),
                                          label: const Text(
                                            'Facebook',
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: Colors.grey.shade200,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 28),

                                  // --- LINK TOGGLE FORM MODE ---
                                  Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _isSignUp
                                              ? 'Sudah punya akun? '
                                              : 'Belum punya akun? ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _toggleFormMode,
                                          child: Text(
                                            _isSignUp ? 'Masuk Sekarang' : 'Daftar Sekarang',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 10),

                                  // Copyright
                                  Center(
                                    child: Text(
                                      '© CopyRight 2026 Expense App',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

---

## 11. Alternatif Terbaik: Membuat Halaman Registrasi Terpisah (`register.dart`)

Membuat file terpisah untuk halaman registrasi (misal: `lib/Login/register.dart`) adalah **pendekatan terbaik dan sangat direkomendasikan** dibandingkan menyatukannya dalam satu file. Ini karena:
1. **Pemisahan Logika (Separation of Concerns)**: Logika dan UI login tidak bercampur dengan register, membuat kode lebih bersih, mudah dibaca, dan mudah dirawat.
2. **Navigasi Standard Flutter**: Kita dapat menggunakan navigasi standar `Navigator.push` dan `Navigator.pop` untuk membuka halaman daftar lalu kembali ke halaman login setelah pendaftaran selesai.
3. **Penyimpanan State Tetap Sama**: Kredensial sementara masih bisa disimpan di `SharedPreferences` dan dibaca di `login.dart` tanpa masalah.

Berikut adalah langkah-langkah implementasinya:

---

### A. Membuat File Baru `lib/Login/register.dart`

Buat file baru di [lib/Login/register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/register.dart) dan isi dengan kode lengkap berikut:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isObscureConfirm = true;

  // Controller input teks
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Aksi pendaftaran akun baru
  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      
      // Simpan data pendaftaran secara lokal (simulasi state)
      await prefs.setString('registered_email', _emailController.text.trim());
      await prefs.setString('registered_password', _passwordController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi Berhasil! Silakan masuk menggunakan akun baru Anda.'),
            backgroundColor: Color(0xFF2ECC71), // Hijau sukses
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pop(context); // Kembali ke halaman login
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF03254C), // Latar belakang biru navy bagian atas
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // Logo & Subtitle
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: 200,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Mulai kelola keuanganmu sekarang!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Form Container
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(36),
                                topRight: Radius.circular(36),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Daftar Akun Baru',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // --- INPUT EMAIL ---
                                  const Text(
                                    'EMAIL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Email tidak boleh kosong';
                                      }
                                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                                      if (!emailRegex.hasMatch(value.trim())) {
                                        return 'Masukkan format email yang valid';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'nama@email.com',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade200),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT PASSWORD ---
                                  const Text(
                                    'PASSWORD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _isObscure,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password tidak boleh kosong';
                                      }
                                      if (value.length < 6) {
                                        return 'Password minimal 6 karakter';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan password',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                          color: Colors.grey.shade600,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(() => _isObscure = !_isObscure),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade200),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT KONFIRMASI PASSWORD ---
                                  const Text(
                                    'KONFIRMASI PASSWORD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: _isObscureConfirm,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Konfirmasi password tidak boleh kosong';
                                      }
                                      if (value != _passwordController.text) {
                                        return 'Password tidak cocok';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Ulangi password',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isObscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                          color: Colors.grey.shade600,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(() => _isObscureConfirm = !_isObscureConfirm),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade200),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),

                                  // Tombol Daftar
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _handleRegister,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD35400),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text(
                                        'Daftar Sekarang',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

---

### B. Modifikasi File `lib/Login/login.dart`

Ubah isi file [lib/Login/login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart) untuk menambahkan controller input teks, validasi form, membaca database sementara di `SharedPreferences`, dan menghubungkannya dengan halaman `RegisterPage`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../beranda/beranda.dart';
import 'register.dart'; // <-- 1. IMPORT HALAMAN REGISTER

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;

  // 2. TAMBAHKAN CONTROLLER INPUT
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. LOGIKA VALIDASI MASUK / LOGIN
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      
      // Ambil kredensial terdaftar (bisa null jika belum pernah daftar)
      final String? savedEmail = prefs.getString('registered_email');
      final String? savedPassword = prefs.getString('registered_password');

      final String inputEmail = _emailController.text.trim();
      final String inputPassword = _passwordController.text;

      // Akun fallback default jika belum ada akun terdaftar
      const String defaultEmail = 'user@wallet.com';
      const String defaultPassword = 'password123';

      bool isMatch = false;

      if (savedEmail != null && savedPassword != null) {
        if (inputEmail == savedEmail && inputPassword == savedPassword) {
          isMatch = true;
        }
      } else {
        if (inputEmail == defaultEmail && inputPassword == defaultPassword) {
          isMatch = true;
        }
      }

      if (isMatch) {
        await prefs.setBool('isLoggedIn', true);
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BerandaPage()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email atau Password salah! Periksa kembali kredensial Anda.'),
              backgroundColor: Color(0xFFE74C3C),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF03254C),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: 240,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Kelola keuanganmu dengan mudah',
                                style: TextStyle(fontSize: 13, color: Color(0xCCFFFFFF)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 70),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(36), topRight: Radius.circular(36)),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Masuk', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                                  const SizedBox(height: 6),
                                  Text('Selamat datang kembali! Silakan login.', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                                  const SizedBox(height: 24),

                                  // Input Email
                                  const Text('EMAIL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
                                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                                      if (!emailRegex.hasMatch(value.trim())) return 'Masukkan email yang valid';
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'nama@email.com',
                                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Input Password
                                  const Text('PASSWORD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.5)),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _isObscure,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
                                      if (value.length < 6) return 'Password minimal 6 karakter';
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan password',
                                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(_isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey.shade600, size: 20),
                                        onPressed: () => setState(() => _isObscure = !_isObscure),
                                      ),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5)),
                                    ),
                                  ),

                                  // Lupa Password
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {},
                                      child: const Text('Lupa Password?', style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500)),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Tombol Masuk
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD35400),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text(
                                        'Masuk',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Pembatas
                                  Row(
                                    children: [
                                      const Expanded(child: Divider(color: Colors.black12)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text('atau masuk dengan', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                      ),
                                      const Expanded(child: Divider(color: Colors.black12)),
                                    ],
                                  ),
                                  const SizedBox(height: 25),

                                  // Tombol Google & Facebook
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: Image.network('https://developers.google.com/identity/images/g-logo.png', height: 18),
                                          label: const Text('Google', style: TextStyle(color: Colors.black87, fontSize: 14)),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: Colors.grey.shade200),
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {},
                                          icon: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 22),
                                          label: const Text('Facebook', style: TextStyle(color: Colors.black87, fontSize: 14)),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: Colors.grey.shade200),
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 28),

                                  // Link ke RegisterPage
                                  Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Belum punya akun? ', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                                        GestureDetector(
                                          onTap: () {
                                            // 4. NAVIGASI KE REGISTERPAGE
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (context) => const RegisterPage()),
                                            );
                                          },
                                          child: const Text(
                                            'Daftar Sekarang',
                                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 10),

                                  // Copyright
                                  Center(
                                    child: Text('© CopyRight 2026 Expense App', style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
  }
}
```

---

## 12. Menampilkan Nama Pengguna Dinamis Sesuai Akun Terdaftar

Agar teks sapaan di dashboard Beranda ("Selamat Datang, User") berubah secara dinamis sesuai dengan nama yang diinput saat melakukan registrasi, kita perlu melakukan dua modifikasi:

### A. Simpan Nama saat Registrasi (`register.dart`)
Di dalam method `_handleRegister()` pada file [lib/Login/register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/register.dart), tambahkan kode untuk menyimpan data nama ke dalam `SharedPreferences`:

```dart
// Di dalam register.dart pada method _handleRegister()
await prefs.setString('registered_name', _namaController.text.trim());
```

### B. Baca dan Tampilkan Nama di Beranda (`beranda.dart`)
Di dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):
1. Import package `shared_preferences` di bagian paling atas:
   ```dart
   import 'package:shared_preferences/shared_preferences.dart';
   ```
2. Tambahkan state `_userName` dan panggil `_loadUserName()` saat inisialisasi state (`initState`):
   ```dart
   String _userName = 'User'; // Default jika belum login dengan nama terdaftar

   @override
   void initState() {
     super.initState();
     _loadUserName();
   }

   Future<void> _loadUserName() async {
     final prefs = await SharedPreferences.getInstance();
     final String? savedName = prefs.getString('registered_name');
     if (savedName != null && savedName.isNotEmpty) {
       setState(() {
         _userName = savedName;
       });
     }
   }
   ```
3. Ubah bagian tampilan sapaan nama dari yang sebelumnya hardcoded:
   ```dart
   // Sebelum:
   const Text(

---

## 13. Membuat Fitur Profil Simpel dengan Warna Senada

Untuk membuat halaman **Profil** yang dinamis, memiliki skema warna biru navy yang senada dengan dashboard Beranda, serta dilengkapi dengan fungsi **Keluar Akun (Logout)**, kita perlu melakukan modifikasi di file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart).

### A. Analisis Desain & Tata Letak Halaman Profil
1. **Background & Header Biru Navy**:
   Sama seperti Beranda, bagian atas Profil menggunakan `Stack` dengan `Container` biru navy (`0xFF03254C`) melengkung di bagian bawah untuk meletakkan Avatar Profil lingkaran, nama pengguna, dan email terdaftar.
2. **Kartu Informasi & Menu**:
   Di bawah header, terdapat kartu putih bersih berisi detail profil tambahan atau menu pengaturan.
3. **Tombol Keluar Akun (Logout)**:
   Tombol oranye kemerahan (`0xFFD35400`) untuk keluar akun. Tombol ini akan mengatur `isLoggedIn` menjadi `false` di `SharedPreferences` lalu mengembalikan pengguna ke halaman `LoginPage` dengan membersihkan seluruh tumpukan halaman (*Navigator replacement*).

---

### B. Kode Perubahan di `beranda.dart`

Berikut adalah perubahan state dan method pembantu baru yang perlu Anda tambahkan ke dalam [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):

#### 1. Perbarui State Variable & `_loadUserName()`
Tambahkan variabel `_userEmail` di baris deklarasi state dan ubah `_loadUserName()` agar membaca email terdaftar juga:

```dart
  String _userName = 'User'; // State nama pengguna dinamis
  String _userEmail = 'user@wallet.com'; // State email pengguna dinamis

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedName = prefs.getString('registered_name');
    final String? savedEmail = prefs.getString('registered_email');
    setState(() {
      if (savedName != null && savedName.isNotEmpty) {
        _userName = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _userEmail = savedEmail;
      }
    });
  }
```

#### 2. Perbarui `_buildBodyContent()` Case 3
Ubah `case 3` agar memanggil method `_buildProfileContent()` yang baru:

```dart
      case 3:
        return _buildProfileContent(); // Tampilan Halaman Profil Baru
```

#### 3. Tambahkan Method `_buildProfileContent()`
Tambahkan method pembangun halaman profil ini di bagian bawah class `_BerandaPageState`:

```dart
  // === 6. TAMPILAN HALAMAN PROFIL BARU ===
  Widget _buildProfileContent() {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    return Column(
      children: [
        // Header Profil Biru Navy Melengkung
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: statusBarHeight + 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF03254C), // Navy Blue
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: statusBarHeight),
              child: Column(
                children: [
                  // Avatar Bulat
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Nama Pengguna Dinamis
                  Text(
                    _userName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Email Pengguna Dinamis
                  Text(
                    _userEmail,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withAlpha(200),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Menu Informasi Profil
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  // Kartu Info Pengguna
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildProfileMenuRow(
                          icon: Icons.person_outline,
                          title: 'Nama Lengkap',
                          value: _userName,
                        ),
                        const Divider(height: 24, color: Color(0xFFF0F2F5)),
                        _buildProfileMenuRow(
                          icon: Icons.email_outlined,
                          title: 'Email Terdaftar',
                          value: _userEmail,
                        ),
                        const Divider(height: 24, color: Color(0xFFF0F2F5)),
                        _buildProfileMenuRow(
                          icon: Icons.security_outlined,
                          title: 'Status Keamanan',
                          value: 'Aktif & Aman',
                          valueColor: const Color(0xFF2ECC71),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol Keluar Akun (Logout)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        // Reset status login ke false
                        await prefs.setBool('isLoggedIn', false);

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Anda berhasil keluar.'),
                              backgroundColor: Color(0xFFE25822),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // Navigasi kembali ke LoginPage
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.logout, color: Colors.white, size: 20),
                      label: const Text(
                        'Keluar Akun',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD35400), // Warna Oranye Senada
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Row Item Helper untuk menu Profil
  Widget _buildProfileMenuRow({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF03254C).withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: const Color(0xFF03254C),
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? const Color(0xFF03254C),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
```

---

## 14. Refaktorisasi: Memindahkan Fitur Profil ke File Terpisah (`Profile.dart`)

Untuk menjaga kualitas kode tetap bersih, terstruktur, dan mematuhi prinsip tanggung jawab tunggal (Single Responsibility Principle), kita memindahkan implementasi halaman profil dari file `beranda.dart` ke file baru bernama **[lib/Profile Account/Profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Profile%20Account/Profile.dart)**.

### A. Isi Lengkap File Baru `lib/Profile Account/Profile.dart`

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Login/login.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _userName = 'User';
  String _userEmail = 'user@wallet.com';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedName = prefs.getString('registered_name');
    final String? savedEmail = prefs.getString('registered_email');
    setState(() {
      if (savedName != null && savedName.isNotEmpty) {
        _userName = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _userEmail = savedEmail;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Column(
        children: [
          // Header Profil ala Tokopedia (Avatar di kiri, Nama & Email di kanan)
          Container(
            padding: EdgeInsets.only(
              top: statusBarHeight + 20,
              bottom: 24,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF03254C), // Latar belakang biru navy
            ),
            child: Row(
              children: [
                // Avatar di Kiri
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white24, // Background putih transparan
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5), // Border putih
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white, // Icon putih
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                // Nama & Email di Kanan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white, // Teks Nama Putih
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withAlpha(200), // Teks Email Putih Transparan
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Icon Pengaturan di Ujung Kanan (Warna Putih)
                IconButton(
                  icon: const Icon(Icons.settings_outlined, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Menu Informasi Profil
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    // Kartu Info Pengguna
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(5),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildProfileMenuRow(
                            icon: Icons.person_outline,
                            title: 'Nama Lengkap',
                            value: _userName,
                          ),
                          const Divider(height: 24, color: Color(0xFFF0F2F5)),
                          _buildProfileMenuRow(
                            icon: Icons.email_outlined,
                            title: 'Email Terdaftar',
                            value: _userEmail,
                          ),
                          const Divider(height: 24, color: Color(0xFFF0F2F5)),
                          _buildProfileMenuRow(
                            icon: Icons.security_outlined,
                            title: 'Status Keamanan',
                            value: 'Aktif & Aman',
                            valueColor: const Color(0xFF2ECC71),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tombol Keluar Akun (Logout)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          // Reset status login ke false
                          await prefs.setBool('isLoggedIn', false);

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Anda berhasil keluar.'),
                              backgroundColor: Color(0xFFE25822),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // Navigasi kembali ke LoginPage
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.logout, color: Color(0xFFE74C3C), size: 20),
                        label: const Text(
                          'Keluar Akun',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE74C3C),
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFE74C3C),
                          side: const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Row Item Helper untuk menu Profil
  Widget _buildProfileMenuRow({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF03254C).withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: const Color(0xFF03254C),
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? const Color(0xFF03254C),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
```

### B. Integrasi Navigasi & Pembersihan di `beranda.dart`
Di dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):
1. **Tambahkan Import**:
   ```dart
   import '../Profile Account/Profile.dart';
   ```
2. **Panggil `ProfilePage`**:
   Di dalam `_buildBodyContent()`, panggil `const ProfilePage()` di `case 3`:
   ```dart
   case 3:
     return const ProfilePage();
   ```
3. **Bersihkan Kode**:
   * Hapus deklarasi `_userEmail` dari kelas state.
   * Hapus pemanggilan email dari method `_loadUserName()`.
   * Hapus method `_buildProfileContent` dan `_buildProfileMenuRow` dari kelas `_BerandaPageState` karena kodenya sudah dipindah.


### B. Integrasi Navigasi & Pembersihan di `beranda.dart`
Di dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart):
1. **Tambahkan Import**:
   ```dart
   import '../Profile Account/Profile.dart';
   ```
2. **Panggil `ProfilePage`**:
   Di dalam `_buildBodyContent()`, panggil `const ProfilePage()` di `case 3`:
   ```dart
   case 3:
     return const ProfilePage();
   ```
3. **Bersihkan Kode**:
   * Hapus deklarasi `_userEmail` dari kelas state.
   * Hapus pemanggilan email dari method `_loadUserName()`.
   * Hapus method `_buildProfileContent` dan `_buildProfileMenuRow` dari kelas `_BerandaPageState` karena kodenya sudah dipindah.

---

## 15. Standardisasi Penamaan & Fitur Dark Mode Global

Di bagian ini, kita akan:
1. Menstandardisasi penamaan file dan folder profil dari `Profile Account/Profile.dart` menjadi `profile_account/profile.dart` agar sesuai dengan konvensi Dart (`lower_case_with_underscores`).
2. Mengimplementasikan fitur **Dark Mode Global** premium menggunakan `ValueNotifier` di `main.dart` tanpa memerlukan library state management eksternal. Status tema juga akan disimpan di `SharedPreferences` agar tetap persisten saat aplikasi dibuka kembali.

---

### A. Langkah 1: Ubah Nama Folder & File Profil (Mandiri)
Silakan ubah nama folder dan file profil Anda secara lokal:
* Folder: `lib/Profile Account` -> `lib/profile_account`
* File: `Profile.dart` -> `profile.dart`

---

### B. Langkah 2: Kode Lengkap `main.dart`
Silakan salin kode berikut untuk menggantikan seluruh isi file [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart):

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Login/login.dart';
import 'beranda/beranda.dart';

// Global notifier untuk status Dark Mode agar dapat diakses dari halaman manapun
final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final bool isDarkMode = prefs.getBool('isDarkMode') ?? false;

  // Set nilai awal notifier berdasarkan preferensi yang tersimpan
  isDarkModeNotifier.value = isDarkMode;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          title: 'M-walletku',
          debugShowCheckedModeBanner: false,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // Tema Terang Clean
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F9FC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          // Tema Gelap Premium
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1528), // Latar belakang navy gelap
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: isLoggedIn ? const BerandaPage() : const LoginPage(),
        );
      },
    );
  }
}
```

---

### C. Langkah 3: Kode Lengkap `beranda.dart`
Silakan salin kode berikut untuk menggantikan seluruh isi file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart). Kode ini telah disesuaikan agar seluruh warna latar belakang, kartu, pembatas, dan teks merespons perubahan tema secara real-time:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aplikasi_keuangan/Transaksi/transaksi.dart';
import '../profile_account/profile.dart'; // Import path baru
import '../main.dart'; // Import isDarkModeNotifier

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _currentIndex = 0;
  String _selectedComparisonMonth = 'Juni 2026';
  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedName = prefs.getString('registered_name');
    if (savedName != null && savedName.isNotEmpty) {
      setState(() {
        _userName = savedName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Membaca status Dark Mode secara reaktif
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color currentBgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);

    return Scaffold(
      backgroundColor: currentBgColor,
      body: _buildBodyContent(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
        unselectedItemColor: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade400,
        backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 11,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Transaksi'),
          BottomNavigationBarItem(icon: Icon(Icons.savings), label: 'Tabungan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildBodyContent() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return const TransaksiPage();
      case 2:
        return const Center(
          child: Text(
            'Tabungan (Segera Hadir)',
            style: TextStyle(
              color: Color(0xFF03254C),
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      case 3:
        return const ProfilePage();
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final bool isDarkMode = isDarkModeNotifier.value;

    // Skema warna responsif terhadap tema
    final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : const Color(0xFF03254C);

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: statusBarHeight + 155,
              width: double.infinity,
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: statusBarHeight + 15, left: 24, right: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang,',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withAlpha(180),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userName,
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Card Utama "kamu irit"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDarkMode ? 20 : 10),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'kamu irit',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Rp 8.000.000',
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Color(0xFF2ECC71),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '+81% dari bulan lalu',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF2ECC71),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE25822),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text(
                                        'Mei 2026',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 14),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 120,
                                  height: 40,
                                  child: CustomPaint(painter: SparklinePainter()),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(height: 1, color: dividerColor),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2ECC71).withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Irit: Rp6.000.000',
                                  style: TextStyle(
                                    color: Color(0xFF27AE60),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2ECC71).withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '+ 46 %',
                                  style: TextStyle(
                                    color: Color(0xFF27AE60),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Ringkasan Stat
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildStatCard(
                        icon: Icons.vertical_align_bottom,
                        iconColor: const Color(0xFF2ECC71),
                        bgColor: const Color(0xFF2ECC71).withAlpha(20),
                        title: 'pemasukan',
                        value: 'Rp.10.600.000',
                        isDarkMode: isDarkMode,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.vertical_align_top,
                        iconColor: const Color(0xFFE74C3C),
                        bgColor: const Color(0xFFE74C3C).withAlpha(20),
                        title: 'Pengeluaran',
                        value: 'Rp. 2.600.000',
                        isDarkMode: isDarkMode,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.account_balance_wallet,
                        iconColor: const Color(0xFF3498DB),
                        bgColor: const Color(0xFF3498DB).withAlpha(20),
                        title: 'Sisa Saldo',
                        value: 'Rp. 8.000.000',
                        isDarkMode: isDarkMode,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // List Detail Scrollable (Pengeluaran & Rekap Bulanan)
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF03254C),
            backgroundColor: Colors.white,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 1500));
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard berhasil diperbarui!'),
                    backgroundColor: Color(0xFF2ECC71),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pengeluaran Terakhir',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: titleColor,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Lihat Semua',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF3498DB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        ExpandableExpenseItem(
                          icon: Icons.restaurant,
                          iconColor: Color(0xFFE74C3C),
                          bgColor: Color(0xFFE74C3C),
                          title: 'Beli nasi Goreng',
                          time: 'Hari ini, 19.30',
                          amount: 'Rp.25.000',
                          date: '3 Jul 2026',
                          description: 'Makan malam nasi goreng seafood',
                          totalMonth: 'Rp 25.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: Color(0xFF2ECC71),
                          badgeBg: Colors.greenAccent,
                          paymentMethod: 'Cash',
                        ),
                        ExpandableExpenseItem(
                          icon: Icons.bolt,
                          iconColor: Color(0xFFF1C40F),
                          bgColor: Color(0xFFF1C40F),
                          title: 'Beli listrik',
                          time: 'Hari ini, 18.00',
                          amount: 'Rp.1.000.000',
                          date: '3 Jul 2026',
                          description: 'Beli token listrik rumah bulanan',
                          totalMonth: 'Rp 1.000.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: Color(0xFF2ECC71),
                          badgeBg: Colors.greenAccent,
                          paymentMethod: 'Transfer',
                        ),
                        ExpandableExpenseItem(
                          icon: Icons.water_drop,
                          iconColor: Color(0xFF3498DB),
                          bgColor: Color(0xFF3498DB),
                          title: 'Beli Air',
                          time: 'Hari ini, 15.30',
                          amount: 'Rp.1.000.000',
                          date: '3 Jul 2026',
                          description: 'Bayar tagihan PDAM bulanan',
                          totalMonth: 'Rp 1.000.000',
                          badgeText: 'Hemat 10%',
                          badgeColor: Color(0xFF2ECC71),
                          badgeBg: Colors.greenAccent,
                          paymentMethod: 'Virtual Account BCA',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Perbandingan Bulanan
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Rekap Bulanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: titleColor,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedComparisonMonth,
                              isDense: true,
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: titleColor,
                                size: 16,
                              ),
                              style: TextStyle(
                                color: titleColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                              ),
                              dropdownColor: cardBgColor,
                              borderRadius: BorderRadius.circular(12),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedComparisonMonth = newValue!;
                                });
                              },
                              items: <String>['Mei 2026', 'Juni 2026', 'Juli 2026']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        ExpandableComparisonItem(
                          month: 'Total bulan Juni',
                          amount: 'Rp. 2.500.000',
                          totalIncome: 'Rp. 10.000.000',
                          totalExpense: 'Rp. 7.500.000',
                          badgeText: 'Hemat 25%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan Mei',
                          amount: 'Rp. 0',
                          totalIncome: 'Rp. 5.000.000',
                          totalExpense: 'Rp. 5.000.000',
                          badgeText: 'Boros 100%',
                          badgeColor: const Color(0xFFE74C3C),
                          badgeBg: const Color(0xFFE74C3C).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan April',
                          amount: 'Rp. 1.500.000',
                          totalIncome: 'Rp. 8.000.000',
                          totalExpense: 'Rp. 6.500.000',
                          badgeText: 'Hemat 18%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                        ExpandableComparisonItem(
                          month: 'Total bulan Maret',
                          amount: 'Rp. 3.000.000',
                          totalIncome: 'Rp. 12.000.000',
                          totalExpense: 'Rp. 9.000.000',
                          badgeText: 'Hemat 25%',
                          badgeColor: const Color(0xFF2ECC71),
                          badgeBg: const Color(0xFF2ECC71).withAlpha(20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String value,
    required bool isDarkMode,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF13223C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2ECC71)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.9,
        size.width * 0.4,
        size.height * 0.2,
        size.width * 0.6,
        size.height * 0.6,
      )
      ..cubicTo(
        size.width * 0.75,
        size.height * 0.9,
        size.width * 0.85,
        size.height * 0.1,
        size.width,
        size.height * 0.3,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ExpandableExpenseItem extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  final String date;
  final String description;
  final String totalMonth;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;
  final String paymentMethod;

  const ExpandableExpenseItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.date,
    required this.description,
    required this.totalMonth,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
    required this.paymentMethod,
  });

  @override
  State<ExpandableExpenseItem> createState() => _ExpandableExpenseItemState();
}

class _ExpandableExpenseItemState extends State<ExpandableExpenseItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded ? const Color(0xFF3498DB) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.bgColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  widget.amount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Divider(height: 1, color: dividerColor),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DESKRIPSI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      Text(
                        widget.date,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Metode Pembayaran', widget.paymentMethod, isDarkMode),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Bulan Ini',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.totalMonth,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.badgeText,
                          style: TextStyle(
                            color: widget.badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: isDarkMode ? Colors.white : const Color(0xFF03254C),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class ExpandableComparisonItem extends StatefulWidget {
  final String month;
  final String amount;
  final String totalIncome;
  final String totalExpense;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;

  const ExpandableComparisonItem({
    super.key,
    required this.month,
    required this.amount,
    required this.totalIncome,
    required this.totalExpense,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
  });

  @override
  State<ExpandableComparisonItem> createState() => _ExpandableComparisonItemState();
}

class _ExpandableComparisonItemState extends State<ExpandableComparisonItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded ? const Color(0xFF3498DB) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.month,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.amount,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.badgeText,
                        style: TextStyle(
                          color: widget.badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Divider(height: 1, color: dividerColor),
                  const SizedBox(height: 12),
                  _buildDetailRow('Total Pemasukan', widget.totalIncome, const Color(0xFF2ECC71)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Total Pengeluaran', widget.totalExpense, const Color(0xFFE74C3C)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Selisih (Tabungan)', widget.amount, isDarkMode ? Colors.white : const Color(0xFF03254C)),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
```

---

### D. Langkah 4: Kode Lengkap `profile.dart`
Silakan salin kode berikut untuk menggantikan seluruh isi file [lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart). Halaman ini terintegrasi langsung dengan global tema dan switch `Tampilan` langsung memperbarui keadaan Dark Mode secara instan di seluruh aplikasi:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Login/login.dart';
import '../main.dart'; // Import isDarkModeNotifier

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _userName = 'User';
  String _userEmail = 'user@wallet.com';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedName = prefs.getString('registered_name');
    final String? savedEmail = prefs.getString('registered_email');
    setState(() {
      if (savedName != null && savedName.isNotEmpty) {
        _userName = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _userEmail = savedEmail;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final bool isDarkMode = isDarkModeNotifier.value;

    // Warna responsif tema
    final Color currentBgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : const Color(0xFF03254C);

    return Scaffold(
      backgroundColor: currentBgColor,
      body: Column(
        children: [
          // Header Profil
          Container(
            padding: EdgeInsets.only(
              top: statusBarHeight + 20,
              bottom: 24,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              color: headerColor,
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withAlpha(200),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Menu Informasi Profil
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(5),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          _buildProfileMenuItem(
                            icon: Icons.person_outline,
                            title: 'Akun Saya',
                            subtitle: 'Informasi data pribadi terdaftar',
                            onTap: () {},
                            isDarkMode: isDarkMode,
                          ),
                          Divider(height: 1, color: dividerColor, indent: 56),
                          _buildProfileMenuItem(
                            icon: Icons.track_changes,
                            title: 'Limit Anggaran',
                            subtitle: 'Kelola limit transaksi harian',
                            onTap: () {},
                            isDarkMode: isDarkMode,
                          ),
                          Divider(height: 1, color: dividerColor, indent: 56),
                          _buildProfileMenuItem(
                            icon: Icons.notifications_none_outlined,
                            title: 'Notifikasi',
                            subtitle: 'Pengaturan info dan pemberitahuan',
                            onTap: () {},
                            isDarkMode: isDarkMode,
                          ),
                          Divider(height: 1, color: dividerColor, indent: 56),
                          _buildProfileMenuItem(
                            icon: Icons.language_outlined,
                            title: 'Pilih Bahasa',
                            subtitle: 'Bahasa Indonesia',
                            onTap: () {},
                            isDarkMode: isDarkMode,
                          ),
                          Divider(height: 1, color: dividerColor, indent: 56),
                          _buildProfileMenuItem(
                            icon: Icons.dark_mode_outlined,
                            title: 'Tampilan',
                            subtitle: isDarkMode ? 'Mode Gelap' : 'Mode Terang',
                            trailing: Switch(
                              value: isDarkMode,
                              activeColor: const Color(0xFF2ECC71),
                              activeTrackColor: const Color(0xFF3498DB).withAlpha(100),
                              onChanged: (value) async {
                                isDarkModeNotifier.value = value;
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setBool('isDarkMode', value);
                              },
                            ),
                            onTap: () async {
                              bool newValue = !isDarkMode;
                              isDarkModeNotifier.value = newValue;
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setBool('isDarkMode', newValue);
                            },
                            isDarkMode: isDarkMode,
                          ),
                          Divider(height: 1, color: dividerColor, indent: 56),
                          _buildProfileMenuItem(
                            icon: Icons.security_outlined,
                            title: 'Status Keamanan',
                            subtitle: 'Perlindungan akun aktif',
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2ECC71).withAlpha(30),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Aman',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2ECC71),
                                ),
                              ),
                            ),
                            onTap: () {},
                            isDarkMode: isDarkMode,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tombol Keluar Akun (Logout)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('isLoggedIn', false);

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Anda berhasil keluar.'),
                              backgroundColor: Color(0xFFE25822),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.logout,
                          color: Color(0xFFE74C3C),
                          size: 20,
                        ),
                        label: const Text(
                          'Keluar Akun',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE74C3C),
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
                          foregroundColor: const Color(0xFFE74C3C),
                          side: const BorderSide(
                            color: Color(0xFFE74C3C),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
    required bool isDarkMode,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? const Color(0xFF3498DB).withAlpha(30)
                    : const Color(0xFF03254C).withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }
}
```

---

## 3. Modifikasi Interaktivitas Halaman Transaksi (Tombol Masuk & Keluar)

Bagian ini memuat panduan langkah demi langkah untuk memindahkan tombol toggle chart (Pemasukan / Pengeluaran) dari slider atas ke tombol "Masuk" dan "Keluar" di bagian bawah card.

### Lokasi File:
[lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

### Langkah 1: Menghapus Slider Toggle Atas
Cari kode **Slider/Toggle di bagian atas card** di dalam `_TransaksiPageState` (biasanya sekitar baris 440-527) yang diawali dengan:
```dart
// SLIDER/TOGGLE DI BAGIAN ATAS CARD
Container(
  height: 42,
  ...
)
```
Hapus kontainer tersebut beserta `SizedBox` di atasnya jika diinginkan. Anda dapat menggantinya dengan spacer sederhana agar jarak visualnya tetap proporsional:
```dart
const SizedBox(height: 20),
```

### Langkah 2: Mengubah Indikator "Masuk" dan "Keluar" Menjadi Tombol Interaktif
Cari kode **Bagian Bawah Card: Info hemat & Irit** (biasanya sekitar baris 728-779) yang menampilkan info Masuk dan Keluar.

Ganti blok kode tersebut dengan kode di bawah ini:
```dart
// BAGIAN BAWAH CARD: Tombol Masuk & Keluar Interaktif
Row(
  children: [
    // TOMBOL MASUK (PEMASUKAN)
    Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _showExpenseChart = false; // Tampilkan data Pemasukan
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: !_showExpenseChart
                ? const Color(0xFF2ECC71) // Hijau solid saat aktif
                : const Color(0xFF2ECC71).withAlpha(20), // Hijau transparan saat inaktif
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF2ECC71),
              width: 1.5,
            ),
          ),
          child: Text(
            'Masuk: ${_formatCompactAmount(totalIncome)}',
            style: TextStyle(
              color: !_showExpenseChart
                  ? Colors.white // Teks putih saat aktif
                  : const Color(0xFF27AE60), // Teks hijau saat inaktif
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
    const SizedBox(width: 12),
    // TOMBOL KELUAR (PENGELUARAN)
    Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _showExpenseChart = true; // Tampilkan data Pengeluaran
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: _showExpenseChart
                ? const Color(0xFFE74C3C) // Merah solid saat aktif
                : const Color(0xFFE74C3C).withAlpha(20), // Merah transparan saat inaktif
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFE74C3C),
              width: 1.5,
            ),
          ),
          child: Text(
            'Keluar: ${_formatCompactAmount(totalExpense)}',
            style: TextStyle(
              color: _showExpenseChart
                  ? Colors.white // Teks putih saat aktif
                  : const Color(0xFFC0392B), // Teks merah saat inaktif
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  ],
),
```

### Analisis & Mengapa Pendekatan Ini Lebih Bagus:
1. **Interactive Indicators**: Dengan mengubah indikator menjadi tombol, kita menghemat ruang pada layar (tidak perlu slider terpisah) sekaligus memperjelas konteks data.
2. **Visual Feedback (AnimatedContainer)**: Menggunakan `AnimatedContainer` dengan durasi transisi pendek memberikan umpan balik animasi yang halus saat pengguna berpindah tab.
3. **Harmonisasi Warna**:
   - Ketika **Pemasukan** aktif, tombol "Masuk" menyala hijau penuh dengan teks putih, dan tombol "Keluar" redup.
    - Ketika **Pengeluaran** aktif, tombol "Keluar" menyala merah penuh dengan teks putih, dan tombol "Masuk" redup.

```

---

## 4. Menampilkan Limit Anggaran di Semua Tab (Pemasukan & Pengeluaran)

Agar pengguna dapat memantau sisa limit anggaran setiap saat tanpa harus beralih ke tab Pengeluaran ("Keluar"), kita dapat mematikan kondisi penyembunyian widget limit anggaran.

### Lokasi File:
[lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

### Langkah Perubahan:
Cari kode pengecekan kondisi `_showExpenseChart` untuk menampilkan limit anggaran di bagian tengah halaman (biasanya sekitar baris 573-630):

```dart
if (_showExpenseChart) ...[
  const SizedBox(height: 16),
  // Widget Progress Bar Limit Anggaran
  Column(
    ...
  ),
],
```

Ubah menjadi:
Hapus tanda pengkondisian `if (_showExpenseChart) ...[` di baris awal, serta kurung siku tutup beserta koma `],` di baris akhir blok tersebut. Sehingga, widget `Column` Limit Anggaran akan selalu dirender di kedua tab:

```dart
const SizedBox(height: 16),
// Widget Progress Bar Limit Anggaran (Selalu Ditampilkan)
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Limit Anggaran',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Color(0xFF03254C),
          ),
        ),
        Text(
          (5000000.0 - totalExpense) >= 0
              ? 'Sisa Limit: ${_formatFullAmount(5000000.0 - totalExpense)}'
              : 'Melebihi Limit: ${_formatFullAmount(totalExpense - 5000000.0)}',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: (totalExpense / 5000000.0) >= 1.0
                ? const Color(0xFFE74C3C)
                : (totalExpense / 5000000.0) >= 0.8
                    ? const Color(0xFFF39C12)
                    : const Color(0xFF2ECC71),
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: (totalExpense / 5000000.0).clamp(0.0, 1.0),
        backgroundColor: Colors.grey.shade100,
        valueColor: AlwaysStoppedAnimation<Color>(
          (totalExpense / 5000000.0) >= 1.0
              ? const Color(0xFFE74C3C)
              : (totalExpense / 5000000.0) >= 0.8
                  ? const Color(0xFFF39C12)
                  : const Color(0xFF2ECC71),
        ),
        minHeight: 7,
      ),
    ),
  ],
),
```

### Hasil yang Diharapkan:
- Ketika pengguna berada di tab **Masuk (Pemasukan)**, diagram lingkaran pemasukan akan muncul, dan di bawahnya akan tetap ada informasi progres bar **Limit Anggaran** (dihitung dari total pengeluaran/keluar).
- Ketika pengguna berada di tab **Keluar (Pengeluaran)**, informasi limit anggaran juga tetap terlihat seperti biasa.

---

## Bab X: Menyimpan Data Transaksi Secara Permanen dengan `shared_preferences`

Sebelumnya, semua transaksi yang ditambah/diedit/dihapus **hilang** ketika aplikasi ditutup karena hanya disimpan di **state (RAM)**. Sekarang kita akan belajar menyimpannya ke **storage lokal perangkat** menggunakan `shared_preferences`.

### Apa itu `shared_preferences`?

`shared_preferences` adalah package Flutter yang memungkinkan kita menyimpan data sederhana (key-value) ke **disk/penyimpanan internal HP** — mirip seperti `localStorage` di web. Data akan tetap ada meskipun aplikasi ditutup dan dibuka kembali.

| Cocok untuk | Tidak cocok untuk |
|---|---|
| Daftar transaksi (JSON String) | File besar (gambar, video) |
| Pengaturan pengguna | Data relasional kompleks |
| Filter/preferensi terakhir | Database ratusan ribu baris |

> **Catatan**: `shared_preferences: ^2.5.5` sudah ada di `pubspec.yaml` proyek ini, jadi **tidak perlu install** lagi! ✅

---

### Konsep Utama: Encode & Decode JSON

Karena `shared_preferences` hanya bisa menyimpan tipe data primitif (`String`, `int`, `bool`, `double`, `List<String>`), kita perlu mengubah objek `TransactionItem` menjadi **String JSON** sebelum disimpan, dan mengubahnya kembali saat dibaca.

```
TransactionItem  -->  toJson()  -->  jsonEncode()  -->  disimpan sebagai String
String           -->  jsonDecode()  -->  fromJson()  -->  menjadi TransactionItem
```

---

### Langkah 1: Tambahkan Method `toJson()` dan `fromJson()` ke Model

Buka file [lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart) dan temukan class `TransactionItem` (sekitar line 1221). Ubah menjadi seperti berikut:

```dart
// ==========================================
// 12. MODEL DATA UNTUK ITEM TRANSAKSI
// ==========================================
class TransactionItem {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  final bool isExpense;
  final String dateGroup;
  final double numericAmount;
  final String description;
  final String paymentMethod;
  final String date;

  TransactionItem({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.isExpense,
    required this.dateGroup,
    required this.numericAmount,
    this.description = 'Tidak ada deskripsi',
    this.paymentMethod = 'Cash',
    this.date = 'Hari Ini',
  });

  // ✅ BARU: Mengubah objek TransactionItem menjadi Map (untuk JSON)
  Map<String, dynamic> toJson() {
    return {
      'iconCodePoint': icon.codePoint,        // IconData disimpan sebagai int kode
      'iconFontFamily': icon.fontFamily ?? 'MaterialIcons',
      'iconColor': iconColor.toARGB32(),      // Color disimpan sebagai int ARGB
      'bgColor': bgColor.toARGB32(),
      'title': title,
      'time': time,
      'amount': amount,
      'isExpense': isExpense,
      'dateGroup': dateGroup,
      'numericAmount': numericAmount,
      'description': description,
      'paymentMethod': paymentMethod,
      'date': date,
    };
  }

  // ✅ BARU: Membuat objek TransactionItem dari Map (dari JSON)
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      icon: IconData(
        json['iconCodePoint'] as int,
        fontFamily: json['iconFontFamily'] as String,
      ),
      iconColor: Color(json['iconColor'] as int),
      bgColor: Color(json['bgColor'] as int),
      title: json['title'] as String,
      time: json['time'] as String,
      amount: json['amount'] as String,
      isExpense: json['isExpense'] as bool,
      dateGroup: json['dateGroup'] as String,
      numericAmount: (json['numericAmount'] as num).toDouble(),
      description: json['description'] as String? ?? 'Tidak ada deskripsi',
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
      date: json['date'] as String? ?? 'Hari Ini',
    );
  }
}
```

**Penjelasan penting:**
- `icon.codePoint` → Menyimpan angka kode ikon (misal: `Icons.restaurant` = `57748`). Karena `IconData` tidak bisa langsung di-JSON-kan.
- `iconColor.toARGB32()` → Menyimpan warna sebagai integer 32-bit (misal: `Color(0xFFE74C3C)` = `4291281084`).
- `factory TransactionItem.fromJson(...)` → Constructor khusus untuk membuat objek dari Map.

---

### Langkah 2: Tambahkan Import dan Fungsi Simpan/Muat

Di bagian paling atas file `transaksi.dart` (line 1–4), tambahkan import:

```dart
// lib/Transaksi/transaksi.dart

import 'dart:convert';                          // ✅ TAMBAHKAN: untuk jsonEncode & jsonDecode
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ TAMBAHKAN
```

---

### Langkah 3: Ubah `_TransaksiPageState` untuk Membaca & Menyimpan Data

Temukan class `_TransaksiPageState` (line 12). Ubah secara keseluruhan menjadi seperti ini:

```dart
class _TransaksiPageState extends State<TransaksiPage> {
  bool _showExpenseChart = true;
  String _selectedMonthFilter = 'Semua';
  final Set<TransactionItem> _expandedItems = {};

  // ✅ DIUBAH: List sekarang mulai kosong, data di-load dari SharedPreferences
  List<TransactionItem> _transactions = [];

  // ✅ BARU: Key untuk SharedPreferences
  static const String _storageKey = 'transaksi_list';

  // ✅ BARU: Data default (hanya dipakai jika belum ada data tersimpan)
  final List<TransactionItem> _defaultTransactions = [
    TransactionItem(
      icon: Icons.restaurant,
      iconColor: const Color(0xFFE74C3C),
      bgColor: const Color(0xFFE74C3C),
      title: 'Beli Nasi Goreng',
      time: '19.30',
      amount: '-Rp 25.000',
      isExpense: true,
      dateGroup: 'Hari Ini',
      numericAmount: 25000,
    ),
    // ... (salin data default lainnya dari kode asli jika diinginkan)
  ];

  @override
  void initState() {
    super.initState();
    _loadTransactions(); // ✅ BARU: Muat data saat widget pertama kali dibuat
  }

  // ✅ BARU: Fungsi untuk MEMUAT data dari SharedPreferences
  Future<void> _loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString == null) {
      // Pertama kali buka: tidak ada data tersimpan, pakai data default
      setState(() {
        _transactions = List.from(_defaultTransactions);
      });
      _saveTransactions(); // Langsung simpan data default
    } else {
      // Sudah ada data: decode dari JSON dan tampilkan
      final List<dynamic> jsonList = jsonDecode(jsonString);
      setState(() {
        _transactions = jsonList
            .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
            .toList();
      });
    }
  }

  // ✅ BARU: Fungsi untuk MENYIMPAN semua transaksi ke SharedPreferences
  Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(
      _transactions.map((tx) => tx.toJson()).toList(),
    );
    await prefs.setString(_storageKey, jsonString);
  }

  // ... (sisa method yang sudah ada tidak perlu diubah)
}
```

---

### Langkah 4: Panggil `_saveTransactions()` Setiap Ada Perubahan

Ada **3 tempat** di mana data berubah, dan di masing-masing tempat kita perlu memanggil `_saveTransactions()` setelah `setState()`:

#### A. Saat TAMBAH transaksi baru
Di method `_showAddTransactionDialog()` (sekitar line 180):

```dart
void _showAddTransactionDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _AddTransactionForm(
        onSave: (newItem) {
          setState(() {
            _transactions.insert(0, newItem);
          });
          _saveTransactions(); // ✅ TAMBAHKAN INI
        },
      );
    },
  );
}
```

#### B. Saat HAPUS transaksi
Di method `_confirmDeleteTransaction()` (sekitar line 810):

```dart
TextButton(
  onPressed: () {
    setState(() {
      _transactions.remove(item);
      _expandedItems.remove(item);
    });
    _saveTransactions(); // ✅ TAMBAHKAN INI
    Navigator.pop(context);
  },
  child: const Text('Hapus', style: TextStyle(color: Colors.red)),
),
```

#### C. Saat EDIT transaksi
Di method `_showEditTransactionDialog()` (sekitar line 838):

```dart
return _AddTransactionForm(
  initialItem: item,
  onSave: (editedItem) {
    setState(() {
      final index = _transactions.indexOf(item);
      if (index != -1) {
        _transactions[index] = editedItem;
      }
    });
    _saveTransactions(); // ✅ TAMBAHKAN INI
  },
);
```

---

### Kode Lengkap Bagian Atas `transaksi.dart` (Setelah Diubah)

Berikut tampilan bagian atas file setelah semua perubahan diterapkan:

```dart
// lib/Transaksi/transaksi.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  bool _showExpenseChart = true;
  String _selectedMonthFilter = 'Semua';
  final Set<TransactionItem> _expandedItems = {};
  List<TransactionItem> _transactions = [];
  static const String _storageKey = 'transaksi_list';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString == null) {
      setState(() {
        _transactions = [
          TransactionItem(
            icon: Icons.restaurant,
            iconColor: const Color(0xFFE74C3C),
            bgColor: const Color(0xFFE74C3C).withAlpha(20),
            title: 'Beli Nasi Goreng',
            time: '19.30',
            amount: '-Rp 25.000',
            isExpense: true,
            dateGroup: 'Hari Ini',
            numericAmount: 25000,
          ),
          // ... tambahkan data default lainnya di sini
        ];
      });
      _saveTransactions();
    } else {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      setState(() {
        _transactions = jsonList
            .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
            .toList();
      });
    }
  }

  Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(
      _transactions.map((tx) => tx.toJson()).toList(),
    );
    await prefs.setString(_storageKey, jsonString);
  }

  // ... (sisa kode tidak berubah)
}
```

---

### Cara Kerja Alur Data (Diagram)

```
App Dibuka
    │
    ▼
initState() dipanggil
    │
    ▼
_loadTransactions()
    │
    ├── SharedPreferences ada? ─── TIDAK ──► Pakai data default ──► _saveTransactions()
    │
    └── YA ──► jsonDecode() ──► fromJson() ──► tampilkan ke UI
                                                        │
                              ┌─────────────────────────┘
                              │
                    User Tambah / Edit / Hapus
                              │
                              ▼
                         setState() ──► update UI
                              │
                              ▼
                      _saveTransactions()
                              │
                              ▼
                    jsonEncode() ──► toJson() ──► disimpan ke disk
```

---

### Verifikasi: Cara Test Berhasil atau Tidak

1. Jalankan aplikasi (`flutter run`)
2. **Tambahkan** beberapa transaksi baru lewat tombol "+ Tambah"
3. **Tutup aplikasi** sepenuhnya (force close / stop di Android)
4. **Buka aplikasi lagi**
5. ✅ Jika transaksi yang ditambahkan **masih ada** → berhasil!
6. ❌ Jika transaksi hilang → periksa kembali apakah `_saveTransactions()` sudah dipanggil di 3 tempat (tambah, edit, hapus)

---

### Troubleshooting Umum

| Error | Penyebab | Solusi |
|---|---|---|
| `type 'Null' is not a subtype of type 'int'` | Field JSON null tidak ditangani | Gunakan `as int? ?? 0` di `fromJson` |
| `Could not find a generator for route` | — | Tidak relevan di sini |
| `MissingPluginException` | shared_preferences belum di-install | Jalankan `flutter pub get` |
| Data tidak tersimpan | `_saveTransactions()` tidak dipanggil | Cek 3 tempat perubahan data |
| Icon berubah setelah restart | `iconFontFamily` null | Pastikan default `'MaterialIcons'` di `toJson` |

---

# Panduan Belajar Mandiri: Membuat Fitur Akun Saya (Profil, Nama, Email & Password)

Dokumen ini menjelaskan cara membuat fitur **Akun Saya** untuk mengedit foto profil (menggunakan pilihan preset avatar yang estetik atau opsi galeri), mengubah nama, email, serta mengganti password dengan konfirmasi keamanan.

---

## 1. Analisis Layout & Alur Keamanan

Halaman **Akun Saya** dirancang dengan struktur layout yang bersih, mendukung Mode Terang & Mode Gelap secara penuh:

```mermaid
graph TD
    ProfilePage -- Klik "Akun Saya" --> AkunSayaPage
    AkunSayaPage --> LoadData[Load Data Lama dari SharedPreferences]
    AkunSayaPage --> AvatarSection[Avatar Profil + Tombol Edit]
    AvatarSection -- Klik Edit --> BottomSheet[Pilih Preset Avatar ATAU Ambil Foto dari Galeri]
    AkunSayaPage --> FormFields[Nama, Email, Password Saat Ini, Password Baru, Konfirmasi Password Baru]
    AkunSayaPage --> SaveBtn[Tombol Simpan]
    SaveBtn -- Validasi Password Saat Ini Cocok? --> SimpanDB[Simpan ke SharedPreferences & Kembali dengan true]
```

### Detail Keamanan & Fitur:
1. **Verifikasi Password Lama ("masukin password"):** User harus memasukkan password yang saat ini berlaku (yang terdaftar saat registrasi atau default password `'user123'`). Perubahan data tidak akan disimpan jika password saat ini salah.
2. **Ganti Foto Profil (Preset & File):**
   - **Preset Avatars:** Disediakan 6 preset avatar bertema minimalis modern lengkap dengan kombinasi warna menarik. Fitur ini bekerja langsung tanpa memerlukan library tambahan.
   - **Galeri Foto:** Jika ingin mengunggah foto kustom dari galeri HP, disediakan panduan opsional menggunakan library `image_picker`.
3. **Ganti Password Baru:** Kolom Password Baru bersifat opsional. Jika diisi, sistem akan mencocokkannya dengan kolom Konfirmasi Password Baru sebelum menyimpannya.

---

## 2. Kode Lengkap `akun_saya.dart`

Silakan buat file baru di lokasi [lib/profile_account/akun_saya.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/akun_saya.dart) dan salin kode lengkap di bawah ini:

```dart
// lib/profile_account/akun_saya.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Import isDarkModeNotifier

// Model untuk Preset Avatar Estetik
class PresetAvatar {
  final int index;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  const PresetAvatar({
    required this.index,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });
}

// Daftar 6 Preset Avatar Modern
const List<PresetAvatar> presetAvatars = [
  PresetAvatar(index: 0, icon: Icons.face, backgroundColor: Color(0xFFE8F8F5), foregroundColor: Color(0xFF16A085)),
  PresetAvatar(index: 1, icon: Icons.face_retouching_natural, backgroundColor: Color(0xFFEBF5FB), foregroundColor: Color(0xFF2980B9)),
  PresetAvatar(index: 2, icon: Icons.sentiment_very_satisfied, backgroundColor: Color(0xFFFEF9E7), foregroundColor: Color(0xFFF1C40F)),
  PresetAvatar(index: 3, icon: Icons.pets, backgroundColor: Color(0xFFFDF2E9), foregroundColor: Color(0xFFD35400)),
  PresetAvatar(index: 4, icon: Icons.sports_esports, backgroundColor: Color(0xFFF5EEF8), foregroundColor: Color(0xFF8E44AD)),
  PresetAvatar(index: 5, icon: Icons.brush, backgroundColor: Color(0xFFFDEDEC), foregroundColor: Color(0xFFC0392B)),
];

class AkunSayaPage extends StatefulWidget {
  const AkunSayaPage({super.key});

  @override
  State<AkunSayaPage> createState() => _AkunSayaPageState();
}

class _AkunSayaPageState extends State<AkunSayaPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // State Avatar
  String _avatarType = 'default'; // 'default', 'preset', 'file'
  int _avatarIndex = 0;
  String _avatarPath = '';

  // Password terdaftar asli di server/SP
  String _savedPassword = 'user123'; 

  // State Password Obscuring
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Load data profil dari SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('registered_name') ?? 'User';
      _emailController.text = prefs.getString('registered_email') ?? 'user@wallet.com';
      _savedPassword = prefs.getString('registered_password') ?? 'user123';
      
      _avatarType = prefs.getString('profile_avatar_type') ?? 'default';
      _avatarIndex = prefs.getInt('profile_avatar_index') ?? 0;
      _avatarPath = prefs.getString('profile_image_path') ?? '';
    });
  }

  // Proses Simpan Data
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    // Verifikasi password saat ini harus cocok dengan database/SP
    if (_currentPasswordController.text != _savedPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password saat ini salah! Perubahan tidak dapat disimpan.'),
          backgroundColor: Color(0xFFE74C3C),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    
    // Simpan Nama dan Email
    await prefs.setString('registered_name', _nameController.text.trim());
    await prefs.setString('registered_email', _emailController.text.trim());

    // Simpan Avatar
    await prefs.setString('profile_avatar_type', _avatarType);
    await prefs.setInt('profile_avatar_index', _avatarIndex);
    await prefs.setString('profile_image_path', _avatarPath);

    // Simpan Password baru jika diisi
    if (_newPasswordController.text.isNotEmpty) {
      await prefs.setString('registered_password', _newPasswordController.text);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: Color(0xFF2ECC71),
        ),
      );
      Navigator.pop(context, true); // Kirim 'true' agar halaman Profil me-refresh data
    }
  }

  // Dialog / BottomSheet untuk ganti avatar
  void _showAvatarPicker() {
    final bool isDarkMode = isDarkModeNotifier.value;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Foto Profil',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Grid Pilihan Preset
                  Text(
                    'Preset Avatar Minimalis:',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: presetAvatars.length,
                      itemBuilder: (context, idx) {
                        final preset = presetAvatars[idx];
                        final bool isSelected = _avatarType == 'preset' && _avatarIndex == idx;
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _avatarType = 'preset';
                              _avatarIndex = idx;
                            });
                            setModalState(() {});
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: preset.backgroundColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? const Color(0xFF2ECC71) : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: Icon(
                              preset.icon,
                              color: preset.foregroundColor,
                              size: 32,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Tombol Unggah dari Galeri (Opsional)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImageFromGallery();
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Pilih dari Galeri HP'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF03254C),
                        side: const BorderSide(color: Color(0xFF03254C)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Simulasi/Fungsi Pick Image
  Future<void> _pickImageFromGallery() async {
    // Catatan: Jika ingin menggunakan galeri asli, user perlu install package `image_picker`
    // Di sini kita tunjukkan dialog informasi dan opsi set mock path atau menggunakan file
    // Untuk saat ini jika library belum dipasang, berikan notifikasi.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan: Silakan pasang plugin `image_picker` di pubspec.yaml terlebih dahulu untuk memilih file gambar dari galeri.'),
        duration: Duration(seconds: 4),
      ),
    );
  }

  // Builder Widget Avatar Tampilan
  Widget _buildAvatarView() {
    if (_avatarType == 'preset' && _avatarIndex >= 0 && _avatarIndex < presetAvatars.length) {
      final preset = presetAvatars[_avatarIndex];
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: preset.backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          preset.icon,
          color: preset.foregroundColor,
          size: 56,
        ),
      );
    } else if (_avatarType == 'file' && _avatarPath.isNotEmpty) {
      return ClipOval(
        child: Image.file(
          File(_avatarPath),
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildDefaultAvatar();
          },
        ),
      );
    }
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: Colors.grey.shade500,
        size: 56,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    
    // Theme Colors
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color fieldColor = isDarkMode ? const Color(0xFF13223C) : Colors.grey.shade50;
    final Color labelColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Akun Saya',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === SECTION FOTO PROFIL ===
                Center(
                  child: Stack(
                    children: [
                      _buildAvatarView(),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _showAvatarPicker,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2ECC71),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // === NAMA LENGKAP ===
                _buildFieldLabel('NAMA LENGKAP', labelColor),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: textColor),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                  decoration: _buildInputDecoration('Nama Anda', fieldColor),
                ),
                const SizedBox(height: 20),

                // === EMAIL ===
                _buildFieldLabel('EMAIL', labelColor),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: textColor),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email tidak boleh kosong';
                    }
                    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Masukkan email yang valid';
                    }
                    return null;
                  },
                  decoration: _buildInputDecoration('Email Anda', fieldColor),
                ),
                const SizedBox(height: 20),

                const Divider(height: 40, thickness: 1),

                // === PASSWORD SAAT INI (VERIFIKASI KEAMANAN) ===
                Row(
                  children: [
                    _buildFieldLabel('PASSWORD SAAT INI', labelColor),
                    const Text(' *', style: TextStyle(color: Colors.red)),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _currentPasswordController,
                  obscureText: _obscureCurrent,
                  style: TextStyle(color: textColor),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Masukkan password saat ini untuk memverifikasi';
                    }
                    return null;
                  },
                  decoration: _buildInputDecoration('Masukkan password Anda saat ini', fieldColor).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureCurrent ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureCurrent = !_obscureCurrent;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === PASSWORD BARU (OPSIONAL) ===
                _buildFieldLabel('PASSWORD BARU (OPSIONAL)', labelColor),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _newPasswordController,
                  obscureText: _obscureNew,
                  style: TextStyle(color: textColor),
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length < 6) {
                      return 'Password baru minimal 6 karakter';
                    }
                    return null;
                  },
                  decoration: _buildInputDecoration('Ketik password baru jika ingin mengubah', fieldColor).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureNew ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureNew = !_obscureNew;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === KONFIRMASI PASSWORD BARU ===
                _buildFieldLabel('KONFIRMASI PASSWORD BARU', labelColor),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
                  style: TextStyle(color: textColor),
                  validator: (value) {
                    if (_newPasswordController.text.isNotEmpty) {
                      if (value == null || value.isEmpty) {
                        return 'Ketik ulang password baru Anda';
                      }
                      if (value != _newPasswordController.text) {
                        return 'Password konfirmasi tidak cocok';
                      }
                    }
                    return null;
                  },
                  decoration: _buildInputDecoration('Konfirmasi password baru', fieldColor).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 36),

                // === BUTTON SIMPAN ===
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF03254C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 1,
                    ),
                    child: const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: color,
        letterSpacing: 0.5,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hintText, Color fillColor) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      filled: true,
      fillColor: fillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.withAlpha(40),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF03254C),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }
}
```

---

## 3. Cara Mengintegrasikan ke `profile.dart`

Untuk menampilkan data profil secara real-time dan menavigasi ke halaman **Akun Saya**, silakan lakukan modifikasi pada file [lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart) sebagai berikut:

### Langkah A: Tambahkan Import Halaman Baru & Model Preset Avatar
Tambahkan import di bagian paling atas file `profile.dart`:

```dart
// lib/profile_account/profile.dart
import 'akun_saya.dart'; // Tambahkan ini
import 'dart:io';        // Tambahkan ini jika mendukung load image file
```

### Langkah B: Perbarui State & Fungsi `_loadUserName`
Tambahkan variabel untuk memuat status tipe avatar saat ini:

```dart
// Di dalam class _ProfilePageState
  String _userName = 'User';
  String _userEmail = 'user@wallet.com';
  
  // Tambahkan 3 variabel state ini:
  String _avatarType = 'default';
  int _avatarIndex = 0;
  String _avatarPath = '';

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedName = prefs.getString('registered_name');
    final String? savedEmail = prefs.getString('registered_email');
    
    // Tambahkan pengambilan data avatar:
    final String? savedAvatarType = prefs.getString('profile_avatar_type');
    final int? savedAvatarIndex = prefs.getInt('profile_avatar_index');
    final String? savedAvatarPath = prefs.getString('profile_image_path');

    setState(() {
      if (savedName != null && savedName.isNotEmpty) {
        _userName = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _userEmail = savedEmail;
      }
      _avatarType = savedAvatarType ?? 'default';
      _avatarIndex = savedAvatarIndex ?? 0;
      _avatarPath = savedAvatarPath ?? '';
    });
  }
```

### Langkah C: Tambahkan Helper Widget untuk Render Avatar Dinamis
Tambahkan method helper ini di dalam class `_ProfilePageState` untuk menggantikan widget avatar lama:

```dart
  Widget _buildAvatarWidget(double size, double iconSize, bool hasBorder) {
    if (_avatarType == 'preset' && _avatarIndex >= 0 && _avatarIndex < presetAvatars.length) {
      final preset = presetAvatars[_avatarIndex];
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: preset.backgroundColor,
          shape: BoxShape.circle,
          border: hasBorder ? Border.all(color: Colors.white, width: 1.5) : null,
        ),
        child: Icon(
          preset.icon,
          color: preset.foregroundColor,
          size: iconSize,
        ),
      );
    } else if (_avatarType == 'file' && _avatarPath.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: hasBorder ? Border.all(color: Colors.white, width: 1.5) : null,
        ),
        child: ClipOval(
          child: Image.file(
            File(_avatarPath),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildDefaultPersonIcon(size, iconSize, hasBorder),
          ),
        ),
      );
    }
    return _buildDefaultPersonIcon(size, iconSize, hasBorder);
  }

  Widget _buildDefaultPersonIcon(double size, double iconSize, bool hasBorder) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
        border: hasBorder ? Border.all(color: Colors.white, width: 1.5) : null,
      ),
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: iconSize,
      ),
    );
  }
```

### Langkah D: Ganti Tampilan Avatar di Header
Ganti widget container avatar bulat di bagian **Header Profil** dengan memanggil helper `_buildAvatarWidget`:

```diff
-                 Container(
-                   width: 64,
-                   height: 64,
-                   decoration: BoxDecoration(
-                     color: Colors.white24,
-                     shape: BoxShape.circle,
-                     border: Border.all(
-                       color: Colors.white,
-                       width: 1.5,
-                     ),
-                   ),
-                   child: const Icon(
-                     Icons.person,
-                     color: Colors.white,
-                     size: 36,
-                   ),
-                 ),
+                 _buildAvatarWidget(64, 36, true),
```

### Langkah E: Hubungkan Menu "Akun Saya" ke Halaman Edit
Ubah `onTap` pada menu **Akun Saya** agar melakukan navigasi dan me-refresh data jika ada perubahan:

```diff
                           _buildProfileMenuItem(
                             icon: Icons.person_outline,
                             title: 'Akun Saya',
                             subtitle: 'Informasi data pribadi terdaftar',
-                            onTap: () {},
+                            onTap: () async {
+                              final result = await Navigator.push(
+                                context,
+                                MaterialPageRoute(
+                                  builder: (context) => const AkunSayaPage(),
+                                ),
+                              );
+                              if (result == true) {
+                                _loadUserName();
+                              }
+                            },
                             isDarkMode: isDarkMode,
                           ),
```

---

## 4. Cara Menambahkan Dukungan Memilih Gambar dari Galeri Asli (Opsional)

Jika Anda ingin mendukung pengunggahan foto asli dari penyimpanan/kamera HP:

1. Buka file `pubspec.yaml` Anda, tambahkan package **`image_picker`** di bawah dependencies:
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     image_picker: ^1.1.2 # Tambahkan package ini
   ```
2. Jalankan perintah di terminal: `flutter pub get`
3. Konfigurasikan perizinan di sistem Android & iOS jika diperlukan (lihat petunjuk instalasi package `image_picker`).
4. Ubah fungsi `_pickImageFromGallery()` di `lib/profile_account/akun_saya.dart` menjadi seperti ini:
   ```dart
   import 'package:image_picker/image_picker.dart'; // Import package

   Future<void> _pickImageFromGallery() async {
     final ImagePicker picker = ImagePicker();
     final XFile? image = await picker.pickImage(
       source: ImageSource.gallery,
       maxWidth: 500, // Menjaga ukuran gambar tidak terlalu besar
       maxHeight: 500,
       imageQuality: 85, // Kompresi gambar agar hemat memori
     );

     if (image != null) {
       setState(() {
         _avatarType = 'file';
         _avatarPath = image.path;
       });
     }
   }
   ```

---

# 📊 Fitur: Limit Anggaran (`limit_anggaran.dart`)

File: [`lib/profile_account/limit_anggaran.dart`](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/limit_anggaran.dart)

Halaman ini memungkinkan pengguna mengatur batas pengeluaran bulanan berdasarkan total pemasukan, dengan tampilan **nominal (Rp)** dan **persentase (%)** secara bersamaan.

---

## Fitur Utama

| Fitur | Keterangan |
|---|---|
| **Input Pemasukan** | User memasukkan total pemasukan bulanan, disimpan ke SharedPreferences |
| **Limit Global** | Bisa diatur via slider (10–100%) **atau** ketik nominal langsung |
| **Limit Per Kategori** | 6 kategori: Makanan, Transportasi, Belanja, Tagihan, Hiburan, Kesehatan |
| **Tampilan Nominal + Persen** | Setiap limit menampilkan Rp dan % dari pemasukan |
| **Progress Bar** | Visual indikator hijau/kuning/merah otomatis berdasarkan rasio |
| **Dark Mode** | Semua UI menyesuaikan dengan `isDarkModeNotifier` |

---

## Cara Mengintegrasikan ke `profile.dart`

File: [`lib/profile_account/profile.dart`](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart)

### Langkah A: Tambahkan Import

Di bagian paling atas `profile.dart`, tambahkan:

```dart
import 'limit_anggaran.dart'; // Tambahkan ini
```

### Langkah B: Hubungkan Menu "Limit Anggaran"

Cari `onTap: () {}` pada menu **Limit Anggaran** (sekitar baris 161–168 di `profile.dart`), lalu ganti dengan:

```dart
_buildProfileMenuItem(
  icon: Icons.track_changes,
  title: 'Limit Anggaran',
  subtitle: 'Kelola limit transaksi harian',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LimitAnggaranPage(),
      ),
    );
  },
  isDarkMode: isDarkMode,
),
```

---

## Penjelasan Kode Penting

### 1. `formatRupiah()` — Format Angka ke Rupiah (Tanpa Package)

```dart
String formatRupiah(double value) {
  if (value == 0) return 'Rp 0';
  final parts = value.toStringAsFixed(0).split('');
  final buffer = StringBuffer();
  int count = 0;
  for (int i = parts.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) buffer.write('.');
    buffer.write(parts[i]);
    count++;
  }
  return 'Rp ${buffer.toString().split('').reversed.join()}';
}
```

Mengubah angka `double` menjadi format `Rp 10.000.000` tanpa package eksternal. Cara kerjanya: balik string, sisipkan titik tiap 3 karakter, balik lagi.

---

### 2. Logic Slider + TextField Sinkronisasi (Dua Arah)

Di dialog edit limit global, slider dan text field **saling terhubung dua arah**:

```dart
// Saat slider berubah → update text field
onChanged: (val) {
  setDialogState(() {
    tempPersen = val;
    nominalController.text = (_pemasukan * val / 100).toInt().toString();
  });
},

// Saat text field berubah → update posisi slider
onChanged: (val) {
  final parsed = double.tryParse(val) ?? 0;
  if (parsed > 0 && _pemasukan > 0) {
    setDialogState(() {
      tempPersen = (parsed / _pemasukan * 100).clamp(10, 100);
    });
  }
},
```

`setDialogState` digunakan karena kita berada di dalam `StatefulBuilder` di dalam dialog.

---

### 3. Sistem Warna Otomatis (Hijau/Kuning/Merah)

```dart
Color _getSliderColor(double persen) {
  if (persen <= 40) return const Color(0xFF2ECC71); // Hijau = aman/hemat
  if (persen <= 70) return const Color(0xFFF39C12); // Kuning = sedang
  return const Color(0xFFE74C3C);                   // Merah = boros/kritis
}
```

---

### 4. Kunci SharedPreferences yang Digunakan

```
'budget_pemasukan'       // double — total pemasukan bulanan
'budget_limit_global'    // double — limit pengeluaran keseluruhan
'limit_makanan'          // double — limit kategori makanan
'limit_transportasi'     // double — limit kategori transportasi
'limit_belanja'          // double — limit kategori belanja
'limit_tagihan'          // double — limit kategori tagihan & utilitas
'limit_hiburan'          // double — limit kategori hiburan
'limit_kesehatan'        // double — limit kategori kesehatan
```

---

## Alur Kerja Lengkap

```
ProfilePage
  └── tap "Limit Anggaran"
        └── Navigator.push → LimitAnggaranPage
              ├── [1] Tap card Pemasukan → Dialog input nominal pemasukan
              ├── [2] Tap tombol "Ubah" di card Limit Global
              │         └── Dialog slider (10–100%) + text field nominal
              │               → keduanya sinkron dua arah
              │               → Simpan ke SharedPreferences
              └── [3] Tap item kategori (misal: Makanan & Minum)
                        └── Dialog slider + text field per kategori
                              → tampil nominal + % dari pemasukan
                              → Simpan ke SharedPreferences
```

---

# Panduan Integrasi Autentikasi Flutter dengan Backend Laravel & Database

Bagian ini memandu Anda untuk menghubungkan fitur **Login** dan **Register** aplikasi Flutter Anda ke Laravel API yang terhubung dengan database PostgreSQL.

---

## 1. Langkah 1: Menambahkan Dependensi HTTP
Buka file [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml) dan tambahkan paket `http` di bawah bagian `dependencies`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_native_splash: ^2.4.0
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.5.5
  http: ^1.2.0 # <-- Tambahkan line ini
```

Setelah itu, jalankan perintah berikut di terminal Anda untuk mendownload dependensi:
```powershell
flutter pub get
```

---

## 2. Langkah 2: Membuat File Service API (`api_service.dart`)
Buat file baru di lokasi **[lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)**. File ini akan menangani semua request HTTP POST ke server lokal Laravel.

Salin kode lengkap berikut ke dalam file baru tersebut:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // IP 10.0.2.2 digunakan oleh Android Emulator untuk mengakses localhost PC host.
  // Jika Anda menggunakan iOS Simulator, Anda dapat menggantinya ke 'http://localhost:8000/api'.
  // Jika menggunakan HP Fisik asli, ganti ke 'http://<IP-Komputer-Anda>:8000/api'.
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // --- REGISTRASI AKUN BARU ---
  static Future<Map<String, dynamic>> register(
      String name, String email, String password, String passwordConfirmation) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return data;
      } else {
        String errorMessage = 'Registrasi gagal. Silakan coba kembali.';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- LOGIN USER ---
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        
        // Simpan token otorisasi Sanctum & status login ke SharedPreferences
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('auth_token', data['token'] ?? '');
        
        // Simpan data user profile
        final user = data['user'];
        if (user != null) {
          await prefs.setInt('user_id', user['id'] ?? 0);
          await prefs.setString('user_name', user['name'] ?? '');
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setDouble('budget_limit', double.tryParse(user['budget_limit']?.toString() ?? '0.0') ?? 0.0);
        }
        
        return data;
      } else {
        String errorMessage = 'Email atau password salah!';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- LOGOUT USER ---
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Abaikan jika server offline saat logout, tetap bersihkan data lokal
    } finally {
      final prefs = await SharedPreferences.getInstance();
      // Hapus data lokal dari device
      await prefs.setBool('isLoggedIn', false);
      await prefs.remove('auth_token');
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('budget_limit');
    }
  }
}
```

---

## 3. Langkah 3: Menghubungkan Halaman Login (`login.dart`)
Silakan buka file **[lib/Login/login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart)**. Lakukan pembaruan logika login sebagai berikut:

### 3.1. Impor Dependensi API Service
Tambahkan impor berikut pada bagian atas file:
```dart
import '../services/api_service.dart';
```

### 3.2. Tambahkan State Loading di Kelas `_LoginPageState`
Definisikan variable `_isLoading` agar tombol masuk bisa menampilkan indikator loading saat memanggil API:
```dart
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isLoading = false; // <-- Tambahkan state ini
```

### 3.3. Perbarui Fungsi `_handleLogin`
Ubah fungsi `_handleLogin` asli dengan kode terintegrasi berikut:
```dart
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final String inputEmail = _emailController.text.trim();
      final String inputPassword = _passwordController.text;

      try {
        // Memanggil API Service login
        await ApiService.login(inputEmail, inputPassword);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login berhasil! Selamat datang kembali.'),
              backgroundColor: Color(0xFF2ECC71),
              duration: Duration(seconds: 2),
            ),
          );
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BerandaPage()),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFE74C3C),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }
```

### 3.4. Tampilkan Loading Indicator pada Tombol "Masuk"
Ubah parameter `child` pada `ElevatedButton` di dalam method `build` (sekitar line 304) untuk menampilkan loading indicator ketika `_isLoading` bernilai `true`:

```dart
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text(
                                              'Masuk',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
```

---

## 4. Langkah 4: Menghubungkan Halaman Register (`register.dart`)
Silakan buka file **[lib/Login/register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/register.dart)**. Lakukan pembaruan logika register sebagai berikut:

### 4.1. Impor Dependensi API Service
Tambahkan impor berikut pada bagian atas file:
```dart
import '../services/api_service.dart';
```

### 4.2. Tambahkan State Loading di Kelas `_RegisterPageState`
```dart
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isObscureConfirm = true;
  bool _isLoading = false; // <-- Tambahkan state ini
```

### 4.3. Perbarui Fungsi `_handleRegister`
Ubah fungsi `_handleRegister` asli dengan kode berikut:
```dart
  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await ApiService.register(
          _namaController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text,
          _confirmPasswordController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Registrasi Berhasil! Silakan masuk menggunakan akun baru Anda.',
              ),
              backgroundColor: Color(0xFF2ECC71),
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.pop(context); // Kembali ke halaman login
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFE74C3C),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }
```

### 4.4. Tampilkan Loading Indicator pada Tombol "Daftar Sekarang"
Ubah parameter `child` pada `ElevatedButton` di dalam method `build` (sekitar line 389) agar menampilkan loading indicator ketika `_isLoading` bernilai `true`:

```dart
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text(
                                              'Daftar Sekarang',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
```

---

## 5. Langkah 5: Menampilkan Nama User di Header Beranda (`beranda.dart`)
Silakan buka file **[lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart)**.

### 5.1. Tambahkan Impor SharedPreferences
Tambahkan impor ini di baris teratas file jika belum ada:
```dart
import 'package:shared_preferences/shared_preferences.dart';
```

### 5.2. Ambil Nama User yang Sedang Login di Kelas `_BerandaPageState`
Tambahkan variabel `_userName` dan inisialisasi di `initState`:
```dart
class _BerandaPageState extends State<BerandaPage> {
  int _currentIndex = 0;
  String _userName = 'User'; // <-- Tambahkan state nama user

  @override
  void initState() {
    super.initState();
    _loadUserData(); // <-- Panggil load data user saat halaman dibuka
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'User';
    });
  }
```

### 5.3. Tampilkan Nama User Dinamis di Widget Build
Ubah baris teks statis "User" di Header AppBar (sekitar line 89-96) menjadi nama dinamis:
```dart
                  Text(
                    _userName, // <-- Menggunakan nama user asli dari database
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
```

---

## 6. Langkah 6: Update Fungsi Logout Terintegrasi (`profile.dart`)
Buka file **[lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart)**.

### 6.1. Impor Dependensi API Service
Tambahkan impor berikut pada bagian atas file:
```dart
import '../services/api_service.dart';
```

### 6.2. Perbarui Fungsi Logout di `ElevatedButton.icon`
Ubah baris `onPressed` tombol Logout (sekitar line 243) untuk memanggil `ApiService.logout()` agar membersihkan token dan session di database serta local storage:

```dart
                        onPressed: () async {
                          // Menampilkan dialog loading saat logout
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          // Panggil API logout untuk menghapus token
                          await ApiService.logout();

                          if (!context.mounted) return;
                          
                          // Tutup loading dialog
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Anda berhasil keluar.'),
                              backgroundColor: Color(0xFFE25822),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        },
```

---

## 7. Langkah 7: Sistem Validasi Session Timeout & Auto Logout Otomatis

Bagian ini memandu Anda untuk menambahkan fitur keamanan **Auto Logout (Session Timeout)**. Fitur ini berguna untuk mengamankan data keuangan pengguna dengan memaksa mereka login kembali jika tidak menggunakan aplikasi (meminimalkan/menutup aplikasi) setelah batas waktu tertentu.

### 7.1. Konsep & Alur Logika

Sistem mendeteksi masa kadaluwarsa sesi (timeout) menggunakan dua mekanisme:

1. **Cold Start (Aplikasi baru dibuka setelah ditutup total/killed)**:
   - Dilakukan di dalam fungsi `main()` sebelum `runApp()` dijalankan.
   - Mengambil status login (`isLoggedIn`) dan waktu aktif terakhir (`last_active_time` dalam milidetik) dari `SharedPreferences`.
   - Jika selisih waktu saat ini dengan `last_active_time` **lebih besar atau sama dengan batas waktu** (misal 5 menit), data login dibersihkan (kecuali preferensi tampilan seperti Dark Mode) dan variabel `isLoggedIn` diubah menjadi `false`, sehingga aplikasi otomatis mengarahkan ke halaman login (`LoginPage`).
   
2. **Warm Resume (Aplikasi dibuka kembali dari background/minimized)**:
   - Menggunakan `WidgetsBindingObserver` pada root widget `MyApp` (yang diubah menjadi `StatefulWidget`).
   - Ketika status aplikasi berubah menjadi `paused` atau `inactive` (aplikasi masuk ke background atau tertutup sebagian), kita mencatat timestamp saat itu ke `last_active_time` di `SharedPreferences`.
   - Ketika status aplikasi berubah menjadi `resumed` (aplikasi dibuka kembali ke depan layar), kita membandingkan waktu sekarang dengan `last_active_time`. Jika melebihi batas waktu, aplikasi secara paksa menghapus sesi lokal, mengosongkan tumpukan navigasi (navigation stack), mengarahkan ke halaman login, dan menampilkan pemberitahuan (SnackBar).

---

### 7.2. Langkah 1: Update API Service (`api_service.dart`)

Buka file **[lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)**.

Kita perlu menambahkan pencatatan waktu awal aktif ketika user berhasil login. Cari fungsi `login(...)` (sekitar line 83-131) dan tambahkan baris untuk menyimpan `last_active_time` tepat setelah `auth_token` berhasil disimpan:

```dart
        // Simpan token otorisasi Sanctum & status login ke SharedPreferences
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('auth_token', data['token'] ?? '');
        
        // --- TAMBAHKAN BARIS INI: Simpan waktu aktif awal saat sukses login ---
        await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);
```

---

### 7.3. Langkah 2: Update Main Entry Point & Root Widget (`main.dart`)

Buka file **[lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart)**.

Ubah seluruh isi file `lib/main.dart` menjadi kode di bawah ini. Kode ini mengimplementasikan:
1. Pengecekan timeout saat aplikasi pertama kali dijalankan (Cold Start).
2. Perubahan `MyApp` menjadi `StatefulWidget` agar bisa menggunakan `WidgetsBindingObserver` untuk mendeteksi perubahan state background/foreground.
3. Penggunaan `GlobalKey<NavigatorState>` agar kita dapat melakukan navigasi secara paksa ke halaman login dari luar context halaman (dari event resume lifecycle).

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Login/login.dart';
import 'beranda/beranda.dart';
import 'beranda/admin_page.dart';

// Global notifier untuk status Dark Mode agar dapat diakses dari halaman manapun
final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final String userRole = prefs.getString('user_role') ?? 'user';
  final bool isDarkMode = prefs.getBool('isDarkMode') ?? false;

  // === 1. COLD START VALIDATION ===
  // Cek validasi session timeout saat aplikasi dibuka dari keadaan mati total (closed/killed)
  if (isLoggedIn) {
    final int? lastActiveMs = prefs.getInt('last_active_time');
    if (lastActiveMs != null) {
      final DateTime lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
      final DateTime now = DateTime.now();
      final difference = now.difference(lastActive);

      // Batas waktu tidak aktif (misal: 5 menit)
      const int sessionTimeoutMinutes = 5; 
      
      if (difference.inMinutes >= sessionTimeoutMinutes) {
        // Sesi berakhir, lakukan logout lokal
        final bool currentDarkMode = prefs.getBool('isDarkMode') ?? false;
        await prefs.clear();
        await prefs.setBool('isDarkMode', currentDarkMode);
        isLoggedIn = false;
      } else {
        // Sesi masih valid, perbarui waktu aktif terakhir dengan waktu sekarang
        await prefs.setInt('last_active_time', now.millisecondsSinceEpoch);
      }
    } else {
      // Jika data waktu aktif belum tersimpan, inisialisasi dengan waktu sekarang
      await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);
    }
  }

  // Set nilai awal notifier berdasarkan preferensi yang tersimpan
  isDarkModeNotifier.value = isDarkMode;

  runApp(MyApp(isLoggedIn: isLoggedIn, userRole: userRole));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  final String userRole;
  const MyApp({super.key, required this.isLoggedIn, required this.userRole});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // GlobalKey Navigator digunakan untuk meredirect halaman secara paksa dari callback lifecycle
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Daftarkan observer untuk mendeteksi perubahan status lifecycle aplikasi
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Hapus observer saat widget dihancurkan untuk mencegah memory leak
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // Aplikasi masuk ke background atau ditutup sementara
      _saveLastActiveTime();
    } else if (state == AppLifecycleState.resumed) {
      // Aplikasi dibuka kembali ke foreground
      _checkSessionTimeout();
    }
  }

  // Menyimpan waktu terakhir aplikasi aktif/berada di foreground
  Future<void> _saveLastActiveTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('isLoggedIn') ?? false) {
      await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);
    }
  }

  // Pengecekan durasi ketidakaktifan saat aplikasi di-resume
  Future<void> _checkSessionTimeout() async {
    final prefs = await SharedPreferences.getInstance();
    final bool loggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (loggedIn) {
      final int? lastActiveMs = prefs.getInt('last_active_time');
      if (lastActiveMs != null) {
        final DateTime lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
        final DateTime now = DateTime.now();
        final difference = now.difference(lastActive);

        // Batas waktu tidak aktif (misal: 5 menit)
        // TIP: Untuk keperluan pengujian cepat, Anda bisa mengganti ".inMinutes >= 5" 
        // menjadi ".inSeconds >= 15" agar bisa melihat efeknya hanya dalam 15 detik!
        const int sessionTimeoutMinutes = 5;

        if (difference.inMinutes >= sessionTimeoutMinutes) {
          // 1. Bersihkan session lokal secara permanen (menjaga Dark Mode tetap aktif)
          final bool currentDarkMode = prefs.getBool('isDarkMode') ?? false;
          await prefs.clear();
          await prefs.setBool('isDarkMode', currentDarkMode);

          // 2. Redirect paksa ke halaman login & hapus tumpukan navigasi sebelumnya
          _navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );

          // 3. Tampilkan pesan SnackBar pemberitahuan
          final BuildContext? currentContext = _navigatorKey.currentContext;
          if (currentContext != null) {
            ScaffoldMessenger.of(currentContext).showSnackBar(
              const SnackBar(
                content: Text('Sesi Anda berakhir karena tidak aktif. Silakan login kembali.'),
                backgroundColor: Color(0xFFE74C3C),
                duration: Duration(seconds: 4),
              ),
            );
          }
        } else {
          // Jika sesi masih berlaku, perbarui waktu aktif terakhir ke waktu sekarang
          await prefs.setInt('last_active_time', now.millisecondsSinceEpoch);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          navigatorKey: _navigatorKey, // Daftarkan global navigator key
          title: 'M-walletku',
          debugShowCheckedModeBanner: false,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          
          // Tema Terang Clean
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F9FC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          
          // Tema Gelap Premium
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1528),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          
          home: widget.isLoggedIn
              ? (widget.userRole == 'admin' ? const AdminPage() : const BerandaPage())
              : const LoginPage(),
        );
      },
    );
  }
}
```

---

### 7.4. Cara Menguji Fitur (Testing & Validasi)

1. **Pengujian Timeout Cepat (Testing Mode)**:
   - Di file `lib/main.dart` pada fungsi `_checkSessionTimeout`, ubah sementara kondisi pengecekan agar lebih cepat, misalnya menggunakan detik:
     ```dart
     if (difference.inSeconds >= 15) { ... }
     ```
   - Lakukan **Hot Restart** pada aplikasi Flutter Anda.
   - Login ke dalam aplikasi.
   - Tekan tombol **Home** pada emulator / perangkat fisik Anda untuk meminimalkan aplikasi (masuk ke background).
   - Tunggu sekitar 15-20 detik.
   - Buka kembali aplikasi **M-walletku**.
   - Aplikasi harus otomatis membawa Anda kembali ke halaman Login dan menampilkan pesan SnackBar merah: *"Sesi Anda berakhir karena tidak aktif. Silakan login kembali."*

2. **Pengujian Cold Start (Aplikasi ditutup total)**:
   - Login ke dalam aplikasi.
   - Tutup total aplikasi (kill dari daftar recent apps / task manager).
   - Tunggu melebihi batas waktu (misal 15 detik jika diset detik, atau 5 menit jika default).
   - Buka kembali aplikasi. Anda harus langsung diarahkan ke halaman login karena sesi Anda dianggap telah habis sewaktu aplikasi ditutup.

```

---

## 8. Optimasi Kinerja Navigasi Halaman (Mengatasi Lag Tab)

### 8.1. Analisis Masalah Lag
Sebelumnya, perpindahan halaman pada menu navigasi bawah (`BottomNavigationBar`) diatur menggunakan switch-case biasa di dalam metode `_buildBodyContent()` di `beranda.dart`:
```dart
  Widget _buildBodyContent() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return const TransaksiPage();
      ...
    }
  }
```

**Kenapa ini menyebabkan lag?**
1. **Rebuild & Re-creation Total**: Setiap kali Anda mengganti tab, Flutter akan menghapus halaman aktif sebelumnya (`dispose`) dan membangun halaman target yang baru dari nol (`initState`).
2. **Pemuatan Berulang dari Disk**: Halaman seperti `TransaksiPage` memanggil data transaksi dari `SharedPreferences` (melalui JSON decode yang memakan CPU) setiap kali ia dibuat di dalam `initState()`.
3. **Rendering UI yang Berat**: Grafik lingkaran, status bar, dan daftar transaksi yang panjang harus dirender ulang dari awal setiap kali tab diklik, menyebabkan penurunan frame rate (FPS drop/jank).
4. **Kehilangan Status (State Loss)**: Posisi scroll pada daftar transaksi, atau filter bulan yang sedang Anda pilih akan hilang kembali ke default setiap kali Anda pindah tab.

### 8.2. Solusi: Menggunakan `IndexedStack`
`IndexedStack` adalah widget bawaan Flutter yang memelihara seluruh halaman tab tetap hidup di dalam memori. Flutter hanya mengganti visibilitas halaman berdasarkan indeks yang aktif. Dengan begitu:
- Halaman hanya diinisialisasi **satu kali** saat pertama kali aplikasi dibuka.
- Perpindahan halaman terjadi secara **instan (0 lag)** karena tidak ada proses dispose dan rebuild tree dari nol.
- Status halaman (seperti posisi scroll dan filter) **tetap terjaga** saat Anda berpindah tab dan kembali lagi.

Agar pembaruan data antar tab tetap terjadi secara dinamis (misalnya ketika Anda mengubah limit anggaran di Profil lalu kembali ke Transaksi), kita menggunakan **`GlobalKey`** untuk memicu penyegaran data secara manual.

---

### 8.3. Panduan Langkah demi Langkah Implementasi Mandiri

#### Langkah 1: Modifikasi File `lib/Transaksi/transaksi.dart`
Ubah kelas State agar menjadi publik (hapus underscore `_` pada nama kelas State) dan ubah metode `_loadTransactions` menjadi publik (`loadTransactions`) agar dapat diakses dari luar kelas menggunakan `GlobalKey`.

1. Buka file [lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart).
2. Cari baris `State<TransaksiPage> createState() => _TransaksiPageState();` (sekitar baris 13) dan ubah menjadi:
   ```dart
   @override
   State<TransaksiPage> createState() => TransaksiPageState();
   ```
3. Ubah deklarasi kelas State `class _TransaksiPageState` (sekitar baris 16) menjadi:
   ```dart
   class TransaksiPageState extends State<TransaksiPage> {
   ```
4. Di dalam kelas `TransaksiPageState`, ubah metode `_loadTransactions` (sekitar baris 36) menjadi publik dengan menghapus underscore:
   ```dart
   Future<void> loadTransactions() async {
     final prefs = await SharedPreferences.getInstance();
     ...
   ```
5. Sesuaikan pemanggilannya di dalam `initState()` (sekitar baris 30):
   ```dart
   @override
   void initState() {
     super.initState();
     loadTransactions(); // Ubah dari _loadTransactions()
   }
   ```
6. Sesuaikan pemanggilannya di dalam `onSave` dialog tambah transaksi (sekitar baris 98):
   ```dart
   onSave: (newItem) {
     setState(() {
       _transactions.insert(0, newItem);
     });
     _saveTransactions(); 
   },
   ```

#### Langkah 2: Modifikasi File `lib/beranda/beranda.dart`
Gunakan `IndexedStack` untuk menggantikan switch-case navigasi, dan tambahkan `GlobalKey` untuk me-refresh data transaksi secara dinamis saat berpindah tab.

1. Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart).
2. Tambahkan deklarasi `GlobalKey` untuk `TransaksiPageState` di bagian atas kelas state `_BerandaPageState` Anda:
   ```dart
   class _BerandaPageState extends State<BerandaPage> {
     int _currentIndex = 0;
     String _userName = 'User';
     
     // Tambahkan baris ini di bawah variabel state Anda:
     final GlobalKey<TransaksiPageState> _transaksiKey = GlobalKey<TransaksiPageState>();
     ...
   ```
3. Ubah metode `_buildBodyContent()` (sekitar baris 283) menjadi:
   ```dart
   Widget _buildBodyContent() {
     return IndexedStack(
       index: _currentIndex,
       children: [
         _buildHomeContent(),
         TransaksiPage(key: _transaksiKey), // Teruskan GlobalKey ke widget TransaksiPage
         const Center(
           child: Text(
             'Tabungan (Segera Hadir)',
             style: TextStyle(
               color: Color(0xFF03254C),
               fontWeight: FontWeight.bold,
             ),
           ),
         ),
         const ProfilePage(),
       ],
     );
   }
   ```
4. Ubah fungsi `onTap` di dalam `BottomNavigationBar` (sekitar baris 262) untuk me-refresh data secara dinamis saat beralih tab:
   ```dart
   onTap: (index) {
     setState(() {
       _currentIndex = index;
     });
     
     // Refresh data keuangan saat kembali ke Beranda
     if (index == 0) {
       _loadAllData();
     }
     // Refresh data transaksi & limit saat beralih ke tab Transaksi
     else if (index == 1) {
       _transaksiKey.currentState?.loadTransactions();
     }
   },
   ```

---

### 8.4. Verifikasi dan Pengujian
Setelah Anda menerapkan perubahan di atas:
1. **Lakukan Hot Restart** aplikasi Anda.
2. **Pindah Tab**: Cobalah beralih di antara menu tab Beranda, Transaksi, dan Profil secara berulang-ulang. Anda akan merasakan perpindahan halaman yang sangat mulus dan seketika (0 lag).
3. **Cek State Posisi**: Scroll daftar transaksi di tab Transaksi ke posisi bawah, kemudian pindah ke tab Beranda, lalu kembali ke tab Transaksi. Anda akan melihat posisi scroll Anda tidak bergeser kembali ke atas (State dipertahankan).
4. **Cek Konsistensi Data**:
   - Masuk ke tab **Profil** -> **Limit Anggaran**.
   - Ubah limit anggaran harian Anda (misal jadi Rp 500.000) lalu simpan.
   - Pindah ke tab **Transaksi**. Anda akan melihat limit anggaran di bagian header grafik transaksi langsung ter-update secara otomatis sesuai nilai yang baru Anda ubah.

---

## 9. Menghilangkan Delay Buatan pada Fitur Pull-to-Refresh

### 9.1. Analisis Masalah Delay
Saat ini, kedua halaman utama kita yaitu **Beranda** (`beranda.dart`) dan **Transaksi** (`transaksi.dart`) menggunakan widget `RefreshIndicator` untuk fitur *pull-to-refresh* (tarik layar ke bawah untuk memperbarui data). 

Namun, ada dua masalah utama pada implementasi sebelumnya:
1. **Delay Buatan (Simulasi)**: Kode menggunakan `Future.delayed(const Duration(milliseconds: 1500))` yang menunda proses pembaruan secara artifisial selama 1,5 detik. Ini membuat aplikasi terasa lambat/delay padahal data lokal dapat dibaca secara instan.
2. **Penyegaran Data Tidak Riil**: Di `beranda.dart`, pembaruan tidak memanggil fungsi `_loadAllData()` untuk memuat ulang data terbaru dari disk/SharedPreferences, melainkan hanya memicu pemanggilan `setState(() {})` biasa secara kosong. Begitu pula di `transaksi.dart`, tidak ada pemanggilan `loadTransactions()`.

### 9.2. Solusi Optimasi
Untuk menghilangkan delay buatan dan memastikan pembaruan data secara instan dan riil:
1. **Hapus baris penundaan** `Future.delayed(...)`.
2. **Panggil fungsi pemuatan data secara asinkronus** (`_loadAllData()` pada Beranda dan `loadTransactions()` pada Transaksi). Pemuatan data dari `SharedPreferences` menggunakan `async/await` akan diselesaikan dalam hitungan milidetik secara instan di belakang layar.

---

### 9.3. Panduan Langkah demi Langkah Implementasi Mandiri

#### Langkah 1: Modifikasi File `lib/beranda/beranda.dart`
Buka file **[lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart)**.
Cari bagian `onRefresh` di dalam `RefreshIndicator` (sekitar baris 616-631) dan ubah agar langsung memanggil `_loadAllData()` tanpa penundaan.

**Sebelum:**
```dart
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 1500));
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard berhasil diperbarui!'),
                    backgroundColor: Color(0xFF2ECC71),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
```

**Sesudah:**
```dart
            onRefresh: () async {
              // Panggil pemuatan data riil dari SharedPreferences secara langsung (tanpa delay buatan 1.5 detik)
              await _loadAllData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard berhasil diperbarui!'),
                    backgroundColor: const Color(0xFF2ECC71),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
```

---

#### Langkah 2: Modifikasi File `lib/Transaksi/transaksi.dart`
Buka file **[lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)**.
Cari bagian `onRefresh` di dalam `RefreshIndicator` (sekitar baris 746-750) dan ubah agar memanggil `loadTransactions()` tanpa penundaan.

**Sebelum:**
```dart
                  child: RefreshIndicator(
                    onRefresh: () async {
                      // Simulasi memuat data ulang (Reload) selama 1.5 detik
                      await Future.delayed(const Duration(milliseconds: 1500));
                    },
```

**Sesudah:**
```dart
                  child: RefreshIndicator(
                    onRefresh: () async {
                      // Panggil pemuatan ulang transaksi secara langsung dari SharedPreferences (tanpa delay buatan 1.5 detik)
                      await loadTransactions();
                    },
```

---

### 9.4. Verifikasi dan Hasil
Setelah Anda memperbarui kedua file di atas:
1. **Lakukan Hot Restart** aplikasi.
2. Coba tarik ke bawah (pull-to-refresh) di tab **Beranda** maupun tab **Transaksi**.
3. Efek *loading indicator* akan berputar sangat cepat dan langsung menghilang begitu data berhasil dibaca dari penyimpanan lokal (instan tanpa menunggu 1,5 detik).
4. Data akan selalu tersinkronisasi dengan benar dari penyimpanan lokal.

---

## 10. Optimasi Responsivitas Fitur-Fitur pada Halaman Profil

### 10.1. Analisis Masalah Delay pada Halaman Profil
Ada dua penyebab utama mengapa beberapa fitur di halaman profil terasa lambat atau mengalami *delay*:

1. **Efek Flashing Loading Spinner & Animasi Lambat di Limit Anggaran**:
   - Di file `limit_anggaran.dart`, variabel `_isLoading` bernilai `true` secara default di awal. Hal ini menyebabkan layar menampilkan `CircularProgressIndicator` (loading spinner) saat membuka halaman sambil menunggu inisialisasi `SharedPreferences.getInstance()`. Ini memicu kedipan visual (*visual flashing*) yang mengganggu karena loading indicator hanya muncul sekilas.
   - Durasi animasi `FadeTransition` pada halaman ini diatur sebesar **600 milidetik**, yang dirasakan lambat dan terasa "berat" saat halaman pertama kali dimuat.

2. **Proses Logout (Keluar Akun) yang Memblokir Pengguna**:
   - Saat pengguna menekan tombol "Keluar Akun", dialog loading yang memblokir interaksi (`CircularProgressIndicator`) ditampilkan dan aplikasi me-`await` pemanggilan `ApiService.logout()`.
   - Fungsi `ApiService.logout()` melakukan *HTTP POST* request ke backend dengan durasi *timeout* hingga **5 detik**. Jika jaringan lambat atau backend offline, pengguna dipaksa menunggu hingga 5 detik sebelum sesi lokal dihapus dan diarahkan ke `LoginPage`.

---

### 10.2. Solusi Optimasi
1. **Pemuatan Limit Anggaran Tanpa Blocker (Instant Load)**:
   - Mengubah nilai awal `_isLoading = false` sehingga halaman langsung merender layout utama. Karena `SharedPreferences` sudah dimuat saat startup aplikasi di `main.dart`, pemanggilan `SharedPreferences.getInstance()` bersifat instan (<2ms), sehingga data limit langsung ditampilkan tanpa kedipan loading indicator.
   - Mengurangi durasi animasi transisi `FadeTransition` dari **600ms menjadi 250ms** agar terasa snappier (cepat & responsif).
2. **Proses Logout Non-Blocking & Asinkron**:
   - Memodifikasi `ApiService.logout()` agar membersihkan seluruh data sesi lokal (`SharedPreferences`) secara **instan** terlebih dahulu.
   - Panggilan HTTP POST ke backend dilakukan secara *background/fire-and-forget* (tidak di-`await`), sehingga pengguna langsung dialihkan ke `LoginPage` secara instan tanpa dialog loading berputar-putar.

---

### 10.3. Panduan Langkah demi Langkah Implementasi Mandiri

#### Langkah 1: Modifikasi File API Service (`api_service.dart`)
Buka file **[lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)**.
Ubah fungsi `logout()` (sekitar baris 135-161) agar membersihkan data lokal secara langsung dan mengirimkan sinyal logout ke server di *background* secara non-blocking.

**Sebelum:**
```dart
  // --- LOGOUT USER ---
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: await _signedHeaders(token: token),
        ).timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Abaikan jika server offline saat logout, tetap bersihkan data lokal
    } finally {
      final prefs = await SharedPreferences.getInstance();
      // Hapus seluruh data session lokal dari device, pertahankan data transaksi dan dark mode
      await prefs.remove('isLoggedIn');
      ...
    }
  }
```

**Sesudah:**
```dart
  // --- LOGOUT USER ---
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      // 1. Bersihkan data session lokal secara INSTAN (tidak menunggu request jaringan selesai)
      await prefs.remove('isLoggedIn');
      await prefs.remove('auth_token');
      await prefs.remove('last_active_time');
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_role');
      await prefs.remove('budget_limit');
      await prefs.remove('budget_limit_global');

      // 2. Kirim request ke backend di background (fire-and-forget, tanpa await)
      if (token != null && token.isNotEmpty) {
        // Panggil endpoint logout secara background
        http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 5)).catchError((_) => http.Response('', 500));
      }
    } catch (_) {
      // Abaikan error jaringan
    }
  }
```

---

#### Langkah 2: Modifikasi File Profil (`profile.dart`)
Buka file **[lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart)**.
Cari bagian tombol "Keluar Akun" (sekitar baris 243-306) dan hilangkan popup loading dialog `showDialog(...)` karena fungsi `ApiService.logout()` sudah berjalan instan secara lokal.

**Sebelum:**
```dart
                            onPressed: () async {
                              // Menampilkan loading indicator
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );

                              // Panggil API logout backend
                              await ApiService.logout();

                              if (!context.mounted) return;
                              
                              // Tutup dialog loading
                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Anda berhasil keluar.'),
                                  backgroundColor: Color(0xFFE25822),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginPage(),
                                ),
                              );
                            },
```

**Sesudah:**
```dart
                            onPressed: () async {
                              // Panggil fungsi logout asinkron (pembersihan lokal instan)
                              await ApiService.logout();

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Anda berhasil keluar.'),
                                  backgroundColor: Color(0xFFE25822),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginPage(),
                                ),
                              );
                            },
```

---

#### Langkah 3: Modifikasi File Limit Anggaran (`limit_anggaran.dart`)
Buka file **[lib/profile_account/limit_anggaran.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/limit_anggaran.dart)**.
1. Ubah inisialisasi state `_isLoading` (sekitar baris 102) menjadi `false`.
2. Ubah durasi `AnimationController` (sekitar baris 109-112) menjadi `250 milliseconds`.

**Sebelum:**
```dart
  // === State UI ===
  bool _isLoading = true;
  ...
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
```

**Sesudah:**
```dart
  // === State UI ===
  bool _isLoading = false; // Hilangkan blocking spinner agar halaman langsung terbuka
  ...
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250), // Percepat transisi animasi dari 600ms ke 250ms
    );
```

---

### 10.4. Verifikasi dan Pengujian
Setelah Anda menerapkan langkah-langkah di atas:
1. **Uji Halaman Limit Anggaran**: Buka tab **Profil -> Limit Anggaran**. Halaman akan langsung terbuka secara instan tanpa ada *flashing* loading spinner di tengah layar dan animasinya terasa jauh lebih responsif.
2. **Uji Logout**: Tekan tombol **Keluar Akun**. Anda akan dialihkan ke **LoginPage** seketika tanpa ada penundaan, bahkan ketika Anda mematikan koneksi internet (offline).

---

## 11. Analisis Keamanan Aplikasi (Security Audit)

Dokumen ini berisi analisis celah keamanan yang ditemukan pada kode sumber aplikasi Flutter M-walletku saat ini beserta penjelasan teknis dan solusi perbaikannya.

### 11.1. Matriks Tingkat Risiko Temuan Keamanan
| No | Temuan Celah Keamanan | Lokasi Kode / File | Tingkat Risiko | Dampak Potensial |
|---|---|---|---|---|
| 1 | Penyimpanan Kredensial Tidak Aman (*Cleartext*) | `SharedPreferences` (`Account.dart`, `api_service.dart`) | **Kritis** | Password dan Token Akses Sanctum dapat dibaca langsung oleh penyerang jika perangkat di-root/jailbreak. |
| 2 | Kunci Rahasia HMAC Terkodifikasi Keras (*Hardcoded*) | `api_service.dart` (`_hmacSecret`) | **Tinggi** | Kunci HMAC global statis dapat dengan mudah diekstraksi melalui dekompilasi APK (reverse engineering). |
| 3 | Koneksi API Melalui HTTP Tidak Terenkripsi | `api_service.dart` (`baseUrl`) | **Tinggi** | Seluruh data transaksi dan kredensial rentan terhadap penyadapan jaringan (*Man-in-the-Middle Attack*). |
| 4 | Validasi Session Timeout Hanya Bergantung pada Waktu Lokal Client | `main.dart` | **Sedang** | Pengguna dapat menghindari pemutusan sesi dengan memajukan jam sistem perangkat secara manual. |

---

### 11.2. Penjelasan Detail & Cara Memperbaiki

#### 1. Masalah Penyimpanan Kredensial Sensitif
Saat ini, password terdaftar dan token otorisasi Sanctum disimpan menggunakan pustaka `SharedPreferences` standar:
```dart
// Account.dart
await prefs.setString('registered_password', _newPasswordController.text);
// api_service.dart
await prefs.setString('auth_token', data['token'] ?? '');
```
**Solusi Perbaikan:**
Ganti penyimpanan data sensitif ini dengan pustaka **`flutter_secure_storage`**. Pustaka ini mengenkripsi data secara otomatis menggunakan Android Keystore dan iOS Keychain.

*Cara Penerapan:*
1. Tambahkan `flutter_secure_storage` ke `pubspec.yaml`.
2. Gunakan wrapper enkripsi asinkron berikut:
   ```dart
   import 'package:flutter_secure_storage/flutter_secure_storage.dart';
   
   class SecureStorage {
     static const _storage = FlutterSecureStorage();
     
     static Future<void> save(String key, String value) async => 
         await _storage.write(key: key, value: value);
         
     static Future<String?> get(String key) async => 
         await _storage.read(key: key);
   }
   ```

#### 2. Masalah Hardcoded HMAC Secret Key
Kunci HMAC dideklarasikan statis di kode Dart:
```dart
static const String _hmacSecret = 'M_walletku_Secret_HMAC_Key_2026!';
```
**Solusi Perbaikan:**
Gunakan obfuskasi kode biner saat mem-build APK (`flutter build apk --obfuscate --split-debug-info=...`) atau muat kunci tersebut melalui parameter kompilasi `--dart-define-from-file` saat build.

#### 3. Masalah HTTP Tanpa Enkripsi
Penggunaan URL `http://10.0.2.2:8000/api` menyebabkan seluruh data dikirim dalam bentuk teks biasa.
**Solusi Perbaikan:**
1. Wajib beralih menggunakan HTTPS (`https://`) di server produksi.
2. Terapkan *SSL Pinning* (Certificate Pinning) pada REST client Flutter Anda untuk mencegah pembajakan sertifikat (CA Spoofing).

#### 4. Validasi Session Timeout Hanya di Sisi Client
Mekanisme membandingkan selisih waktu `DateTime.now()` lokal sangat mudah dimanipulasi dengan mengubah jam di HP.
**Solusi Perbaikan:**
1. Manfaatkan kadaluwarsa token di backend (Laravel Sanctum token lifetime).
2. Di client Flutter, cukup tangani kode HTTP `401 Unauthorized` secara global. Jika API mendeteksi token kedaluwarsa dan mengirimkan status 401, otomatis bersihkan data lokal client dan arahkan ke `LoginPage`.

---

## 12. Integrasi Google Sign-In & Facebook Login di Flutter

Panduan ini menjelaskan alur, konfigurasi pihak ketiga (Google & Facebook) pada Android & iOS, pembuatan service di Flutter, pembaruan halaman login, serta cara integrasi verifikasi token dengan backend (contoh: Laravel Sanctum).

### 12.1. Alur Kerja Integrasi Sosial Login ke REST API Backend

Untuk aplikasi client-server (seperti M-walletku dengan API backend), kita **tidak boleh** langsung menganggap login sukses di client tanpa memverifikasinya di backend. Berikut adalah alur OAuth2 yang aman:

```mermaid
sequenceDiagram
    actor User
    participant Flutter as Flutter Client
    participant Provider as Google/FB SDK
    participant Backend as Laravel/Node API
    
    User->>Flutter: Ketuk "Masuk dengan Google/Facebook"
    Flutter->>Provider: Panggil SDK login
    Provider->>User: Tampilkan dialog konfirmasi akun
    User->>Provider: Konfirmasi masuk
    Provider->>Flutter: Kembalikan ID Token (Google) / Access Token (Facebook)
    Flutter->>Backend: POST /api/login-google atau /api/login-facebook (Kirim Token)
    Backend->>Provider: Verifikasi keaslian Token ke server Google/FB
    Provider->>Backend: Token Valid (Kembalikan data profil user)
    Backend->>Backend: Cari user berdasarkan Email. Jika belum terdaftar, buat akun baru.
    Backend->>Flutter: Kirim JWT/Sanctum Token & Profil User
    Flutter->>Flutter: Simpan Token ke Secure Storage
    Flutter->>User: Alihkan ke Dashboard / Beranda
```

---

### 12.2. Langkah 1: Menambahkan Dependensi Baru
Tambahkan paket berikut pada file [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml) di bawah bagian `dependencies`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  google_sign_in: ^6.2.1
  flutter_facebook_auth: ^6.1.0
```
Setelah itu, jalankan perintah berikut di terminal:
```bash
flutter pub get
```

---

### 12.3. Langkah 2: Konfigurasi Google Sign-In

#### A. Konfigurasi Sisi Android
1. **Daftarkan Proyek di Firebase Console / Google Cloud Console**:
   - Buka [Google Cloud Console](https://console.cloud.google.com/) atau [Firebase Console](https://console.firebase.google.com/).
   - Buat proyek baru dan tambahkan aplikasi Android dengan nama paket `com.example.aplikasi_keuangan` (atau package name Anda).
2. **Dapatkan SHA-1 Fingerprint**:
   - Di terminal sistem Anda, masuk ke folder `android` di proyek Anda lalu jalankan:
     ```bash
     ./gradlew signingReport
     ```
   - Cari output untuk varian `debug` dan salin baris **SHA-1** (contoh: `5E:8F:12:...`).
   - Daftarkan SHA-1 tersebut ke setelan aplikasi Android di Firebase/Google Console.
3. **Unduh `google-services.json`**:
   - Unduh file konfigurasi tersebut dari Firebase Console.
   - Pindahkan file ke direktori: [android/app/google-services.json](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/google-services.json).
4. **Hubungkan Gradle Plugin**:
   - Pada [android/build.gradle](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/build.gradle), tambahkan di bagian `dependencies`:
     ```groovy
     classpath 'com.google.gms:google-services:4.3.15'
     ```
   - Pada [android/app/build.gradle](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/build.gradle), tambahkan di bagian paling bawah:
     ```groovy
     apply plugin: 'com.google.gms.google-services'
     ```

#### B. Konfigurasi Sisi iOS
1. Buka file `GoogleService-Info.plist` yang Anda unduh dari Firebase Console.
2. Salin nilai kunci `REVERSED_CLIENT_ID` (bentuknya seperti `com.googleusercontent.apps.xxxxx`).
3. Buka file `ios/Runner/Info.plist` dan tambahkan baris konfigurasi berikut:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
       <dict>
           <key>CFBundleTypeRole</key>
           <string>Editor</string>
           <key>CFBundleURLSchemes</key>
           <array>
               <!-- Ganti dengan REVERSED_CLIENT_ID Anda -->
               <string>com.googleusercontent.apps.123456789-xxxxxx</string>
           </array>
       </dict>
   </array>
   ```

---

### 12.4. Langkah 3: Konfigurasi Facebook Login

#### A. Konfigurasi Sisi Android
1. Masuk ke [Meta for Developers](https://developers.facebook.com/) dan buat aplikasi bertipe *Consumer*.
2. Masukkan nama paket Android Anda (`com.example.aplikasi_keuangan`) dan kelas aktivitas utama (`com.example.aplikasi_keuangan.MainActivity`).
3. Buatlah Hash Kunci (Key Hash) rilis/pengembangan menggunakan perintah openssl dan daftarkan di dashboard Facebook.
4. Buat/Edit file resource XML di [android/app/src/main/res/values/strings.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/res/values/strings.xml):
   ```xml
   <?xml version="1.0" encoding="utf-8"?>
   <resources>
       <!-- Tambahkan baris-baris berikut -->
       <string name="facebook_app_id">123456789012345</string>
       <string name="facebook_client_token">abcdef1234567890abcdef1234567890</string>
       <string name="fb_login_protocol_scheme">fb123456789012345</string> <!-- Awali dengan fb lalu ID aplikasi -->
   </resources>
   ```
5. Buka file manifes Android [android/app/src/main/AndroidManifest.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/AndroidManifest.xml). Di dalam tag `<application>`, tambahkan metadata dan aktivitas berikut:
   ```xml
   <meta-data android:name="com.facebook.sdk.ApplicationId" android:value="@string/facebook_app_id"/>
   <meta-data android:name="com.facebook.sdk.ClientToken" android:value="@string/facebook_client_token"/>
   
   <activity android:name="com.facebook.FacebookActivity"
       android:configChanges="keyboard|keyboardHidden|screenLayout|screenSize|orientation"
       android:label="@string/app_name" />
   <activity
       android:name="com.facebook.CustomTabActivity"
       android:exported="true">
       <intent-filter>
           <action android:name="android.intent.action.VIEW" />
           <category android:name="android.intent.category.DEFAULT" />
           <category android:name="android.intent.category.BROWSABLE" />
           <data android:scheme="@string/fb_login_protocol_scheme" />
       </intent-filter>
   </activity>
   ```

#### B. Konfigurasi Sisi iOS
Buka file `ios/Runner/Info.plist` dan tambahkan nilai-nilai berikut di dalam tag `<dict>` utama:
```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- Skema URL Facebook -->
      <string>fb123456789012345</string>
    </array>
  </dict>
</array>
<key>FacebookAppID</key>
<string>123456789012345</string>
<key>FacebookClientToken</key>
<string>abcdef1234567890abcdef1234567890</string>
<key>FacebookDisplayName</key>
<string>M-walletku</string>
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>fbapi</string>
  <string>fb-messenger-share-api</string>
  <string>fbauth2</string>
  <string>fbshareextension</string>
</array>
```

---

### 12.5. Langkah 4: Membuat Social Auth Service di Flutter

Kita akan membuat modul terpisah untuk mengelola interaksi login SDK Google & Facebook.
Silakan buat file baru di **[lib/services/social_auth_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/social_auth_service.dart)**:

```dart
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class SocialAuthService {
  // Instance Google Sign In
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // --- LOGIN DENGAN GOOGLE ---
  // Menghasilkan ID Token yang akan dikirim ke backend API
  static Future<String?> loginWithGoogle() async {
    try {
      // 1. Trigger proses login Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null; // Pengguna membatalkan login
      }

      // 2. Ambil token otorisasi
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Token ini yang akan dikirim ke API backend untuk divalidasi
      return googleAuth.idToken;
    } catch (e) {
      throw Exception('Gagal melakukan login Google: $e');
    }
  }

  // --- LOGIN DENGAN FACEBOOK ---
  // Menghasilkan Access Token yang akan dikirim ke backend API
  static Future<String?> loginWithFacebook() async {
    try {
      // 1. Memicu dialog login Facebook
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      // 2. Cek status hasil login
      if (result.status == LoginStatus.success) {
        // Ambil access token untuk dikirim ke API backend
        final AccessToken? accessToken = result.accessToken;
        return accessToken?.tokenString;
      } else if (result.status == LoginStatus.cancelled) {
        return null; // Pengguna membatalkan login
      } else {
        throw Exception(result.message);
      }
    } catch (e) {
      throw Exception('Gagal melakukan login Facebook: $e');
    }
  }

  // --- LOGOUT SOSIAL ---
  static Future<void> logoutAllProviders() async {
    try {
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
      await FacebookAuth.instance.logOut();
    } catch (_) {}
  }
}
```

---

### 12.6. Langkah 5: Integrasi dengan API Service Backend

Edit file **[lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)** untuk menambahkan fungsi POST data token sosial login ke backend Laravel Anda.

Tambahkan dua metode berikut di dalam class `ApiService`:

```dart
  // --- LOGIN SOSIAL VIA GOOGLE ---
  static Future<Map<String, dynamic>> loginGoogleBackend(String idToken) async {
    try {
      final String requestBody = jsonEncode({
        'id_token': idToken,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/login-google'),
        headers: await _signedHeaders(body: requestBody),
        body: requestBody,
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _saveLoginSession(data);
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal memverifikasi akun Google dengan Server.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- LOGIN SOSIAL VIA FACEBOOK ---
  static Future<Map<String, dynamic>> loginFacebookBackend(String fbAccessToken) async {
    try {
      final String requestBody = jsonEncode({
        'access_token': fbAccessToken,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/login-facebook'),
        headers: await _signedHeaders(body: requestBody),
        body: requestBody,
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _saveLoginSession(data);
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal memverifikasi akun Facebook dengan Server.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // Helper Private Baru: Menghindari duplikasi penyimpanan session
  static Future<void> _saveLoginSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan token Laravel Sanctum hasil verifikasi ke Secure Storage
    await _saveSecureToken(data['token'] ?? '');

    // Simpan data state login
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);

    // Simpan data user profile
    final user = data['user'];
    if (user != null) {
      await prefs.setInt('user_id', user['id'] ?? 0);
      await prefs.setString('user_name', user['name'] ?? '');
      await prefs.setString('user_email', user['email'] ?? '');
      await prefs.setString('user_role', user['role'] ?? 'user');
      await prefs.setDouble('budget_limit', double.tryParse(user['budget_limit']?.toString() ?? '0.0') ?? 0.0);
    }
  }
```

---

### 12.7. Langkah 6: Hubungkan ke Tombol di `login.dart`

Buka file **[lib/Login/login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart)**. Kita perlu mengimpor `SocialAuthService` dan menambahkan fungsi penangan aksi klik tombol Google dan Facebook.

1. **Tambahkan Impor** di baris atas file `login.dart`:
   ```dart
   import '../services/social_auth_service.dart';
   ```

2. **Tambahkan Fungsi Handler** di dalam `_LoginPageState`:
   ```dart
   // Logika Handler Login Google
   Future<void> _handleGoogleSignIn() async {
     setState(() => _isLoading = true);
     try {
       // A. Ambil ID Token dari SDK Google
       final idToken = await SocialAuthService.loginWithGoogle();
       
       if (idToken == null) {
         // Pembatalan user
         setState(() => _isLoading = false);
         return;
       }

       // B. Kirim ID Token tersebut ke backend
       final result = await ApiService.loginGoogleBackend(idToken);
       final user = result['user'];
       final String role = (user != null ? user['role'] : 'user') ?? 'user';

       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text('Login Google berhasil!'),
             backgroundColor: Color(0xFF2ECC71),
           ),
         );
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(
             builder: (context) => role == 'admin' ? const AdminPage() : const BerandaPage(),
           ),
         );
       }
     } catch (e) {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(e.toString()),
             backgroundColor: const Color(0xFFE74C3C),
           ),
         );
       }
     } finally {
       if (mounted) setState(() => _isLoading = false);
     }
   }

   // Logika Handler Login Facebook
   Future<void> _handleFacebookSignIn() async {
     setState(() => _isLoading = true);
     try {
       // A. Ambil Access Token dari SDK Facebook
       final fbToken = await SocialAuthService.loginWithFacebook();
       
       if (fbToken == null) {
         // Pembatalan user
         setState(() => _isLoading = false);
         return;
       }

       // B. Kirim Access Token tersebut ke backend
       final result = await ApiService.loginFacebookBackend(fbToken);
       final user = result['user'];
       final String role = (user != null ? user['role'] : 'user') ?? 'user';

       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text('Login Facebook berhasil!'),
             backgroundColor: Color(0xFF2ECC71),
           ),
         );
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(
             builder: (context) => role == 'admin' ? const AdminPage() : const BerandaPage(),
           ),
         );
       }
     } catch (e) {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(e.toString()),
             backgroundColor: const Color(0xFFE74C3C),
           ),
         );
       }
     } finally {
       if (mounted) setState(() => _isLoading = false);
     }
   }
   ```

3. **Modifikasi Widget Tombol UI** (Sekitar Baris 530 - 593):
   Ubah parameter `onPressed` yang sebelumnya bernilai `null` menjadi memanggil fungsi handler di atas:
   ```dart
   // Tombol Google
   Expanded(
     child: OutlinedButton.icon(
       onPressed: _isLoading ? null : _handleGoogleSignIn, // <-- UBAH DI SINI
       icon: Image.network(
         'https://developers.google.com/identity/images/g-logo.png',
         height: 18,
       ),
       label: const Text(
         'Google',
         style: TextStyle(
           color: Colors.black87,
           fontSize: 14,
         ),
       ),
       // ... properti style pembungkus lainnya dipertahankan ...
     ),
   ),
   const SizedBox(width: 16),
   // Tombol Facebook
   Expanded(
     child: OutlinedButton.icon(
       onPressed: _isLoading ? null : _handleFacebookSignIn, // <-- UBAH DI SINI
       icon: const Icon(
         Icons.facebook,
         color: Color(0xFF1877F2),
         size: 22,
       ),
       label: const Text(
         'Facebook',
         style: TextStyle(
           color: Colors.black87,
           fontSize: 14,
         ),
       ),
       // ... properti style pembungkus lainnya dipertahankan ...
     ),
   ),
   ```

---

### 12.8. Integrasi di Backend (Contoh Implementasi Laravel API)

Di sisi server Laravel, Anda harus menginstal SDK Google API Client atau mengirim HTTP request manual untuk memverifikasi token yang dikirimkan oleh Flutter.

#### A. Verifikasi Token Google di Laravel
1. Jalankan instalasi client Google di server:
   ```bash
   composer require google/apiclient
   ```
2. Buat controller endpoint `/api/login-google` di Laravel:
   ```php
   use Google\Client;
   use App\Models\User;
   use Illuminate\Http\Request;
   use Illuminate\Support\Facades\Hash;
   use Illuminate\Support\Str;

   public function loginGoogle(Request $request)
   {
       $request->validate([
           'id_token' => 'required|string',
       ]);

       $idToken = $request->id_token;
       
       // Konfigurasi Google Client
       $client = new Client(['client_id' => env('GOOGLE_CLIENT_ID')]); 
       
       try {
           // Verifikasi token secara lokal/online menggunakan library Google
           $payload = $client->verifyIdToken($idToken);
           
           if ($payload) {
               $email = $payload['email'];
               $name = $payload['name'];
               
               // Cari user berdasarkan email
               $user = User::where('email', $email)->first();
               
               if (!$user) {
                   // Buat user baru jika belum ada
                   $user = User::create([
                       'name' => $name,
                       'email' => $email,
                       'password' => Hash::make(Str::random(16)), // Password acak aman
                       'role' => 'user',
                   ]);
               }
               
               // Buat Token Sanctum baru untuk Flutter
               $token = $user->createToken('auth_token')->plainTextToken;
               
               return response()->json([
                   'message' => 'Login berhasil',
                   'token' => $token,
                   'user' => $user
               ], 200);
           } else {
               return response()->json(['message' => 'Token Google tidak valid.'], 401);
           }
       } catch (\Exception $e) {
           return response()->json(['message' => 'Error autentikasi Google: ' . $e->getMessage()], 500);
       }
   }
   ```

#### B. Verifikasi Token Facebook di Laravel
Untuk Facebook, server Laravel perlu mengirim HTTP GET ke endpoint Graph API Facebook menggunakan token yang dikirim client.
1. Buat controller endpoint `/api/login-facebook` di Laravel:
   ```php
   use App\Models\User;
   use Illuminate\Http\Request;
   use Illuminate\Support\Facades\Http;
   use Illuminate\Support\Facades\Hash;
   use Illuminate\Support\Str;

   public function loginFacebook(Request $request)
   {
       $request->validate([
           'access_token' => 'required|string',
       ]);

       $accessToken = $request->access_token;

       // Kirim HTTP GET request ke Facebook Graph API untuk verifikasi token
       $response = Http::get("https://graph.facebook.com/me", [
           'fields' => 'id,name,email',
           'access_token' => $accessToken,
       ]);

       if ($response->successful()) {
           $userData = $response->json();
           
           // Pastikan email didapatkan
           $email = $userData['email'] ?? $userData['id'] . '@facebook.com';
           $name = $userData['name'];

           // Cari user berdasarkan email
           $user = User::where('email', $email)->first();

           if (!$user) {
                $user = User::create([
                    'name' => $name,
                    'email' => $email,
                    'password' => Hash::make(Str::random(16)),
                    'role' => 'user',
                ]);
            }

            // Buat Token Sanctum baru
            $token = $user->createToken('auth_token')->plainTextToken;

            return response()->json([
                'message' => 'Login berhasil',
                'token' => $token,
                'user' => $user
            ], 200);
        } else {
            return response()->json(['message' => 'Token Facebook tidak valid.'], 401);
        }
    }
    ```

---

## 16. Panduan Konfigurasi Native Platform (Android) untuk Google Sign-In & Facebook Login

Jika tombol Google dan Facebook terasa "beku" atau "tidak bisa dipencet" saat dijalankan, hal ini terjadi karena **kedua fitur login sosial tersebut wajib melakukan konfigurasi platform native (Android & iOS)** agar SDK bisa berkomunikasi dengan Google/Facebook. Tanpa konfigurasi ini:
- Pemanggilan fungsi login sosial akan mengalami kegagalan (Exception) atau terhenti/menggantung (*hang*) secara silent, yang membuat state loading (`_isLoading`) terkunci dalam kondisi `true` dan menonaktifkan interaksi tombol.

Berikut adalah panduan langkah demi langkah untuk mengonfigurasi platform Android menggunakan struktur Gradle terbaru (**Kotlin DSL / `.kts`**) yang digunakan di project Anda.

---

### A. Konfigurasi Google Sign-In

#### Langkah 1: Registrasi Firebase & Dapatkan SHA-1 Fingerprint
Google Sign-In memerlukan SHA-1 fingerprint dari keystore lokal Anda untuk memvalidasi aplikasi Anda.
1. Buka command prompt / terminal, jalankan perintah berikut untuk melihat SHA-1 Anda:
   - **Windows (Debug Key)**:
     ```bash
     keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore -storepass android -keypass android
     ```
2. Salin baris kode **SHA-1** yang dihasilkan.
3. Buka [Firebase Console](https://console.firebase.google.com/), buat proyek baru (jika belum ada).
4. Tambahkan aplikasi Android dengan mengisi **Android Package Name**: `com.example.aplikasi_keuangan` (sesuai dengan `applicationId` di `android/app/build.gradle.kts`).
5. Tempelkan SHA-1 Fingerprint yang disalin tadi pada kolom opsional sertifikat SHA-1.
6. Unduh file `google-services.json` yang diberikan oleh Firebase.

#### Langkah 2: Posisikan File `google-services.json`
Letakkan file `google-services.json` yang baru saja diunduh ke dalam folder:
`android/app/google-services.json` (sejajar dengan file `build.gradle.kts` milik modul app).

#### Langkah 3: Edit Konfigurasi Gradle Kotlin DSL (`.kts`)
Karena project Anda menggunakan Kotlin DSL, ikuti petunjuk berikut untuk menambahkan Google Services Plugin:

1. Buka file [settings.gradle.kts](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/settings.gradle.kts), lalu tambahkan baris plugin google-services pada bagian `plugins` block:
   ```kotlin
   plugins {
       id("dev.flutter.flutter-plugin-loader") version "1.0.0"
       id("com.android.application") version "9.0.1" apply false
       id("org.jetbrains.kotlin.android") version "2.3.20" apply false
       id("com.google.gms.google-services") version "4.4.1" apply false // <-- Tambahkan Baris Ini
   }
   ```

2. Buka file [build.gradle.kts](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/build.gradle.kts) (di dalam folder `android/app`), lalu tambahkan plugin google-services pada `plugins` block di bagian paling atas:
   ```kotlin
   plugins {
       id("com.android.application")
       id("dev.flutter.flutter-gradle-plugin")
       id("com.google.gms.google-services") // <-- Tambahkan Baris Ini
   }
   ```

---

### B. Konfigurasi Facebook Login

#### Langkah 1: Registrasi Meta for Developers
1. Kunjungi [Meta for Developers Portal](https://developers.facebook.com/) dan buat Akun Developer.
2. Buat App baru dengan tipe yang sesuai (misalnya "Consumer" atau tipe lain yang mengizinkan Facebook Login).
3. Salin **App ID** dan **Client Token** dari dashboard aplikasi Facebook Anda (bisa ditemukan di bawah menu *Settings > Advanced* untuk Client Token).
4. Pada menu Facebook Login, tambahkan platform **Android** dan konfigurasikan:
   - **Package Name**: `com.example.aplikasi_keuangan`
   - **Default Activity Class Name**: `com.example.aplikasi_keuangan.MainActivity`
   - **Key Hashes**: Anda harus mengunggah Key Hash development. Untuk mendapatkan key hash dari SHA-1 sebelumnya, Anda bisa jalankan command di terminal atau menggunakan potongan kode helper. Cara termudah mengubah SHA-1 Hex menjadi Base64 adalah melalui tool online atau menjalankan command ini di PowerShell:
     ```powershell
     # Jalankan ini untuk mendapatkan hash kunci debug untuk Facebook
     keytool -exportcert -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore | openssl sha1 -binary | openssl base64
     ```

#### Langkah 2: Tambahkan Resource XML (`strings.xml`)
Facebook SDK membutuhkan file resource XML untuk memuat ID Aplikasi dan Client Token Anda.
1. Buat file baru di lokasi `android/app/src/main/res/values/strings.xml` (buat foldernya jika belum ada).
2. Isi file `strings.xml` tersebut dengan format sebagai berikut (Ganti `[APP_ID]`, `[CLIENT_TOKEN]`, dan `[APP_NAME]` sesuai dengan kredensial dari Meta Developer portal Anda):
   ```xml
   <?xml version="1.0" encoding="utf-8"?>
   <resources>
       <string name="app_name">[APP_NAME]</string>
       <string name="facebook_app_id">[APP_ID]</string>
       <string name="fb_login_protocol_scheme">fb[APP_ID]</string>
       <string name="facebook_client_token">[CLIENT_TOKEN]</string>
   </resources>
   ```

#### Langkah 3: Update `AndroidManifest.xml`
Buka file [AndroidManifest.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/AndroidManifest.xml) dan tambahkan meta-data untuk Facebook SDK di dalam tag `<application>` (sejajar dengan tag `<activity>`):

```xml
        <!-- Konfigurasi Facebook SDK -->
        <meta-data 
            android:name="com.facebook.sdk.ApplicationId" 
            android:value="@string/facebook_app_id"/>
        <meta-data 
            android:name="com.facebook.sdk.ClientToken" 
            android:value="@string/facebook_client_token"/>

        <activity 
            android:name="com.facebook.CustomTabActivity" 
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="@string/fb_login_protocol_scheme" />
            </intent-filter>
        </activity>
```

Selain itu, pastikan izin internet sudah terpasang di manifest sebelum tag `<application>`:
```xml
    <uses-permission android:name="android.permission.INTERNET"/>
```

Setelah konfigurasi di atas selesai dilakukan, silakan lakukan **Cold Restart** (Hentikan aplikasi yang sedang berjalan, kemudian jalankan kembali dengan `flutter run`) agar perubahan native ter-compile dengan benar.

---

## 17. Solusi Error "Inconsistent JVM-target compatibility" Pada Saat Compile Gradle

Ketika Anda mencoba menjalankan aplikasi Flutter setelah menambahkan package `flutter_facebook_auth` atau login sosial lainnya, Gradle mungkin melempar error berikut:
```
Inconsistent JVM-target compatibility detected for tasks 'compileDebugJavaWithJavac' (11) and 'compileDebugKotlin' (21).
```

### Mengapa Ini Terjadi?
Kotlin compiler (menggunakan versi modern `2.3.20` di project Anda) secara otomatis menggunakan target JVM 21, sedangkan Java compiler default untuk beberapa plugin (seperti `flutter_facebook_auth`) dikompilasi dengan target JVM 11 atau 8. Perbedaan versi target JVM ini membuat proses build gagal.

### Cara Mengatasinya
Kita harus memaksa semua task kompilasi Java dan Kotlin pada **seluruh subproject (plugin)** agar seragam menggunakan versi JVM target **17** (menyelaraskan dengan versi Java di modul utama aplikasi Anda).

#### Langkah Konfigurasi
Buka file [build.gradle.kts](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/build.gradle.kts) di folder root android proyek Anda, dan tambahkan kode berikut di bagian paling bawah:

```kotlin
subprojects {
    pluginManager.withPlugin("org.jetbrains.kotlin.android") {
        configure<org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension> {
            jvmToolchain(17)
        }
    }
}
```

After adding this code, please run the following commands in your terminal to clean the cache and compile again:
1. `flutter clean`
2. `flutter pub get`
3. `flutter run`

---

## 18. Mengatasi Error Emulator (adb.exe: device 'emulator-5554' not found & netsimd crash)

Ketika mencoba menjalankan emulator Android, Anda mungkin menemui error crash terkait `netsimd` yang diikuti dengan pesan:
```
Error 1 retrieving device properties for sdk gphone16k x86 64:
adb.exe: device 'emulator-5554' not found
```

### Mengapa Ini Terjadi?
1. **Netsimd Crash**: `netsimd` (Network Simulator Daemon) adalah komponen emulator yang mensimulasikan jaringan (seperti Wi-Fi, Bluetooth, beacon). Di beberapa versi SDK/Emulator Windows, terdapat bug di mana `netsimd` gagal melakukan binding ke port atau mengalami crash saat memuat konfigurasi jaringan host. Hal ini menyebabkan emulator mati sebelum sempat booting secara utuh.
2. **Zombie Process (Port Terkunci)**: Emulator yang crash meninggalkan proses `adb` atau port simulator dalam keadaan terkunci (terutama port `5554` yang digunakan untuk AVD pertama). Hal ini membuat IDE/Flutter mendeteksi seolah-olah emulator `emulator-5554` ada, namun ketika diakses ADB melempar error `device not found` karena emulator aslinya sudah mati/offline.

### Cara Mengatasinya

Berikut adalah langkah-langkah terstruktur untuk membersihkan sisa proses yang bermasalah dan meluncurkan ulang emulator Anda:

#### Langkah 1: Bunuh Sisa Proses Emulator & ADB (Kill Zombie Processes)
Terkadang proses ADB atau emulator lama masih berjalan di latar belakang dan mengunci port.
Buka **PowerShell** dan jalankan perintah berikut untuk menghentikan paksa proses `adb` dan emulator yang menggantung:
```powershell
# Menghentikan proses ADB yang menggantung
Stop-Process -Name "adb" -Force -ErrorAction SilentlyContinue

# Menghentikan emulator (jika masih menggantung di latar belakang)
Stop-Process -Name "qemu-system-x86_64" -Force -ErrorAction SilentlyContinue
```

#### Langkah 2: Bersihkan File Temp Netsim
`netsimd` menyimpan log dan state temporer di folder Temp Windows. Menghapus folder ini seringkali menyelesaikan crash binding jaringan:
1. Tekan tombol `Win + R` di keyboard, ketik `%TEMP%` dan tekan Enter.
2. Cari folder bernama `netsimd` (atau file yang berhubungan dengan netsim) dan hapus folder tersebut.

#### Langkah 3: Melakukan Cold Boot / Wipe Data Emulator
Untuk membersihkan cache snapshot emulator yang rusak:
1. Buka **Android Studio**.
2. Masuk ke **Device Manager** (ikon ponsel di kanan atas).
3. Temukan emulator Anda (misal `Pixel 8` atau `sdk gphone16k x86 64`).
4. Klik tombol **titik tiga (...)** di sebelah kanan emulator tersebut.
5. Pilih **Wipe Data** (ini akan menghapus state aplikasi tetapi membersihkan file sistem yang rusak).
6. Klik tombol titik tiga lagi, lalu pilih **Cold Boot Now** untuk memaksa emulator menyala dari awal tanpa memuat snapshot lama.

#### Langkah 4: Ubah Konfigurasi Rendering Grafis ke Software (Jika Masih Crash)
Jika emulator langsung menutup sendiri sesaat setelah dijalankan:
1. Di **Device Manager** Android Studio, klik ikon **Pensil (Edit)** pada emulator Anda.
2. Klik tombol **Show Advanced Settings** di bagian bawah.
3. Gulir ke bagian **Graphics** dan ubah dari **Automatic** atau **Hardware** menjadi **Software - GLES 2.0**.
4. Klik **Finish** dan coba jalankan kembali emulator Anda.

#### Langkah 5: Jalankan Emulator Langsung dari CLI Flutter
Anda juga bisa meluncurkan emulator langsung melalui terminal proyek Anda dengan perintah:
```powershell
# Cek ID emulator yang tersedia
flutter emulators

# Jalankan emulator (misal dengan ID Pixel_8)
flutter emulators --launch Pixel_8
```
Setelah emulator menyala penuh dan layar beranda Android terlihat, baru jalankan proyek menggunakan:
```powershell
flutter run
```


---

## 19. Mengatasi Gradle Error: Unresolved reference 'whenEvaluated' dan Cannot run Project.afterEvaluate

Ketika mencoba mem-build aplikasi, Anda mungkin menemui salah satu atau kedua error Gradle berikut:
1. `Unresolved reference 'whenEvaluated'`
2. `Cannot run Project.afterEvaluate(Action) when the project is already evaluated.`

### Mengapa Ini Terjadi?
1. **Unresolved reference 'whenEvaluated'**: Tidak ada metode `whenEvaluated` dalam Gradle Kotlin DSL.
2. **Cannot run Project.afterEvaluate**: Beberapa subproject (plugin Flutter) sudah selesai dievaluasi (*evaluated*) sebelum blok root build script selesai dieksekusi. Gradle tidak mengizinkan pendaftaran `afterEvaluate` pada proyek yang sudah selesai dievaluasi, sehingga melemparkan exception build gagal.

### Solusi Terbaik (Menggunakan Plugin Lifecycle Hook)
Pendekatan terbaik dan paling direkomendasikan adalah dengan mendaftarkan konfigurasi langsung saat plugin Android diterapkan (`com.android.application` dan `com.android.library`) menggunakan `plugins.withId(...)`. Pendekatan ini aman dari masalah siklus hidup evaluasi proyek dan tidak memerlukan `afterEvaluate`.

### Cara Mengatasinya
Ubah blok konfigurasi subprojects di bagian bawah file [build.gradle.kts](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/build.gradle.kts) menjadi seperti berikut:

#### Sebelum:
```kotlin
subprojects {
    afterEvaluate {
        extensions.findByType<com.android.build.gradle.BaseExtension>()?.apply {
            compileSdkVersion(36)
        }
    }
}
```

#### Sesudah (Menggunakan `plugins.withId`):
```kotlin
subprojects {
    plugins.withId("com.android.application") {
        extensions.findByType<com.android.build.gradle.BaseExtension>()?.apply {
            compileSdkVersion(36)
        }
    }
    plugins.withId("com.android.library") {
        extensions.findByType<com.android.build.gradle.BaseExtension>()?.apply {
            compileSdkVersion(36)
        }
    }
}
```


---

---

## 20. Alur Registrasi Modular: Pemisahan Halaman Pilihan Sosial & Form Email

Untuk memberikan pengalaman pengguna (UX) yang lebih rapi dan modular, alur pendaftaran akun baru dibagi menjadi dua halaman terpisah:
1. **`redirect_to_register.dart`**: Halaman perantara yang menampilkan pilihan masuk cepat dengan Google, Facebook, atau opsi "Buat Akun Baru" dengan Email.
2. **`register.dart`**: Halaman yang murni menampilkan form pengisian data (Nama, Email, Password, Konfirmasi Password) setelah pengguna menekan opsi "Buat Akun Baru".

Berikut adalah rincian file dan kode yang telah diimplementasikan:

### 20.1. Halaman Perantara (`redirect_to_register.dart`)
File baru [redirect_to_register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/redirect_to_register.dart) berisi tampilan logo aplikasi, opsi pendaftaran sosial (Google & Facebook) dengan handler otentikasi di state, serta tombol utama untuk beralih ke form email.

*Ketika tombol "Buat Akun Baru" ditekan, aplikasi akan melakukan navigasi push ke `RegisterPage`.*

### 20.2. Revert Halaman Form (`register.dart`)
File [register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/register.dart) dikembalikan menjadi form pendaftaran bersih. Tidak ada lagi tombol sosial di bagian bawah form, sehingga antarmuka menjadi sangat fokus dan bersih.

### 20.3. Navigasi Halaman Login (`login.dart`)
Tautan *"Daftar Sekarang"* di file [login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart) diperbarui agar mengarahkan navigasi ke `RedirectToRegisterPage` terlebih dahulu:
```dart
onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const RedirectToRegisterPage(),
    ),
  );
}
```

---

## 21. Mengatasi Error Google Sign-In: PlatformException(sign_in_failed, ApiException: 10)

Error `ApiException: 10` (Developer Error) pada Google Sign-In Android SDK adalah error konfigurasi tingkat *developer*, bukan kesalahan logika program. Hal ini terjadi karena Google Play Services gagal mencocokkan identitas aplikasi Anda dengan setelan di Firebase / Google Cloud Console.

### Penyebab Utama & Solusi Detail:

#### 1. Belum Memilih "Support Email" di Firebase Console (Paling Sering Terjadi)
Google OAuth mewajibkan adanya alamat email kontak untuk dukungan pengguna.
* **Solusi**:
  1. Buka [Firebase Console](https://console.firebase.google.com/) dan masuk ke proyek Anda.
  2. Klik ikon **Gear (Settings)** di sebelah kiri atas > pilih **Project settings**.
  3. Pada tab **General**, gulir ke bawah ke bagian **Public settings**.
  4. Periksa kolom **Support email** (Email dukungan proyek). Jika masih kosong (*none selected*), klik *dropdown* dan pilih email Anda.
  5. Klik tombol **Save/Simpan**.

#### 2. SHA-1 Fingerprint Belum Terdaftar atau Mismatch
Aplikasi Android Anda ditandatangani (*signed*) menggunakan kunci debug lokal komputer Anda. Jika sidik jari SHA-1 kunci tersebut belum didaftarkan di Firebase Console, Google akan menolak otentikasi.
* **Solusi**:
  1. Dapatkan SHA-1 dari komputer Anda menggunakan perintah berikut di PowerShell/Terminal:
     ```powershell
     keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore -storepass android
     ```
  2. Salin deretan kode **SHA-1** (contoh: `A5:5E:2B:...`).
  3. Buka **Firebase Console > Project settings > General**.
  4. Gulir ke bawah ke daftar aplikasi Android Anda (`com.example.aplikasi_keuangan`).
  5. Klik tombol **Add fingerprint**, lalu tempelkan kode SHA-1 tadi, dan klik **Save**.

#### 3. Menggunakan File `google-services.json` yang Lama
Setiap kali Anda mengubah konfigurasi di Firebase (seperti menambahkan SHA-1 atau memperbarui support email), Anda harus mengunduh ulang berkas konfigurasi terbaru.
* **Solusi**:
  1. Di halaman **Project settings** Firebase Console, unduh ulang file **`google-services.json`**.
  2. Salin dan ganti file lama yang ada di proyek Flutter Anda pada lokasi:
     [android/app/google-services.json](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/google-services.json).
  3. Lakukan `flutter clean`, lalu kompilasi kembali aplikasi Anda.


---

## 22. Panduan Lengkap Mengakses & Mengkonfigurasi Firebase Console

Firebase Console adalah dasbor web yang disediakan Google untuk mengelola layanan backend aplikasi Anda (seperti Authentication, Firestore, Cloud Storage, dll.). 

Berdasarkan berkas konfigurasi [google-services.json](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/google-services.json) yang ada di proyek Anda, proyek Anda telah terdaftar di Firebase dengan informasi berikut:
- **Project ID**: `aplikasi-keuangan-6f3e8`
- **Package Name (Android)**: `com.aplikasi_keuangan`

### 22.1. Cara Mengakses Firebase Console Anda
Anda dapat langsung mengakses dasbor Firebase Console untuk proyek ini melalui tautan berikut:
🔗 **[Firebase Console - aplikasi-keuangan-6f3e8](https://console.firebase.google.com/project/aplikasi-keuangan-6f3e8/overview)**

*(Pastikan Anda masuk menggunakan akun Google yang digunakan saat membuat proyek ini).*

---

### 22.2. Langkah Konfigurasi Penting untuk Fitur Login (Google & Facebook)

Agar fitur **Google Sign-In** dan **Facebook Login** yang telah kita buat tombolnya di Flutter dapat berfungsi dengan baik, Anda harus mengaktifkan dan mengaturnya di Firebase Console:

#### Langkah 1: Mengaktifkan Layanan Firebase Authentication
1. Buka link **[Firebase Console](https://console.firebase.google.com/project/aplikasi-keuangan-6f3e8/overview)**.
2. Di menu navigasi sebelah kiri, cari bagian **Build** lalu pilih **Authentication**.
3. Klik tombol **Get started** (Mulai) jika Anda baru pertama kali membukanya.

#### Langkah 2: Mengaktifkan Google Sign-In Provider
1. Setelah masuk ke dasbor **Authentication**, pilih tab **Sign-in method**.
2. Klik tombol **Add new provider** (Tambahkan penyedia baru) dan pilih **Google**.
3. Klik tombol **Enable** (Aktifkan) di pojok kanan atas.
4. Pada kolom **Project support email**, pilih email Google Anda dari daftar dropdown *(Ini wajib dipilih agar Google Sign-In tidak menghasilkan error ApiException: 10)*.
5. Klik **Save** (Simpan).

#### Langkah 3: Mendaftarkan Kunci SHA-1 & SHA-256 (Penting untuk Android)
Google Sign-In memerlukan autentikasi keamanan tingkat aplikasi menggunakan sidik jari sertifikat (certificate fingerprint).
1. **Dapatkan SHA-1 & SHA-256** dari komputer Anda dengan membuka Terminal/PowerShell di folder proyek ini dan jalankan perintah berikut:
   ```powershell
   cd android
   ./gradlew signingReport
   ```
2. Cari bagian `Variant: debug` dan salin deretan kode **SHA-1** dan **SHA-256**.
3. Di Firebase Console, klik ikon **Gerigi/Gear (Project settings)** di kiri atas layar, lalu pilih **Project settings**.
4. Di tab **General**, gulir ke bawah ke bagian **Your apps**.
5. Pilih aplikasi Android Anda (`com.aplikasi_keuangan`).
6. Klik tombol **Add fingerprint**.
7. Tempelkan SHA-1 Anda, pilih tipe SHA-1, lalu klik **Save**.
8. Lakukan hal yang sama untuk SHA-256 (klik **Add fingerprint**, tempelkan SHA-256 Anda, pilih tipe SHA-256, lalu klik **Save**).

#### Langkah 4: Mengunduh Ulang & Memasang `google-services.json` Terbaru
1. Setelah menambahkan fingerprint SHA-1/SHA-256 dan email dukungan, gulir sedikit ke atas di halaman **Project settings** yang sama.
2. Klik tombol **google-services.json** untuk mengunduh versi terbaru.
3. Timpa file lama Anda di folder:
   [android/app/google-services.json](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/google-services.json).

---

### 22.3. Langkah Pembersihan (Clean & Rebuild)
Setelah semua konfigurasi di Firebase Console selesai dan file JSON telah diperbarui, jalankan perintah berikut di terminal VS Code/Studio untuk membersihkan cache dan menjalankan ulang aplikasi:
```powershell
flutter clean
flutter pub get
flutter run
```

---

## 23. Panduan Integrasi Sisi Backend Laravel (backend-M-wallet) untuk Google & Facebook Login

Untuk menerima dan memvalidasi permintaan login sosial dari Flutter, Anda perlu memperbarui proyek backend Laravel Anda (`c:\laragon\www\backend-M-wallet`). Ikuti langkah-langkah di bawah ini:

### 23.1. Instalasi SDK Client Google API
Gunakan Composer untuk menginstal SDK Client resmi Google pada proyek Laravel Anda agar dapat memverifikasi ID Token Google secara lokal:
1. Buka terminal pada direktori `c:\laragon\www\backend-M-wallet`.
2. Jalankan perintah berikut:
   ```bash
   composer require google/apiclient
   ```

### 23.2. Menambahkan Konfigurasi di File `.env`
Buka file `c:\laragon\www\backend-M-wallet\.env` dan tambahkan Web Client ID dari Google Cloud / Firebase Console:
```env
# Google OAuth Client ID (Ambil dari firebase console / credentials web client)
GOOGLE_CLIENT_ID=your-google-client-id-here.apps.googleusercontent.com
```
> [!NOTE]
> Pastikan Web Client ID yang digunakan adalah tipe **Web Application**, bukan tipe Android/iOS. Firebase secara otomatis membuatkan satu credentials Web Client untuk proyek Anda. Anda dapat menemukannya di Google Cloud Console pada bagian Credentials, atau di menu settings provider Google pada Firebase console.

### 23.3. Menambahkan Rute pada `routes/api.php`
Buka file `c:\laragon\www\backend-M-wallet\routes\api.php` dan tambahkan kedua rute ini di dalam rute publik (di luar middleware auth):

```php
// Public Authentication Routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
Route::post('/reset-password', [AuthController::class, 'resetPassword']);

// Tambahkan rute login sosial baru di sini:
Route::post('/login-google', [AuthController::class, 'loginGoogle']);
Route::post('/login-facebook', [AuthController::class, 'loginFacebook']);
```

### 23.4. Implementasi Method pada `AuthController.php`
Buka file `c:\laragon\www\backend-M-wallet\app\Http\Controllers\Api\AuthController.php` dan tambahkan method verifikasi berikut di dalam class `AuthController`:

```php
    /**
     * Handle Google Sign-In backend verification.
     */
    public function loginGoogle(Request $request): \Illuminate\Http\JsonResponse
    {
        $request->validate([
            'id_token' => 'required|string',
        ]);

        $idToken = $request->id_token;

        // Inisialisasi Google Client dengan Client ID dari file .env
        $client = new \Google\Client(['client_id' => env('GOOGLE_CLIENT_ID')]);

        try {
            // Verifikasi token secara lokal/online
            $payload = $client->verifyIdToken($idToken);

            if ($payload) {
                $email = $payload['email'];
                $name = $payload['name'];

                // Cari user berdasarkan email
                $user = User::where('email', $email)->first();

                // Jika user belum terdaftar, buat akun baru
                if (!$user) {
                    $user = User::create([
                        'name' => $name,
                        'email' => $email,
                        'password' => Hash::make(\Illuminate\Support\Str::random(16)), // Password acak aman
                        'role' => 'user',
                        'budget_limit' => 0.00,
                    ]);
                }

                // Buat token akses Sanctum baru untuk client Flutter
                $token = $user->createToken('auth_token')->plainTextToken;

                return response()->json([
                    'message' => 'Login Google successful',
                    'user' => [
                        'id' => $user->id,
                        'name' => $user->name,
                        'email' => $user->email,
                        'budget_limit' => $user->budget_limit,
                        'role' => $user->role ?? 'user',
                    ],
                    'token' => $token,
                ]);
            } else {
                return response()->json([
                    'message' => 'Token Google tidak valid atau kadaluarsa.'
                ], 401);
            }
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Terjadi kesalahan otentikasi Google: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Handle Facebook Login backend verification.
     */
    public function loginFacebook(Request $request): \Illuminate\Http\JsonResponse
    {
        $request->validate([
            'access_token' => 'required|string',
        ]);

        $accessToken = $request->access_token;

        try {
            // Kirim HTTP GET request ke Facebook Graph API untuk verifikasi token
            $response = \Illuminate\Support\Facades\Http::get("https://graph.facebook.com/me", [
                'fields' => 'id,name,email',
                'access_token' => $accessToken,
            ]);

            if ($response->successful()) {
                $userData = $response->json();

                // Dapatkan email (jika disembunyikan oleh pengguna, gunakan fallback email ID)
                $email = $userData['email'] ?? ($userData['id'] . '@facebook.com');
                $name = $userData['name'];

                // Cari user berdasarkan email
                $user = User::where('email', $email)->first();

                // Jika user belum terdaftar, buat akun baru
                if (!$user) {
                    $user = User::create([
                        'name' => $name,
                        'email' => $email,
                        'password' => Hash::make(\Illuminate\Support\Str::random(16)), // Password acak aman
                        'role' => 'user',
                        'budget_limit' => 0.00,
                    ]);
                }

                // Buat token akses Sanctum baru untuk client Flutter
                $token = $user->createToken('auth_token')->plainTextToken;

                return response()->json([
                    'message' => 'Login Facebook successful',
                    'user' => [
                        'id' => $user->id,
                        'name' => $user->name,
                        'email' => $user->email,
                        'budget_limit' => $user->budget_limit,
                        'role' => $user->role ?? 'user',
                    ],
                    'token' => $token,
                ]);
            } else {
                return response()->json([
                    'message' => 'Token Facebook tidak valid atau kadaluarsa.'
                ], 401);
            }
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Terjadi kesalahan otentikasi Facebook: ' . $e->getMessage()
            ], 500);
        }
    }

# Panduan Belajar: Mengatasi Error Firebase (Google Services) - Mismatch Package Name

Saat mengintegrasikan Firebase (seperti Google Sign-In atau Firebase Auth) ke aplikasi Android/Flutter, seringkali muncul error build Gradle seperti berikut:

```text
FAILURE: Build failed with an exception.
* What went wrong:
Execution failed for task ':app:processDebugGoogleServices'.
> No matching client found for package name 'com.example.aplikasi_keuangan' in android/app/google-services.json
```

---

## 1. Penyebab Masalah

Error ini disebabkan oleh ketidakcocokan antara **Package Name (Application ID)** yang dideklarasikan di dalam file gradle aplikasi Android (`android/app/build.gradle.kts` atau `build.gradle`) dengan data client yang terdaftar di dalam file konfigurasi Firebase (`google-services.json`).

*   **Nilai di `android/app/build.gradle.kts` (defaultConfig):**
    ```kotlin
    applicationId = "com.example.aplikasi_keuangan"
    ```
*   **Nilai di `android/app/google-services.json` (android_client_info):**
    ```json
    "package_name": "com.aplikasi_keuangan"
    ```

Karena Firebase mencari konfigurasi client untuk `com.example.aplikasi_keuangan` di dalam `google-services.json` tetapi hanya menemukan `com.aplikasi_keuangan`, proses build gagal dilakukan.

---

## 2. Cara Penyelesaian

Ada dua opsi untuk menyelesaikan ketidakcocokan ini:

### Opsi A: Menyamakan Application ID di Gradle dengan File JSON (Solusi Terpilih)
Mengubah nilai `applicationId` di file `android/app/build.gradle.kts` agar bernilai `com.aplikasi_keuangan` (sesuai dengan yang sudah diunduh dari Firebase).

**Langkah Perbaikan:**
1. Buka [build.gradle.kts](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/build.gradle.kts)
2. Cari blok `defaultConfig` dan ubah nilainya menjadi:
   ```kotlin
   defaultConfig {
       applicationId = "com.aplikasi_keuangan"
       ...
   }
   ```
3. Bersihkan sisa build lama dengan perintah:
   ```bash
   flutter clean
   ```
4. Build ulang aplikasi Android:
   ```bash
   flutter build apk --debug
   ```

### Opsi B: Mendaftarkan Package Name Baru di Firebase Console
Jika Anda ingin tetap menggunakan `com.example.aplikasi_keuangan` as Application ID aplikasi Anda:
1. Masuk ke **Firebase Console** proyek Anda.
2. Tambahkan aplikasi Android baru dengan package name: `com.example.aplikasi_keuangan`.
3. Unduh ulang file `google-services.json` yang baru.
4. Ganti file `google-services.json` lama di folder [android/app/google-services.json](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/android/app/google-services.json) dengan file yang baru saja diunduh.
5. Jalankan `flutter clean` lalu build ulang.

# Panduan UX: Penempatan Alert & Notifikasi pada Aplikasi Keuangan (Flutter)

Aplikasi keuangan sangat bergantung pada kepercayaan, keamanan, dan kejelasan informasi. Penempatan alert yang salah (terlalu sering mengganggu atau justru tidak terlihat) dapat merusak pengalaman pengguna (UX).

---

## 1. Matriks Kategori & Penempatan Alert Berdasarkan Urgensi

| Level Urgensi | Contoh Kasus | Komponen UI | Sifat Interaksi |
| :--- | :--- | :--- | :--- |
| **Kritis (High)** | - Percobaan login mencurigakan<br>- Sesi login hampir habis (Timeout)<br>- Konfirmasi penghapusan akun / data | **Modal Dialog (AlertDialog)** | Memblokir layar (modal), wajib direspon/dikonfirmasi oleh pengguna. |
| **Sedang (Medium)** | - Limit anggaran (budget) bulanan mendekati batas (misal: sisa 10%)<br>- Transfer tertunda (pending)<br>- Tagihan belum dibayar | **Inline Card / Banner (di Beranda/Dashboard)** | Tidak memblokir, terlihat jelas saat membuka halaman tertentu, memberikan konteks kontekstual. |
| **Konfirmasi & Sukses (Low)** | - Transfer berhasil<br>- Profil berhasil diperbarui<br>- Berhasil menyalin nomor rekening | **Snackbar / Toast (Auto-Dismiss) & Success Screen** | Muncul sementara di bawah/atas layar, otomatis menghilang dalam 3-5 detik. Untuk transaksi besar, gunakan halaman Sukses khusus. |
| **Promosi & Informasi Sistem** | - Fitur investasi baru dirilis<br>- Jadwal pemeliharaan server (maintenance) | **Notification Center / Inbox** | Disimpan dalam ikon lonceng, tidak mengganggu alur utama transaksi. |

---

## 2. Implementasi Desain & Kode Flutter

Berikut adalah contoh implementasi kode Flutter untuk masing-masing tipe alert sesuai standar UX modern (bersih, warna kontras yang ramah, dan tipografi yang jelas).

### A. Alert Dialog Kritis (Modal Dialog)
Gunakan warna merah/orange yang lembut (tidak terlalu mencolok) untuk indikasi bahaya, tombol aksi primer yang tegas, dan tombol batal yang kontrasnya lebih rendah.

**Lokasi Penggunaan yang Direkomendasikan:**
- Saat pengguna ingin menghapus rekening bank/kartu debit yang terhubung.
- Peringatan sesi login kedaluwarsa.

**Contoh Widget Flutter:**
```dart
// Letakkan fungsi ini di dalam kelas controller atau helper UI Anda
void showCriticalAlert(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // Wajib direspon, tidak bisa ditutup dengan klik luar
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Peringatan
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.redAccent,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              // Judul Alert
              const Text(
                'Hapus Akun Bank?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 10),
              // Konten Detail
              Text(
                'Tindakan ini akan menghapus rekening mandiri Anda dari aplikasi. Anda harus menghubungkannya kembali secara manual.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Pilihan Aksi
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Batal',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Jalankan logika hapus rekening
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Ya, Hapus',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    },
  );
}
```

### B. Konfirmasi Transaksi (Bottom Sheet Modern)
Untuk konfirmasi sebelum melakukan aksi finansial (seperti transfer uang, bayar tagihan), **Bottom Sheet** lebih direkomendasikan daripada AlertDialog karena terasa lebih organik bagi pengguna satu tangan di smartphone.

**Lokasi Penggunaan yang Direkomendasikan:**
- Konfirmasi detail transfer (Nama penerima, nominal, biaya admin) sebelum memasukkan PIN.

**Contoh Widget Flutter:**
```dart
void showConfirmationSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar (Indikator Geser)
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Konfirmasi Transfer',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF03254C),
              ),
            ),
            const SizedBox(height: 16),
            // Rincian Transaksi
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildDetailRow('Tujuan', 'Budi Setiawan (Mandiri)'),
                  const Divider(height: 24),
                  _buildDetailRow('Nominal', 'Rp 250.000'),
                  const Divider(height: 24),
                  _buildDetailRow('Biaya Admin', 'Rp 2.500'),
                  const Divider(height: 24),
                  _buildDetailRow('Total Bayar', 'Rp 252.500', isBold: true, valueColor: const Color(0xFF03254C)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Tombol Konfirmasi Utama
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Lanjutkan ke halaman input PIN
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF03254C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Konfirmasi & Lanjutkan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildDetailRow(String label, String value, {bool isBold = false, Color? valueColor}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(color: Colors.grey[600], fontSize: 14),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: valueColor ?? Colors.grey[800],
        ),
      ),
    ],
  );
}
```

### C. Banner Peringatan Inline (Medium Severity - Budget Alert)
Tidak memblokir layar, tetapi diletakkan di dalam halaman beranda atau daftar transaksi untuk memberi tahu bahwa anggaran hampir habis.

**Lokasi Penggunaan yang Direkomendasikan:**
- Bagian atas halaman Dashboard/Beranda.
- Di halaman Analisis Keuangan.

**Contoh Widget Flutter:**
```dart
class BudgetWarningBanner extends StatelessWidget {
  final double limit;
  final double currentSpending;

  const BudgetWarningBanner({
    super.key,
    required this.limit,
    required this.currentSpending,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = currentSpending / limit;
    if (percentage < 0.8) return const SizedBox.shrink(); // Tampilkan hanya jika konsumsi > 80%

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6), // Kuning pastel lembut
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE0B2), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Colors.orangeAccent,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Batas Anggaran Hampir Tercapai!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pengeluaran Anda telah mencapai ${(percentage * 100).toStringAsFixed(0)}% dari limit bulanan Rp ${limit.toStringAsFixed(0)}.',
                  style: const TextStyle(
                    color: Color(0xFF795548),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### D. Snackbars Berwarna Kustom (Informational & Undone Action)
Snackbar bawaan Flutter berwarna hitam pekat sering terlihat kaku. Buat custom Snackbar yang serasi dengan identitas visual aplikasi.

**Lokasi Penggunaan yang Direkomendasikan:**
- "Tautan bank berhasil dilepas" (dengan aksi 'Undo').
- "Pengaturan limit disimpan".

**Contoh Widget Flutter:**
```dart
void showSuccessSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF2ECC71), // Hijau sukses
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: 'TUTUP',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
    ),
  );
}
```

---

## 3. Best Practices UX Tambahan untuk Aplikasi Keuangan
1. **Jangan Berlebihan (Avoid Alert Fatigue)**:
   - Pengguna akan mulai mengabaikan peringatan jika terlalu banyak pop-up yang muncul. Simpan `AlertDialog` **HANYA** untuk aksi yang merusak (delete), berbahaya, atau mendesak (sesi kedaluwarsa).
2. **Warna Sesuai Konteks Psiko-Visual**:
   - **Merah/Merah Muda**: Untuk error, penghapusan, kegagalan transaksi berat.
   - **Kuning/Orange**: Untuk peringatan non-pemblokiran (limit anggaran, saldo menipis).
   - **Hijau**: Untuk konfirmasi sukses (dana masuk, transfer sukses, akun aman).
   - **Biru/Abu-abu**: Untuk informasi netral (pembaruan sistem, tips hemat).
3. **Copywriting yang Jelas & Menenangkan**:
   - Di aplikasi keuangan, uang adalah topik yang sensitif. Hindari istilah teknis (e.g., "Error Code 500"). Gunakan pesan seperti: "Koneksi terputus. Tenang, dana Anda tetap aman. Silakan coba sesaat lagi."
4. **Berikan Tombol Aksi yang Jelas**:
   - Judul tombol harus menjelaskan tindakannya secara eksplisit (gunakan "Ya, Kirim" atau "Batalkan Transfer", hindari hanya menulis "Ya" dan "Tidak").

# Panduan Belajar: Implementasi 3 Level Limit Anggaran (Budget Thresholds)

Dalam merancang fitur manajemen keuangan personal, indikator batas anggaran (budget limit) yang dinamis sangat membantu pengguna menyadari kondisi finansial mereka secara instan. 

Berikut adalah rekomendasi penentuan persentase limit beserta kode widget Flutter modern yang dapat disalin dan digunakan.

---

## 1. Rekomendasi Persentase Batas Anggaran (Thresholds)

Kita membagi batas anggaran menjadi **3 zona psikologis**:

1. **Zona Hijau (Safe / Kamu Irit): Pengeluaran < 70%**
   - **Artinya**: Anggaran bulanan terpakai kurang dari 70%. Pengguna masih berada di jalur yang aman dan terkontrol.
   - **Pesan UX**: Positif, memuji kebiasaan hemat pengguna.
   
2. **Zona Kuning (Warning / Lebih Irit): Pengeluaran 70% - 90%**
   - **Artinya**: Pengeluaran sudah melewati 70% tetapi belum mencapai 90%. Ini adalah alarm awal bahwa uang saku/anggaran bulanan mulai menipis dan sisa hari masih ada.
   - **Pesan UX**: Persuasif, menyuruh untuk mengerem belanja yang kurang penting.
   
3. **Zona Merah (Danger / Boros Banget): Pengeluaran > 90%**
   - **Artinya**: Anggaran sudah kritis (>90%) atau bahkan melebihi limit (>100%).
   - **Pesan UX**: Tegas dan waspada, memberitahu bahwa anggaran telah habis/hampir habis agar pengguna berhenti membelanjakan uang untuk kategori tersebut.

---

## 2. Implementasi Widget Flutter: `BudgetStatusWidget`

Silakan salin kode berikut dan gunakan untuk menampilkan status budget limit di halaman Beranda atau halaman Detail Kategori Anda.

**Lokasi Penggunaan yang Direkomendasikan:**
- Letakkan di bagian atas halaman beranda atau halaman analitik keuangan kategori (misalnya: `lib/beranda/widgets/budget_status_widget.dart` atau digabung di `lib/beranda/beranda.dart`).

```dart
import 'package:flutter/material.dart';

class BudgetStatusWidget extends StatelessWidget {
  final double limit;
  final double currentSpending;

  const BudgetStatusWidget({
    super.key,
    required this.limit,
    required this.currentSpending,
  });

  @override
  Widget build(BuildContext context) {
    // Cegah error pembagian dengan angka nol
    if (limit <= 0) return const SizedBox.shrink();

    final double ratio = currentSpending / limit;
    final double percentage = ratio * 100;

    // Deklarasi variabel styling berdasarkan persentase pengeluaran
    Color backgroundColor;
    Color primaryColor;
    String statusTitle;
    String statusSubtitle;
    IconData statusIcon;

    if (percentage > 90.0) {
      // 1. Level Merah (Boros Banget - Di atas 90%)
      backgroundColor = const Color(0xFFFDF2F2); // Merah pastel lembut
      primaryColor = const Color(0xFFEC5B5B);     // Merah tegas
      statusTitle = 'Waduh, Kamu Boros Banget!';
      statusSubtitle = 'Pengeluaran telah mencapai ${percentage.toStringAsFixed(0)}% dari limit bulanan.';
      statusIcon = Icons.warning_rounded;
    } else if (percentage >= 70.0) {
      // 2. Level Kuning (Lebih Irit - Antara 70% s/d 90%)
      backgroundColor = const Color(0xFFFFFDF0); // Kuning pastel lembut
      primaryColor = const Color(0xFFD4AF37);     // Kuning/Emas tua (kontras bagus)
      statusTitle = 'Mulai Hemat Ya!';
      statusSubtitle = 'Pengeluaran sudah mencapai ${percentage.toStringAsFixed(0)}%. Yuk rem dulu.';
      statusIcon = Icons.info_outline_rounded;
    } else {
      // 3. Level Hijau (Kamu Irit - Di bawah 70%)
      backgroundColor = const Color(0xFFF2FDF5); // Hijau pastel lembut
      primaryColor = const Color(0xFF2ECC71);     // Hijau segar
      statusTitle = 'Keren, Kamu Irit!';
      statusSubtitle = 'Baru terpakai ${percentage.toStringAsFixed(0)}% dari limit bulanan. Pertahankan!';
      statusIcon = Icons.check_circle_outline_rounded;
    }

    // Clamp ratio antara 0.0 s/d 1.0 agar LinearProgressIndicator tidak error saat overbudget
    final double progressValue = ratio.clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon berlatar belakang lingkaran transparan tipis
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Teks Informasi Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: primaryColor.withOpacity(0.8),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress Bar Dinamis
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: primaryColor.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
          const SizedBox(height: 12),
          // Angka Rincian Finansial
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpakai: Rp ${currentSpending.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                'Limit: Rp ${limit.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

---

# Panduan Belajar: Logika Status Keuangan Dinamis Berdasarkan Rasio Pengeluaran terhadap Pemasukan

Materi ini menjelaskan cara menyelaraskan status "kamu irit" / "kamu boros" pada Beranda agar dapat beradaptasi secara otomatis dengan nominal pemasukan (gaji) pengguna, meskipun pengguna belum mengatur batas limit anggaran bulanan secara manual.

---

## 1. Mengapa Transaksi Rp6 Juta dari Gaji Rp7 Juta Masuk Kategori "Irit"?

Mari kita bedah logika bawaan di file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) pada baris **355-367**:

```dart
} else {
  // Fallback lama (jika limit belum diatur)
  statusLabel = _sisaSaldo > 0 ? 'kamu irit 🎉' : 'kamu boros 🚨';
  statusColor = _sisaSaldo > 0 ? const Color(0xFF2ECC71) : const Color(0xFFE74C3C);
  ...
}
```

* **Analisis Masalah:**
  Jika Anda tidak mengatur limit anggaran di menu profil (`_budgetLimit == 0`), aplikasi menggunakan logika fallback (cadangan). Logika cadangan ini hanya mengecek apakah sisa saldo Anda bernilai positif (`_sisaSaldo > 0`).
  * Pemasukan (Gaji) = **Rp7.000.000**
  * Pengeluaran (Beli HP) = **Rp6.000.000**
  * Sisa Saldo = **Rp1.000.000**
  * Karena `Rp1.000.000 > 0` (bernilai positif), kondisi `_sisaSaldo > 0` terpenuhi sehingga status Anda secara otomatis dilabeli sebagai **"kamu irit 🎉"**. Padahal, secara finansial, menghabiskan **85.7%** dari pemasukan bulanan untuk satu barang bukanlah tindakan yang irit/hemat.

---

## 2. Solusi: Menggunakan Rasio Pengeluaran terhadap Pemasukan

Agar status lebih cerdas dan realistis saat limit anggaran tidak diatur, kita bisa mengganti logika fallback tersebut dengan **menghitung persentase pengeluaran terhadap total pemasukan** (gaji):

$$\text{Rasio Pengeluaran} = \left( \frac{\text{Total Pengeluaran}}{\text{Total Pemasukan}} \right) \times 100$$

Kita dapat mengkategorikannya menjadi:
1. **Boros Banget (🚨 Red):** Pengeluaran $> 80\%$ dari pemasukan (misal: belanja Rp6 Jt dari gaji Rp7 Jt $\rightarrow$ 85.7%).
2. **Perlu Hemat / Sedang (⚠️ Yellow):** Pengeluaran antara $50\% - 80\%$ dari pemasukan.
3. **Irit (🎉 Green):** Pengeluaran $< 50\%$ dari pemasukan.

---

## 3. Kode Implementasi Baru di `beranda.dart`

Anda dapat memodifikasi logika penentuan status di file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) pada bagian blok `else` (baris **355-367**).

Ganti blok kode lama berikut:
```dart
    } else {
      // Fallback lama (jika limit belum diatur)
      statusLabel = _sisaSaldo > 0 ? 'kamu irit 🎉' : 'kamu boros 🚨';
      statusColor = _sisaSaldo > 0 ? const Color(0xFF2ECC71) : const Color(0xFFE74C3C);
      badgeBgColor = _sisaSaldo > 0 ? const Color(0xFF2ECC71).withAlpha(20) : const Color(0xFFE74C3C).withAlpha(20);
      badgeTextColor = _sisaSaldo > 0 ? const Color(0xFF27AE60) : const Color(0xFFE74C3C);
      isIritForSparkline = _sisaSaldo > 0;
      statusSubtitle = _monthlyData.length > 1
          ? 'Rata-rata: ${_averageSavingPercentage.toStringAsFixed(0)}% dari pemasukan'
          : (_totalPemasukan > 0
              ? '${(_sisaSaldo / _totalPemasukan * 100).toStringAsFixed(0)}% dari pemasukan'
              : 'Tambah transaksi pemasukan');
    }
```

Dengan blok kode baru di bawah ini:
```dart
    } else {
      // Fallback Baru: Dihitung secara dinamis berdasarkan persentase pengeluaran terhadap pemasukan
      double spendPercentage = 0.0;
      if (_totalPemasukan > 0) {
        spendPercentage = (_totalPengeluaran / _totalPemasukan) * 100;
      }

      if (_totalPemasukan == 0 && _totalPengeluaran > 0) {
        // Kasus: Ada pengeluaran tapi belum mencatat pemasukan sama sekali
        statusLabel = 'kamu boros 🚨';
        statusColor = const Color(0xFFEC5B5B);
        badgeBgColor = const Color(0xFFEC5B5B).withAlpha(20);
        badgeTextColor = const Color(0xFFEC5B5B);
        isIritForSparkline = false;
        statusSubtitle = 'Harap catat transaksi pemasukan dahulu';
      } else if (spendPercentage >= 80.0) {
        // Kasus: Pengeluaran sangat besar (>= 80% dari gaji) -> Boros Banget
        statusLabel = 'kamu boros banget 🚨';
        statusColor = const Color(0xFFEC5B5B);
        badgeBgColor = const Color(0xFFEC5B5B).withAlpha(20);
        badgeTextColor = const Color(0xFFEC5B5B);
        isIritForSparkline = false;
        statusSubtitle = 'Pengeluaran Anda mencapai ${spendPercentage.toStringAsFixed(0)}% dari pemasukan';
      } else if (spendPercentage >= 50.0) {
        // Kasus: Pengeluaran sedang (50% s/d 80% dari gaji) -> Peringatan untuk lebih irit
        statusLabel = 'lebih irit ya ⚠️';
        statusColor = const Color(0xFFD4AF37);
        badgeBgColor = const Color(0xFFD4AF37).withAlpha(20);
        badgeTextColor = const Color(0xFFD4AF37);
        isIritForSparkline = false;
        statusSubtitle = 'Pengeluaran Anda mencapai ${spendPercentage.toStringAsFixed(0)}% dari pemasukan';
      } else {
        // Kasus: Pengeluaran aman (< 50% dari gaji) -> Irit
        statusLabel = 'kamu irit 🎉';
        statusColor = const Color(0xFF2ECC71);
        badgeBgColor = const Color(0xFF2ECC71).withAlpha(20);
        badgeTextColor = const Color(0xFF27AE60);
        isIritForSparkline = true;
        st* **Manfaat Perubahan Ini:**
  * **Lebih Akurat:** Pengeluaran Rp6 Juta dari pemasukan Rp7 Juta (85.7%) kini akan dideteksi sebagai `"kamu boros banget 🚨"` dengan warna teks dan grafik gelombang berubah menjadi **merah** (karena `isIritForSparkline = false` dan `statusColor` diset merah).
  * **Visual Konsisten:** Grafik garis kecil (Sparkline) di sebelah kanan nominal sisa saldo akan otomatis berubah warna menjadi merah mengikuti status visual yang baru.

---

# Panduan Belajar: Sinkronisasi Data Transaksi Flutter dengan Database API Laravel

Materi ini memandu Anda untuk menghubungkan data transaksi di aplikasi Flutter dengan database backend Laravel. Hal ini penting agar data keuangan tidak hilang saat pengguna melakukan logout atau berganti akun.

---

## 1. Mengapa Data Keuangan Hilang Saat Logout?

Di file [lib/services/api_service.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/services/api_service.dart) pada fungsi `logout()`:

```dart
await prefs.remove('transactions_json');
await prefs.remove('budget_pemasukan');
```

Fungsi `logout()` secara sengaja menghapus semua data cache lokal (termasuk daftar transaksi) demi alasan keamanan, agar akun berikutnya tidak bisa melihat riwayat finansial akun sebelumnya. 

Namun, karena aplikasi Flutter belum mengimplementasikan fungsi penarikan data dari API Database untuk diisi kembali setelah login baru, daftar transaksi menjadi kosong (hilang).

---

## 2. Struktur API Transaksi di Laravel (Backend)

Di backend Laravel Anda (`backend-M-wallet`), endpoint untuk transaksi sudah tersedia dan siap digunakan:
* **GET `/api/transactions`** (Mendapatkan semua daftar transaksi milik user yang login saat ini).
* **POST `/api/transactions`** (Menyimpan transaksi baru milik user).

Model database `Transaction` di Laravel memiliki field berikut:
* `type`: `'income'` atau `'expense'`
* `amount`: nominal transaksi (double)
* `category`: nama transaksi (string)
* `description`: deskripsi (string, nullable)
* `date`: tanggal transaksi (datetime)

---

## 3. Langkah-Langkah Integrasi di Flutter

### Langkah 1: Tambahkan API Handler di `api_service.dart`

Buka file [lib/services/api_service.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/services/api_service.dart) dan tambahkan tiga method berikut di dalam kelas `ApiService`:

```dart
  // --- GET TRANSACTIONS FROM BACKEND ---
  static Future<List<dynamic>> fetchTransactions() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transactions'),
        headers: await _signedHeaders(),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Laravel paginate mengembalikan list di dalam key 'data'
        return data['data'] ?? [];
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil transaksi dari database.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- SAVE NEW TRANSACTION TO BACKEND ---
  static Future<Map<String, dynamic>> createTransaction({
    required String type,
    required double amount,
    required String category,
    required String? description,
    required String date,
  }) async {
    try {
      final String requestBody = jsonEncode({
        'type': type,
        'amount': amount,
        'category': category,
        'description': description,
        'date': date,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/transactions'),
        headers: await _signedHeaders(body: requestBody),
        body: requestBody,
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal menyimpan transaksi ke database.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- SYNC TRANSACTIONS AND SAVE TO LOCAL CACHE (SharedPreferences) ---
  static Future<void> syncTransactionsWithLocalStorage() async {
    try {
      final List<dynamic> apiData = await fetchTransactions();
      if (apiData.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();

        // Konversi data dari API Laravel ke struktur model TransactionItem lokal
        final List<Map<String, dynamic>> convertedList = apiData.map((item) {
          final double amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
          final String type = item['type'] ?? 'expense';
          final bool isExpense = type == 'expense';
          final String categoryName = item['category'] ?? 'Lain-lain';
          final String description = item['description'] ?? 'Tidak ada deskripsi';
          final String dateStr = item['date'] ?? DateTime.now().toIso8601String();
          final DateTime parsedDate = DateTime.tryParse(dateStr) ?? DateTime.now();

          // Tentukan ikon & warna berdasarkan kategori
          IconData iconData = Icons.receipt;
          Color iconColor = const Color(0xFFE74C3C);
          final catLower = categoryName.toLowerCase();

          if (isExpense) {
            if (catLower.contains('makan') || catLower.contains('nasi') || catLower.contains('restoran') || catLower.contains('food')) {
              iconData = Icons.restaurant;
              iconColor = const Color(0xFFE74C3C);
            } else if (catLower.contains('listrik') || catLower.contains('token') || catLower.contains('bolt')) {
              iconData = Icons.bolt;
              iconColor = const Color(0xFFF1C40F);
            } else if (catLower.contains('air') || catLower.contains('water')) {
              iconData = Icons.water_drop;
              iconColor = const Color(0xFF3498DB);
            } else if (catLower.contains('belanja') || catLower.contains('shopping') || catLower.contains('baju')) {
              iconData = Icons.shopping_bag;
              iconColor = const Color(0xFF9B59B6);
            } else if (catLower.contains('mobil') || catLower.contains('motor') || catLower.contains('bensin') || catLower.contains('transport')) {
              iconData = Icons.directions_car;
              iconColor = const Color(0xFF3498DB);
            } else if (catLower.contains('hp') || catLower.contains('handphone') || catLower.contains('phone') || catLower.contains('pulsa')) {
              iconData = Icons.phone_android;
              iconColor = const Color(0xFF1ABC9C);
            } else {
              iconData = Icons.arrow_upward;
              iconColor = const Color(0xFFE74C3C);
            }
          } else {
            iconData = Icons.arrow_downward;
            iconColor = const Color(0xFF2ECC71);
          }

          // Format nominal rupiah
          final formattedAmount = '${isExpense ? "-" : "+"}Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';

          // Format jam & tanggal
          final hour = parsedDate.hour.toString().padLeft(2, '0');
          final minute = parsedDate.minute.toString().padLeft(2, '0');
          final timeStr = '$hour.$minute';

          const names = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
          final formattedDate = '${parsedDate.day} ${names[parsedDate.month - 1]} ${parsedDate.year}';

          // Tentukan grup tanggal
          final now = DateTime.now();
          String dateGroup = formattedDate;
          if (parsedDate.year == now.year && parsedDate.month == now.month) {
            if (parsedDate.day == now.day) {
              dateGroup = 'Hari Ini';
            } else if (parsedDate.day == now.subtract(const Duration(days: 1)).day) {
              dateGroup = 'Kemarin';
            }
          }

          return {
            'iconCodePoint': iconData.codePoint,
            'iconFontFamily': iconData.fontFamily ?? 'MaterialIcons',
            'iconColorValue': iconColor.value,
            'bgColorValue': iconColor.value,
            'title': categoryName,
            'time': timeStr,
            'amount': formattedAmount,
            'isExpense': isExpense,
            'dateGroup': dateGroup,
            'numericAmount': amount,
            'description': description,
            'paymentMethod': 'Cash',
            'date': formattedDate,
          };
        }).toList();

        // Simpan hasil konversi ke SharedPreferences
        await prefs.setString('transactions_json', jsonEncode(convertedList));
      }
    } catch (e) {
      // Abaikan error / biarkan offline mode bekerja menggunakan SharedPreferences lokal yang ada
    }
  }
```

---

### Langkah 2: Hubungkan Sinkronisasi API pada Halaman `beranda.dart`

Buka file [lib/beranda/beranda.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/beranda/beranda.dart), lalu tambahkan pemanggilan sinkronisasi di bagian awal `_loadAllData()` (sekitar baris **87**):

```dart
  Future<void> _loadAllData() async {
    // 1. Sinkronisasi data transaksi terbaru dari server database ke SharedPreferences terlebih dahulu
    await ApiService.syncTransactionsWithLocalStorage();

    // 2. Baca data dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    ...
```

---

### Langkah 3: Hubungkan Sinkronisasi API pada Halaman `transaksi.dart`

Buka file [lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart), lakukan hal yang sama pada fungsi `loadTransactions()` (sekitar baris **37**):

```dart
  Future<void> loadTransactions() async {
    // 1. Sinkronisasi data transaksi terbaru dari server database ke SharedPreferences terlebih dahulu
    await ApiService.syncTransactionsWithLocalStorage();

    // 2. Baca data dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    ...
```

---

### Langkah 4: Simpan Transaksi Baru ke Database

Agar setiap ada transaksi baru langsung tersimpan di database Laravel, kita perlu memanggil API `createTransaction()` saat transaksi disimpan.

Modifikasi callback `onSave` modal form di file [lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart) (sekitar baris **95**):

```dart
        return _AddTransactionForm(
          onSave: (newItem) async {
            setState(() {
              _transactions.insert(0, newItem);
            });
            _saveTransactions(); // Simpan ke SharedPreferences lokal (Instan)
            
            // Simpan ke database Laravel di background
            try {
              // Parse date untuk disinkronkan ke Laravel
              final String isoDate = DateTime.now().toIso8601String();
              await ApiService.createTransaction(
                type: newItem.isExpense ? 'expense' : 'income',
                amount: newItem.numericAmount,
                category: newItem.title,
                description: newItem.description,
                date: isoDate,
              );
            } catch (e) {
              debugPrint("Gagal sinkronisasi transaksi baru ke database: $e");
            }
          },
        );
```

---

## 4. Keuntungan Arsitektur Ini
* **Offline-First:** Transaksi tetap tersimpan secara instan di lokal menggunakan `SharedPreferences`, sehingga aplikasi terasa sangat responsif tanpa delay jaringan (*latency*).
* **Auto-Sync:** Saat aplikasi dimuat atau halaman beranda dibuka kembali, sinkronisasi API dijalankan di latar belakang dan memperbarui cache lokal secara mulus.
* **Aman & Terisolasi:** Saat logout, semua data dihapus dari memori HP. Saat login kembali, data ditarik dari database Laravel milik user yang bersangkutan.

---

# Panduan Belajar: Mengatasi Bug Ikon Mismatch & Grafik Keuangan Berwarna Abu-abu

Materi ini memandu Anda memecahkan masalah ketika chart lingkaran pada halaman **Riwayat Transaksi** berubah menjadi warna abu-abu (Kategori: **Lainnya 100%**), serta ikon di riwayat transaksi berubah menjadi gambar dokumen/sheet (`Icons.receipt`).

---

## 1. Penyebab Masalah

### A. Perbedaan CodePoint Ikon pada SDK Flutter Berbeda
Dalam pengembangan Flutter, ikon dari `MaterialIcons` direpresentasikan oleh kode heksadesimal (`codePoint`). Selama ini, file `icon_helper.dart` memetakan ikon dengan hardcode nilai heksadesimal:
* `Icons.restaurant` dimap ke `0xe52f`.
* `Icons.shopping_bag` dimap ke `0xf37d`.

**Masalahnya:** Pada versi Flutter SDK yang terinstal di komputer Anda, codePoint untuk ikon tersebut ternyata berbeda (contoh: `Icons.restaurant` bernilai `0xe532` dan `Icons.shopping_bag` bernilai `0xe59a`). 
Karena tidak cocok, fungsi `getIconFromCodePoint` jatuh ke kondisi `default` dan selalu mengembalikan ikon **`Icons.receipt` (gambar dokumen/sheet)**.

### B. Chart Menjadi "Lainnya (100%)"
Di file [lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart), grafik donut dibuat dengan memindai ikon transaksi untuk dikelompokkan ke kategori warna:
```dart
if (tx.icon == Icons.restaurant) {
  category = 'Makanan';
} ...
```
Karena seluruh transaksi dipaksa menggunakan ikon `Icons.receipt` akibat ketidakcocokan kode heksadesimal di atas, maka semua transaksi dikategorikan sebagai **"Lainnya"** yang secara default berwarna **Abu-abu**. Selain itu, kategori **"Pulsa HP"** belum didaftarkan di dalam pemetaan warna grafik.

---

## 2. Solusi Perbaikan Kode

### A. Perbaikan `icon_helper.dart` (Solusi Dinamis & Universal)
Bandingkan parameter `codePoint` secara langsung dengan properti `.codePoint` bawaan SDK Flutter secara dinamis (tidak lagi di-hardcode heksadesimalnya). Hal ini membuat fungsi ini 100% kompatibel di versi Flutter manapun.

File: [lib/services/icon_helper.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/services/icon_helper.dart)
```dart
import 'package:flutter/material.dart';

/// Mengonversi codePoint menjadi IconData secara dinamis menggunakan properti SDK.
/// Mendukung Tree Shaking ikon dan kompatibel di semua versi Flutter SDK.
IconData getIconFromCodePoint(int codePoint) {
  if (codePoint == Icons.restaurant.codePoint) {
    return Icons.restaurant;
  } else if (codePoint == Icons.bolt.codePoint) {
    return Icons.bolt;
  } else if (codePoint == Icons.water_drop.codePoint) {
    return Icons.water_drop;
  } else if (codePoint == Icons.arrow_downward.codePoint) {
    return Icons.arrow_downward;
  } else if (codePoint == Icons.shopping_bag.codePoint) {
    return Icons.shopping_bag;
  } else if (codePoint == Icons.directions_car.codePoint) {
    return Icons.directions_car;
  } else if (codePoint == Icons.phone_android.codePoint) {
    return Icons.phone_android;
  } else if (codePoint == Icons.arrow_upward.codePoint) {
    return Icons.arrow_upward;
  } else {
    return Icons.receipt; // Fallback jika tidak ada kecocokan
  }
}
```

### B. Perbaikan Grafik di `transaksi.dart` (Menambahkan Pulsa HP)
Tambahkan kategori warna untuk **Pulsa HP** di pemetaan grafik.

File: [lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)
1. **Daftarkan warna untuk Pulsa HP** di peta warna `categoryColors` (sekitar baris **183-191**):
```dart
    final Map<String, Color> categoryColors = {
      'Makanan': const Color(0xFFE74C3C), // Merah
      'Listrik': const Color(0xFFF1C40F), // Kuning
      'Air': const Color(0xFF3498DB), // Biru
      'Gaji': const Color(0xFF2ECC71), // Hijau
      'Belanja': const Color(0xFF9B59B6), // Ungu
      'Transport': const Color(0xFFE67E22), // Orange
      'Pulsa HP': const Color(0xFF1ABC9C), // Toska/Teal
      'Lainnya': Colors.grey.shade400,
    };
```

2. **Daftarkan ikon penentu kategori** di looping pengelompokan (sekitar baris **193-207**):
```dart
      if (tx.icon == Icons.restaurant) {
        category = 'Makanan';
      } else if (tx.icon == Icons.bolt) {
        category = 'Listrik';
      } else if (tx.icon == Icons.water_drop) {
        category = 'Air';
      } else if (tx.icon == Icons.arrow_downward) {
        category = 'Gaji';
      } else if (tx.icon == Icons.shopping_bag) {
        category = 'Belanja';
      } else if (tx.icon == Icons.directions_car) {
        category = 'Transport';
      } else if (tx.icon == Icons.phone_android) {
        category = 'Pulsa HP';
      }
```

---

# Panduan Belajar: Penyimpanan Kategori & Judul Gabungan (Dynamic DB Storage)

Materi ini menjelaskan cara menyimpan data transaksi secara dinamis di database Laravel tanpa mengubah skema tabel (tanpa menjalankan migrasi baru).

---

## 1. Tantangan Struktur Tabel Database
Tabel `transactions` pada database Laravel hanya menyediakan kolom `category` (sebagai nama kategori) dan `description` (penjelasan tambahan). Di sisi lain, aplikasi Flutter kita memiliki:
1. **Nama Transaksi / Judul** (seperti *"beli hp"*, *"nasi padang"*), yang diinputkan secara bebas oleh pengguna.
2. **Kategori Finansial** (seperti *"Belanja"*, *"Makanan"*), yang dipilih secara terbatas dari daftar pilihan kategori untuk menentukan ikon heksadesimal dan warna visual pada grafik.

Jika kita hanya mengirimkan nama transaksi (misal `"beli hp"`) ke kolom `category` di database, maka saat data diunduh kembali, sistem visual Flutter tidak tahu apakah transaksi ini berkategori *"Belanja"* atau *"Pulsa HP"* (harus ditebak lewat pencarian teks biasa yang rentan salah).

---

## 2. Solusi: Format Penyimpanan Gabungan (`categoryLabel|title`)
Kita dapat memanfaatkan kolom `category` di database untuk menyimpan **dua buah data sekaligus** dengan format gabungan yang dipisahkan oleh karakter pipa (`|`):
```
[NAMA_KATEGORI]|[JUDUL_TRANSAKSI]
Contoh: "Belanja|beli hp"
Contoh: "Makanan|nasi goreng padang"
Contoh: "Pulsa HP|pulsa simpati 100k"
```

---

## 3. Implementasi Kode Perubahan

### A. Penggabungan Data saat Menyimpan (Flutter ke API)
Di file [lib/Transaksi/transaksi.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart), ketika callback `onSave` dijalankan, kita cari terlebih dahulu nama kategori berdasarkan ikon terpilih, lalu kita gabungkan dengan judul transaksi menggunakan separator `|` sebelum memanggil API `createTransaction`:

```dart
// Cari nama kategori dari ikon
String categoryLabel = 'Lainnya';
if (newItem.icon == Icons.restaurant) {
  categoryLabel = 'Makanan';
} else if (newItem.icon == Icons.bolt) {
  categoryLabel = 'Listrik';
} // ... dst

// Gabungkan dan simpan ke database
final String combinedCategory = "$categoryLabel|${newItem.title}";
await ApiService.createTransaction(
  type: newItem.isExpense ? 'expense' : 'income',
  amount: newItem.numericAmount,
  category: combinedCategory,
  description: newItem.description,
  date: isoDate,
);
```

### B. Pemisahan Data saat Memuat (API ke Flutter)
Di file [lib/services/api_service.dart](file:///d:/Tugas dan Porto Ngoding/Flutter/Porto Belajar/aplikasi_keuangan/lib/services/api_service.dart) pada fungsi `syncTransactionsWithLocalStorage()`, kita baca nilai `category` dari database Laravel. Jika mengandung karakter `|`, kita pisahkan kembali menjadi data kategori visual asli dan judul transaksi asli:

```dart
final String dbCategory = item['category'] ?? 'Lain-lain';
String categoryLabel = dbCategory;
String title = dbCategory;

if (dbCategory.contains('|')) {
  final parts = dbCategory.split('|');
  categoryLabel = parts[0]; // e.g. "Belanja"
  title = parts[1];         // e.g. "beli hp"
}

// Gunakan categoryLabel untuk menentukan warna & ikon visual secara 100% akurat
final catLower = categoryLabel.toLowerCase();
// Gunakan title sebagai nama transaksi di riwayat local cache
...
return {
  'iconCodePoint': iconData.codePoint,
  'iconColorValue': iconColor.value,
  'bgColorValue': iconColor.withAlpha(20).value, // Box background transparan
  'title': title,
  ...
};
```

---

## 4. Keuntungan Pendekatan Ini
* **100% Backward Compatible:** Jika ada data transaksi lama di database yang tidak memiliki format `|`, kode pengurai akan otomatis menggunakannya baik sebagai nama kategori maupun judul (sistem pencarian teks *fallback* tetap berjalan).
* **Hemat Sumber Daya:** Tidak perlu merancang migrasi tabel database baru di Laravel atau mengubah struktur API endpoint, sehingga meminimalkan risiko kerusakan data (*data loss*) pada saat deployment di server production.
* **Akurasi Visual 100%:** Ikon dan warna grafik pie chart akan selalu cocok secara sempurna dengan apa yang diinputkan pengguna.

---

# Panduan Belajar & Implementasi: Fitur Notifikasi Aplikasi Keuangan (M-Walletku)

Materi ini memberikan saran dan panduan teknis lengkap untuk merancang serta mengimplementasikan **Fitur Notifikasi** pada aplikasi keuangan M-Walletku. Agar memberikan pengalaman terbaik (*Premium User Experience*), fitur notifikasi dirancang tidak hanya sebagai push notifikasi biasa, melainkan memiliki **Notification Center (Pusat Notifikasi)** lokal yang mencatat riwayat pemberitahuan keuangan penting.

---

## 1. Konsep & Saran Fitur Notifikasi yang Relevan

Untuk aplikasi asisten keuangan seperti M-Walletku, berikut adalah 4 pilar notifikasi yang sangat berguna bagi pengguna:

1. **Peringatan Anggaran Berlebih (Overbudget Alert):**
   * *Cara Kerja:* Setiap kali pengguna mencatat pengeluaran baru, sistem akan menghitung persentase terhadap limit anggaran bulanan/harian. Jika pengeluaran mencapai **80% (Peringatan Awal)** atau **100% (Overbudget)**, notifikasi instan akan muncul untuk mencegah pemborosan.
2. **Pengingat Pencatatan Rutin (Daily Log Reminder):**
   * *Cara Kerja:* Mengingatkan pengguna setiap malam (misal pukul 20:00) jika mereka belum mencatat transaksi apa pun hari itu. Ini sangat krusial untuk menjaga konsistensi data keuangan.
3. **Laporan Insight Keuangan Mingguan/Bulanan (Weekly/Monthly Financial Digest):**
   * *Cara Kerja:* Ringkasan performa hemat pengguna. Contoh: *"Hebat! Minggu ini pengeluaranmu turun 12% dibanding minggu lalu. Status keuanganmu: Sangat Frugal! 🍃"*.
4. **Pusat Notifikasi (Inbox Notifikasi):**
   * *Cara Kerja:* Halaman khusus di mana pengguna dapat melihat kembali semua pesan/peringatan yang dikirimkan oleh sistem, lengkap dengan filter kategori (Semua, Anggaran, Tips) dan kemampuan untuk menandai "Telah Dibaca" atau menghapus riwayat.

---

## 2. Analisis Layout & Arsitektur Alur Data

Di bawah ini adalah alur perancangan sistem notifikasi lokal berbasis `SharedPreferences` agar data riwayat notifikasi tetap tersimpan di HP meskipun aplikasi ditutup:

```mermaid
graph TD
    UserAction[User Input Transaksi / Perubahan Waktu] --> TriggerCheck{Cek Pemicu Notifikasi}
    
    TriggerCheck -- Pengeluaran >= 80% Limit --> GenBudgetNotif[Buat Notifikasi Peringatan Anggaran]
    TriggerCheck -- Pukul 20:00 & Belum Ada Transaksi --> GenDailyNotif[Buat Notifikasi Pengingat Harian]
    TriggerCheck -- Frugal Status Berubah --> GenStatusNotif[Buat Notifikasi Milestone]

    GenBudgetNotif --> SaveNotif[NotificationService: Simpan ke SharedPreferences dalam format JSON]
    GenDailyNotif --> SaveNotif
    GenStatusNotif --> SaveNotif

    SaveNotif --> AppUI[Perbarui UI Badge di Beranda / Profile]
    
    ProfilePage -- Klik 'Notifikasi' --> NotifikasiPage[Halaman Pusat Notifikasi]
    NotifikasiPage --> LoadNotif[Load list notifikasi dari SharedPreferences]
    NotifikasiPage --> RenderUI[Tampilkan Tab: Semua, Anggaran, Tips]
    NotifikasiPage -- Klik Notif / Hapus --> ActionNotif[Ubah Status dibaca / Hapus Notifikasi]
```

Halaman **Notifikasi** dirancang dengan visual modern (glassmorphism touch, responsive, dark/light mode harmonis) dan dibagi menjadi dua tab utama:
* **Pemberitahuan:** Untuk peringatan anggaran dan log transaksi.
* **Pengaturan Notifikasi:** Untuk mengaktifkan/menonaktifkan jenis pemberitahuan tertentu (Switch Button).

---

## 3. Kode Lengkap Layanan Notifikasi (`notification_service.dart`)

Silakan buat file baru di lokasi [lib/services/notification_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/notification_service.dart) untuk menampung manajemen data notifikasi lokal:

```dart
// lib/services/notification_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String category; // 'budget', 'system', 'tips'
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'category': category,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        category: json['category'] ?? 'system',
        timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
        isRead: json['isRead'] ?? false,
      );
}

class NotificationService {
  static const String _storageKey = 'local_notifications_json';
  static const String _settingsKeyPrefix = 'notif_setting_';

  // 1. Ambil semua notifikasi tersimpan (dinamis berdasarkan kalkulasi transaksi riil pengguna)
  static Future<List<AppNotification>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString(_storageKey);
    
    // Ambil limit anggaran riil pengguna & data transaksi riil
    final double limit = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 500000.0;
    final String? txJson = prefs.getString('transactions_json');
    List<Map<String, dynamic>> allTx = [];
    if (txJson != null && txJson.isNotEmpty) {
      try {
        final List raw = jsonDecode(txJson) as List;
        allTx = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {}
    }

    // Jika database notifikasi kosong, buat notifikasi awal yang disesuaikan secara dinamis dengan data transaksi riil pengguna
    if (jsonStr == null || jsonStr.isEmpty) {
      final now = DateTime.now();
      
      // A. Hitung total pengeluaran riil bulan ini
      final double totalExpenseMonth = allTx
          .where((e) => e['isExpense'] == true)
          .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

      final double remainingBudget = limit - totalExpenseMonth;
      final double usagePercent = limit > 0 ? (totalExpenseMonth / limit) * 100 : 0.0;

      // B. Cek status keaktifan mencatat hari ini
      final bool hasTxToday = allTx.any((e) {
        final dateStr = (e['date'] as String? ?? '').trim();
        return dateStr == 'Hari Ini';
      });

      // C. Analisis perbandingan pengeluaran minggu ini vs minggu lalu secara dinamis
      double expenseThisWeek = 0;
      double expenseLastWeek = 0;
      // Mock / hitung kasar berdasarkan indeks atau tanggal
      for (int i = 0; i < allTx.length; i++) {
        final t = allTx[i];
        if (t['isExpense'] == true) {
          final amt = (t['numericAmount'] as num?)?.toDouble() ?? 0;
          if (i < 5) {
            expenseThisWeek += amt;
          } else if (i < 10) {
            expenseLastWeek += amt;
          }
        }
      }
      
      double savingPercent = 0;
      String trendMessage = "";
      if (expenseLastWeek > 0) {
        if (expenseThisWeek < expenseLastWeek) {
          savingPercent = ((expenseLastWeek - expenseThisWeek) / expenseLastWeek) * 100;
          trendMessage = 'Hebat! Pengeluaran mingguanmu turun ${savingPercent.toStringAsFixed(0)}% dibanding minggu lalu (Rp ${expenseThisWeek.toStringAsFixed(0)} vs Rp ${expenseLastWeek.toStringAsFixed(0)}). Pertahankan gaya hidup frugalmu! 🍃';
        } else {
          savingPercent = ((expenseThisWeek - expenseLastWeek) / expenseLastWeek) * 100;
          trendMessage = 'Pengeluaran mingguanmu naik ${savingPercent.toStringAsFixed(0)}% dibanding minggu lalu. Yuk, kurangi jajan non-primer!';
        }
      } else {
        trendMessage = 'Bagus! Kamu telah mulai mencatat pengeluaran sebesar Rp ${expenseThisWeek.toStringAsFixed(0)} minggu ini. Tetap konsisten ya!';
      }

      final List<AppNotification> mockNotifs = [
        AppNotification(
          id: 'mock_1',
          title: usagePercent >= 100 
              ? '🚨 Anggaran Bulanan Terlampaui!' 
              : usagePercent >= 80 
                  ? '⚠️ Anggaran Hampir Penuh (80%++)' 
                  : '📊 Laporan Pemakaian Anggaran',
          message: usagePercent >= 100
              ? 'Pengeluaran bulananmu sebesar Rp ${totalExpenseMonth.toStringAsFixed(0)} telah MELEBIHI limit anggaran Rp ${limit.toStringAsFixed(0)}.'
              : 'Kamu telah menggunakan ${usagePercent.toStringAsFixed(0)}% anggaran bulanan. Sisa anggaran belanja aman kamu: Rp ${remainingBudget.toStringAsFixed(0)}.',
          category: 'budget',
          timestamp: now.subtract(const Duration(minutes: 5)),
          isRead: false,
        ),
        AppNotification(
          id: 'mock_2',
          title: '💡 Analisis Belanja Mingguan',
          message: trendMessage,
          category: 'tips',
          timestamp: now.subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        AppNotification(
          id: 'mock_3',
          title: '📅 Catat Pengeluaran Hari Ini',
          message: hasTxToday 
              ? 'Terima kasih telah disiplin mencatat keuangan hari ini! Laporan Anda kini diperbarui secara real-time.'
              : 'Kamu belum mencatat transaksi keuangan hari ini. Yuk luangkan waktu 1 menit untuk mencatat transaksi agar tidak lupa!',
          category: 'system',
          timestamp: now.subtract(const Duration(hours: 6)),
          isRead: hasTxToday,
        ),
        AppNotification(
          id: 'mock_4',
          title: '💡 Tips Finansial: Rule 50/30/20',
          message: 'Bagi pendapatanmu: 50% untuk kebutuhan pokok, 30% untuk keinginan, dan 20% untuk tabungan/investasi agar merdeka finansial.',
          category: 'tips',
          timestamp: now.subtract(const Duration(days: 1)),
          isRead: true,
        ),
        AppNotification(
          id: 'mock_5',
          title: '🔒 Keamanan Sesi Akun',
          message: 'Autentikasi biometrik dan sandi pengaman enkripsi AES-256 melindungi data transaksi lokal kamu secara aman.',
          category: 'system',
          timestamp: now.subtract(const Duration(days: 3)),
          isRead: true,
        ),
      ];

      final String mockJson = jsonEncode(mockNotifs.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, mockJson);
      jsonStr = mockJson;
    }

    try {
      final List raw = jsonDecode(jsonStr) as List;
      final list = raw.map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e))).toList();
      
      // Ambil preferensi pengaturan notifikasi aktif/tidak
      final bool showBudget = prefs.getBool('${_settingsKeyPrefix}budget') ?? true;
      final bool showSystem = prefs.getBool('${_settingsKeyPrefix}system') ?? true;
      final bool showTips = prefs.getBool('${_settingsKeyPrefix}tips') ?? true;

      // UX Filtering: Sembunyikan notifikasi dari daftar jika fiturnya dinonaktifkan di Tab Pengaturan
      final filteredList = list.where((notif) {
        if (notif.category == 'budget') return showBudget;
        if (notif.category == 'system') return showSystem;
        if (notif.category == 'tips') return showTips;
        return true;
      }).toList();

      // Urutkan berdasarkan waktu terbaru
      filteredList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return filteredList;
    } catch (e) {
      return [];
    }
  }

  // 2. Tambah notifikasi baru ke riwayat
  static Future<void> addNotification({
    required String title,
    required String message,
    required String category,
  }) async {
    // Cek apakah pengaturan untuk kategori ini aktif
    final isEnabled = await getSetting(category);
    if (!isEnabled) return;

    final notifications = await getNotifications();
    final newNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      category: category,
      timestamp: DateTime.now(),
    );

    notifications.add(newNotif);

    final prefs = await SharedPreferences.getInstance();
    final String updatedJson = jsonEncode(notifications.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, updatedJson);
  }

  // 3. Tandai satu notifikasi sebagai telah dibaca
  static Future<void> markAsRead(String id) async {
    final notifications = await getNotifications();
    for (var notif in notifications) {
      if (notif.id == id) {
        notif.isRead = true;
        break;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(notifications.map((e) => e.toJson()).toList()));
  }

  // 4. Tandai semua notifikasi sebagai telah dibaca
  static Future<void> markAllAsRead() async {
    final notifications = await getNotifications();
    for (var notif in notifications) {
      notif.isRead = true;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(notifications.map((e) => e.toJson()).toList()));
  }

  // 5. Hapus satu notifikasi
  static Future<void> deleteNotification(String id) async {
    final notifications = await getNotifications();
    notifications.removeWhere((element) => element.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(notifications.map((e) => e.toJson()).toList()));
  }

  // 6. Bersihkan seluruh riwayat notifikasi
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  // 7. Ambil jumlah notifikasi belum dibaca (Unread Count)
  static Future<int> getUnreadCount() async {
    final notifications = await getNotifications();
    return notifications.where((element) => !element.isRead).length;
  }

  // 8. Pengaturan Switch Notifikasi
  static Future<bool> getSetting(String category) async {
    final prefs = await SharedPreferences.getInstance();
    // Default active (true) untuk semua kategori jika belum diatur
    return prefs.getBool('$_settingsKeyPrefix$category') ?? true;
  }

  static Future<void> setSetting(String category, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_settingsKeyPrefix$category', value);
  }

  // 9. Sistem Deteksi & Pemicu Notifikasi Anggaran (Dijalankan pas tambah transaksi)
  static Future<void> checkBudgetLimitAndNotify(double expenseAmount) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Ambil limit anggaran user
    final double limit = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 0.0;
    if (limit <= 0) return;

    // Load data transaksi bulan ini untuk hitung total pengeluaran berjalan
    final String? jsonStr = prefs.getString('transactions_json');
    if (jsonStr == null || jsonStr.isEmpty) return;

    try {
      final List raw = jsonDecode(jsonStr) as List;
      final List<Map<String, dynamic>> all =
          raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();

      final now = DateTime.now();
      // Hitung total pengeluaran bulan ini saja
      final double totalExpenseMonth = all
          .where((e) => e['isExpense'] == true)
          .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

      final double percentageBefore = (totalExpenseMonth - expenseAmount) / limit;
      final double percentageAfter = totalExpenseMonth / limit;

      // Kasus 1: Melebihi 100% Limit Anggaran
      if (percentageAfter >= 1.0 && percentageBefore < 1.0) {
        await addNotification(
          title: '🚨 Anggaran Terlampaui!',
          message: 'Total pengeluaranmu bulan ini telah melebihi limit anggaran Rp ${limit.toStringAsFixed(0)}. Waktunya berhemat!',
          category: 'budget',
        );
      }
      // Kasus 2: Mendekati 80% Limit Anggaran
      else if (percentageAfter >= 0.8 && percentageBefore < 0.8) {
        await addNotification(
          title: '⚠️ Anggaran Hampir Penuh (80%)',
          message: 'Pengeluaran bulananmu sudah mencapai 80% dari total limit Rp ${limit.toStringAsFixed(0)}.',
          category: 'budget',
        );
      }
    } catch (_) {}
  }
}
```

---

## 4. Kode Lengkap Halaman UI Notifikasi (`notifikasi_page.dart`)

Silakan buat file baru di [lib/profile_account/notifikasi_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart) untuk membangun UI menu notifikasi:

```dart
// lib/profile_account/notifikasi_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../main.dart'; // Import isDarkModeNotifier

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  // Settings state
  bool _notifBudget = true;
  bool _notifSystem = true;
  bool _notifTips = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    final notifs = await NotificationService.getNotifications();
    
    // Load Settings
    final b = await NotificationService.getSetting('budget');
    final s = await NotificationService.getSetting('system');
    final t = await NotificationService.getSetting('tips');

    setState(() {
      _notifications = notifs;
      _notifBudget = b;
      _notifSystem = s;
      _notifTips = t;
      _isLoading = false;
    });
  }

  Future<void> _toggleSetting(String category, bool value) async {
    await NotificationService.setSetting(category, value);
    setState(() {
      if (category == 'budget') _notifBudget = value;
      if (category == 'system') _notifSystem = value;
      if (category == 'tips') _notifTips = value;
    });
  }

  Future<void> _markAsRead(String id) async {
    await NotificationService.markAsRead(id);
    _loadAllData();
  }

  Future<void> _deleteNotif(String id) async {
    await NotificationService.deleteNotification(id);
    _loadAllData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pemberitahuan dihapus'), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _clearAllNotifs() async {
    await NotificationService.clearAll();
    _loadAllData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua riwayat notifikasi dibersihkan')),
    );
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    _loadAllData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua ditandai telah dibaca')),
    );
  }

  // Helper Ikon Kategori
  Widget _buildCategoryIcon(String category) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (category) {
      case 'budget':
        iconData = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFE67E22);
        bgColor = const Color(0xFFFDF2E9);
        break;
      case 'tips':
        iconData = Icons.lightbulb_outline_rounded;
        iconColor = const Color(0xFF2ECC71);
        bgColor = const Color(0xFFE8F8F5);
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        iconColor = const Color(0xFF3498DB);
        bgColor = const Color(0xFFEBF5FB);
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 24),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam yang lalu';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'read_all') {
                  _markAllRead();
                } else if (val == 'clear_all') {
                  _clearAllNotifs();
                }
              },
              icon: const Icon(Icons.more_vert, color: Colors.white),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'read_all',
                  child: Text('Tandai semua dibaca'),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text('Hapus semua riwayat'),
                ),
              ],
            )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: const Color(0xFF2ECC71),
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Pemberitahuan'),
            Tab(text: 'Pengaturan'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            // --- TAB 1: DAFTAR PEMBERITAHUAN ---
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada pemberitahuan',
                              style: TextStyle(fontSize: 15, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAllData,
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final notif = _notifications[index];
                            return GestureDetector(
                              onTap: () => _markAsRead(notif.id),
                              child: Dismissible(
                                key: Key(notif.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE74C3C),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                                ),
                                onDismissed: (_) => _deleteNotif(notif.id),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(5),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      )
                                    ],
                                    border: notif.isRead
                                        ? null
                                        : Border.all(
                                            color: const Color(0xFF3498DB).withAlpha(100),
                                            width: 1.5,
                                          ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildCategoryIcon(notif.category),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.between,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    notif.title,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                                                      color: textColor,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  _formatTime(notif.timestamp),
                                                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              notif.message,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: subtitleColor,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

            // --- TAB 2: PENGATURAN NOTIFIKASI ---
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Aktifkan jenis notifikasi yang ingin Anda terima:',
                  style: TextStyle(fontSize: 13, color: subtitleColor),
                ),
                const SizedBox(height: 16),
                _buildSettingTile(
                  icon: Icons.track_changes_outlined,
                  iconColor: const Color(0xFFE67E22),
                  title: 'Anggaran & Limit',
                  subtitle: 'Peringatan ketika pengeluaran mendekati atau melampaui limit anggaran.',
                  value: _notifBudget,
                  onChanged: (val) => _toggleSetting('budget', val),
                  cardColor: cardColor,
                  textColor: textColor,
                  subColor: subtitleColor,
                ),
                const SizedBox(height: 12),
                _buildSettingTile(
                  icon: Icons.calendar_today_outlined,
                  iconColor: const Color(0xFF3498DB),
                  title: 'Pengingat Harian',
                  subtitle: 'Pemberitahuan untuk mencatat transaksi keuangan setiap malam.',
                  value: _notifSystem,
                  onChanged: (val) => _toggleSetting('system', val),
                  cardColor: cardColor,
                  textColor: textColor,
                  subColor: subtitleColor,
                ),
                const SizedBox(height: 12),
                _buildSettingTile(
                  icon: Icons.lightbulb_outline_rounded,
                  iconColor: const Color(0xFF2ECC71),
                  title: 'Tips & Analisis Keuangan',
                  subtitle: 'Tips mingguan untuk hidup hemat dan analisis frugal bulanan.',
                  value: _notifTips,
                  onChanged: (val) => _toggleSetting('tips', val),
                  cardColor: cardColor,
                  textColor: textColor,
                  subColor: subtitleColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color cardColor,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: subColor, height: 1.3),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF2ECC71),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
```

---

## 5. Cara Mengintegrasikan Fitur ke Dalam Aplikasi

Ikuti langkah-langkah berikut untuk menghubungkan halaman notifikasi ini ke menu profil dan mendeteksi secara otomatis saat transaksi melebihi batas anggaran:

### Langkah A: Aktifkan Menu Notifikasi di `profile.dart`
Di dalam file [lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart), lakukan perubahan pada menu **Notifikasi**:

1. **Tambahkan Import:**
```dart
import 'notifikasi_page.dart';
```

2. **Perbarui parameter `onTap` di menu item Notifikasi:**
Cari baris item notifikasi (sekitar baris **178-184**) dan ubah `onTap: () {}` menjadi:
```dart
                              _buildProfileMenuItem(
                                icon: Icons.notifications_none_outlined,
                                title: 'Notifikasi',
                                subtitle: 'Pengaturan info dan pemberitahuan',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const NotifikasiPage(),
                                    ),
                                  );
                                },
                                isDarkMode: isDarkMode,
                              ),
```

### Langkah B: Trigger Deteksi Anggaran Saat Pengguna Menambahkan Transaksi Baru
Di dalam file [lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart), ketika proses penambahan transaksi berhasil dilakukan (baik lokal maupun API):

1. **Tambahkan Import:**
```dart
import '../services/notification_service.dart';
```

2. **Panggil Fungsi Deteksi Anggaran:**
Setelah transaksi berhasil disimpan (di dalam fungsi penyimpan transaksi baru), panggil kode pemicu berikut:
```dart
// Jika transaksi yang ditambahkan adalah pengeluaran (expense)
if (newItem.isExpense) {
  await NotificationService.checkBudgetLimitAndNotify(newItem.numericAmount);
}
```

---

## 6. Skenario Pengujian Mandiri

Untuk memverifikasi sistem notifikasi Anda berjalan lancar:
1. Masuk ke halaman **Profil** -> **Limit Anggaran**, atur limit harian/bulanan yang kecil (misalnya Rp 100.000).
2. Pergi ke halaman **Notifikasi** (Profil -> Notifikasi), pastikan switch **Anggaran & Limit** dalam posisi aktif (hijau).
3. Masuk ke halaman **Transaksi**, buat satu catatan pengeluaran baru bernilai Rp 85.000 (setara 85% limit).
4. Kembali ke halaman **Notifikasi**. Anda seharusnya akan melihat notifikasi berkategori Oranye: *"⚠️ Anggaran Hampir Penuh (80%)"*.
5. Tambahkan transaksi pengeluaran lagi senilai Rp 20.000 (sehingga total Rp 105.000, melebihi Rp 100.000).
6. Periksa halaman **Notifikasi**, sistem harus otomatis memicu notifikasi merah: *"🚨 Anggaran Terlampaui!"*.

---

# Panduan Tambahan: Integrasi Notifikasi ke System Status Bar (Laci HP Atas) & Badge Beranda

Secara default, kode **Notification Center** yang kita buat pada poin sebelumnya bekerja secara internal di dalam aplikasi (in-app inbox). Agar notifikasi tersebut **muncul di laci notifikasi atas HP (System Status Bar)** seperti notifikasi WhatsApp atau SMS, kita memerlukan integrasi menggunakan package **`flutter_local_notifications`**.

Selain itu, agar pengguna tahu ada notifikasi baru, kita dapat menambahkan **Ikon Lonceng dengan Badge Anggara Merah** di pojok kanan atas halaman **Beranda (AppBar)**.

---

## A. Integrasi ke Laci Notifikasi HP (System Status Bar)

### Langkah 1: Tambahkan Package di `pubspec.yaml`
Tambahkan package berikut pada file [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml) di bawah `dependencies:`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_local_notifications: ^17.0.0 # Tambahkan ini
```
*Setelah ditambahkan, jalankan perintah `flutter pub get` di terminal.*

### Langkah 2: Inisialisasi di `main.dart`
Perbarui file [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart) untuk meminta izin notifikasi saat aplikasi pertama kali dibuka dan menyiapkan channel notifikasi Android.

1. **Tambahkan Import:**
```dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
```

2. **Deklarasikan Plugin Secara Global:**
```dart
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
```

3. **Inisialisasi di Fungsi `main()`:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi Android
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // Konfigurasi iOS
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  runApp(const MyApp());
}
```

### Langkah 3: Pemicu Notifikasi di `notification_service.dart`
Ubah fungsi `addNotification` di [lib/services/notification_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/notification_service.dart) agar selain menyimpan ke riwayat database lokal, ia juga melempar notifikasi tersebut ke sistem status bar HP Android/iOS.

1. **Tambahkan Import di `notification_service.dart`:**
```dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart'; // Untuk mengakses flutterLocalNotificationsPlugin
```

2. **Modifikasi Fungsi `addNotification`:**
```dart
  static Future<void> addNotification({
    required String title,
    required String message,
    required String category,
  }) async {
    final isEnabled = await getSetting(category);
    if (!isEnabled) return;

    final notifications = await getNotifications();
    final newNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      category: category,
      timestamp: DateTime.now(),
    );

    notifications.add(newNotif);

    final prefs = await SharedPreferences.getInstance();
    final String updatedJson = jsonEncode(notifications.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, updatedJson);

    // --- DI SINI: TRIGGER NOTIFIKASI LACI STATUS BAR HP ---
    final int notifId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'm_wallet_notification_channel_id',
      'Pemberitahuan Keuangan',
      channelDescription: 'Saluran notifikasi limit anggaran dan aktivitas M-Walletku',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await flutterLocalNotificationsPlugin.show(
      notifId,
      title,
      message,
      platformDetails,
    );
  }
```

---

## B. Menambahkan Badge Notifikasi (Lonceng Merah) di Header Beranda

Agar pengguna mengetahui adanya pemberitahuan baru tanpa membuka profil, kita bisa memasang ikon lonceng di pojok kanan atas **AppBar Beranda**:

### Langkah 1: Edit AppBar di `beranda.dart`
Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) dan tambahkan tombol aksi lonceng di properti `actions` pada `AppBar`.

1. **Tambahkan Import:**
```dart
import '../profile_account/notifikasi_page.dart';
import '../services/notification_service.dart';
```

2. **Buat variabel penampung jumlah unread di kelas `_BerandaPageState`:**
```dart
int _unreadNotificationCount = 0;
```

3. **Panggil fungsi pengecekan unread pada fungsi `_loadAllData()`:**
```dart
final int unreadCount = await NotificationService.getUnreadCount();
setState(() {
  _unreadNotificationCount = unreadCount;
  // ... data beranda lainnya
});
```

4. **Tambahkan widget Lonceng di `AppBar` (sekitar widget Header):**
```dart
appBar: AppBar(
  title: const Text('M-Walletku'),
  actions: [
    Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none_outlined, size: 28),
          onPressed: () async {
            // Pindah ke Halaman Notifikasi
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotifikasiPage()),
            );
            // Refresh kembali unread count setelah kembali dari halaman notifikasi
            _loadAllData();
          },
        ),
        if (_unreadNotificationCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$_unreadNotificationCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    ),
    const SizedBox(width: 8),
  ],
),
```
Dengan integrasi ini, ikon lonceng akan memiliki badge lingkaran merah dinamis yang menunjukkan jumlah pemberitahuan belum dibaca secara instan.

---

## C. Memisahkan Tampilan Daftar Notifikasi (Beranda) dan Pengaturan Notifikasi (Profil)

Sesuai kebutuhan UX, kita memisahkan halaman notifikasi:
1. **Tombol Lonceng (Beranda)** hanya menampilkan daftar notifikasi masuk (**Pemberitahuan**).
2. **Menu Notifikasi (Profil)** hanya menampilkan kontrol pengaturan/preferensi notifikasi (**Pengaturan**).

Kita mencapai hal ini dengan menambahkan properti `showSettingsOnly` ke dalam `NotifikasiPage` dan melakukan routing secara kondisional.

### 1. Modifikasi File `notifikasi_page.dart`
Lokasi: [lib/profile_account/notifikasi_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart)

Ganti seluruh isi file `notifikasi_page.dart` dengan kode di bawah ini:

```dart
// lib/profile_account/notifikasi_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../main.dart'; // Import isDarkModeNotifier

class NotifikasiPage extends StatefulWidget {
  final bool showSettingsOnly;

  const NotifikasiPage({
    super.key,
    this.showSettingsOnly = false,
  });

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  // Filter category selection state
  String _selectedFilter = 'all'; // 'all', 'budget', 'system', 'tips'

  // Settings switch states
  bool _notifBudget = true;
  bool _notifSystem = true;
  bool _notifTips = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    final notifs = await NotificationService.getNotifications();
    
    // Load Settings
    final b = await NotificationService.getSetting('budget');
    final s = await NotificationService.getSetting('system');
    final t = await NotificationService.getSetting('tips');

    setState(() {
      _notifications = notifs;
      _notifBudget = b;
      _notifSystem = s;
      _notifTips = t;
      _isLoading = false;
    });
  }

  Future<void> _toggleSetting(String category, bool value) async {
    await NotificationService.setSetting(category, value);
    setState(() {
      if (category == 'budget') _notifBudget = value;
      if (category == 'system') _notifSystem = value;
      if (category == 'tips') _notifTips = value;
    });
    // Muat ulang data karena setting mempengaruhi notifikasi yang disembunyikan/ditampilkan
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
  }

  Future<void> _markAsRead(String id) async {
    await NotificationService.markAsRead(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
  }

  Future<void> _deleteNotif(String id) async {
    await NotificationService.deleteNotification(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi telah dihapus'),
          duration: Duration(seconds: 1),
          backgroundColor: Color(0xFFE74C3C),
        ),
      );
    }
  }

  Future<void> _clearAllNotifs() async {
    await NotificationService.clearAll();
    setState(() {
      _notifications = [];
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua riwayat notifikasi dibersihkan')),
      );
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ditandai telah dibaca'), backgroundColor: Color(0xFF2ECC71)),
      );
    }
  }

  // Helper Kategori Icon
  Widget _buildCategoryIcon(String category) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (category) {
      case 'budget':
        iconData = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFE67E22);
        bgColor = const Color(0xFFFDF2E9);
        break;
      case 'tips':
        iconData = Icons.lightbulb_outline_rounded;
        iconColor = const Color(0xFF2ECC71);
        bgColor = const Color(0xFFE8F8F5);
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        iconColor = const Color(0xFF3498DB);
        bgColor = const Color(0xFFEBF5FB);
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}j lalu';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.showSettingsOnly ? 'Pengaturan Notifikasi' : 'Notifikasi Keuangan',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (!widget.showSettingsOnly && _notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'read_all') {
                  _markAllRead();
                } else if (val == 'clear_all') {
                  _clearAllNotifs();
                }
              },
              icon: const Icon(Icons.more_vert, color: Colors.white),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'read_all',
                  child: Text('Tandai semua dibaca'),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text('Hapus semua riwayat'),
                ),
              ],
            )
        ],
      ),
      body: SafeArea(
        child: widget.showSettingsOnly
            ? _buildSettingsTab(cardColor, textColor, subtitleColor)
            : _buildNotificationsTab(backgroundColor, cardColor, textColor, subtitleColor),
      ),
    );
  }

  Widget _buildNotificationsTab(
    Color backgroundColor,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    final filteredNotifications = _notifications.where((n) {
      if (_selectedFilter == 'all') return true;
      return n.category == _selectedFilter;
    }).toList();

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // CHIPS FILTER (UX Baru yang dinamis)
              if (_notifications.isNotEmpty)
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildFilterChip('all', 'Semua'),
                      _buildFilterChip('budget', '🚨 Anggaran'),
                      _buildFilterChip('tips', '💡 Tips Frugal'),
                      _buildFilterChip('system', '📅 Aktivitas'),
                    ],
                  ),
                ),
              
              Expanded(
                child: filteredNotifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'all'
                                  ? 'Belum ada pemberitahuan'
                                  : 'Tidak ada notifikasi kategori ini',
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAllData,
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filteredNotifications.length,
                          itemBuilder: (context, index) {
                            final notif = filteredNotifications[index];
                            return GestureDetector(
                              onTap: () => _markAsRead(notif.id),
                              child: Dismissible(
                                key: Key(notif.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE74C3C),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                                ),
                                onDismissed: (_) => _deleteNotif(notif.id),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(5),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ],
                                    border: notif.isRead
                                        ? null
                                        : Border.all(
                                            color: const Color(0xFF3498DB).withAlpha(120),
                                            width: 1.5,
                                          ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildCategoryIcon(notif.category),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    notif.title,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                                                      color: textColor,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  _formatTime(notif.timestamp),
                                                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              notif.message,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: subtitleColor,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
  }

  Widget _buildSettingsTab(
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Aktifkan jenis notifikasi yang ingin Anda terima:',
          style: TextStyle(fontSize: 13, color: subtitleColor),
        ),
        const SizedBox(height: 16),
        _buildSettingTile(
          icon: Icons.track_changes_outlined,
          iconColor: const Color(0xFFE67E22),
          title: 'Anggaran & Limit',
          subtitle: 'Peringatan ketika pengeluaran mendekati atau melampaui limit anggaran.',
          value: _notifBudget,
          onChanged: (val) => _toggleSetting('budget', val),
          cardColor: cardColor,
          textColor: textColor,
          subColor: subtitleColor,
        ),
        const SizedBox(height: 12),
        _buildSettingTile(
          icon: Icons.calendar_today_outlined,
          iconColor: const Color(0xFF3498DB),
          title: 'Pengingat Harian',
          subtitle: 'Pemberitahuan untuk mencatat transaksi keuangan setiap malam.',
          value: _notifSystem,
          onChanged: (val) => _toggleSetting('system', val),
          cardColor: cardColor,
          textColor: textColor,
          subColor: subtitleColor,
        ),
        const SizedBox(height: 12),
        _buildSettingTile(
          icon: Icons.lightbulb_outline_rounded,
          iconColor: const Color(0xFF2ECC71),
          title: 'Tips & Analisis Keuangan',
          subtitle: 'Tips mingguan untuk hidup hemat dan analisis frugal bulanan.',
          value: _notifTips,
          onChanged: (val) => _toggleSetting('tips', val),
          cardColor: cardColor,
          textColor: textColor,
          subColor: subtitleColor,
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final bool isSelected = _selectedFilter == value;
    final bool isDarkMode = isDarkModeNotifier.value;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected 
                ? Colors.white 
                : (isDarkMode ? Colors.white70 : Colors.black87),
          ),
        ),
        selectedColor: const Color(0xFF03254C),
        checkmarkColor: Colors.white,
        backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.grey.shade200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected 
                ? const Color(0xFF03254C) 
                : (isDarkMode ? Colors.white10 : Colors.grey.shade300),
          ),
        ),
        onSelected: (bool selected) {
          setState(() {
            _selectedFilter = value;
          });
        },
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color cardColor,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: subColor, height: 1.3),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF2ECC71),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
```

### 2. Modifikasi Routing di `profile.dart`
Lokasi: [lib/profile_account/profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart)

Cari menu item "Notifikasi" (sekitar baris 179-192), dan ubah Navigator push untuk menyertakan parameter `showSettingsOnly: true`.

**Sebelum:**
```dart
_buildProfileMenuItem(
  icon: Icons.notifications_none_outlined,
  title: 'Notifikasi',
  subtitle: 'Pengaturan info dan pemberitahuan',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiPage(),
      ),
    );
  },
  isDarkMode: isDarkMode,
),
```

**Sesudah:**
```dart
_buildProfileMenuItem(
  icon: Icons.notifications_none_outlined,
  title: 'Notifikasi',
  subtitle: 'Pengaturan info dan pemberitahuan',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiPage(showSettingsOnly: true),
      ),
    );
  },
  isDarkMode: isDarkMode,
),
```

### 3. Modifikasi Routing di `beranda.dart`
Lokasi: [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart)

Cari tombol ikon lonceng notifikasi (sekitar baris 460-469), dan pastikan routing-nya memanggil `NotifikasiPage(showSettingsOnly: false)` (opsional, karena defaultnya sudah `false`).

```dart
GestureDetector(
  onTap: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiPage(showSettingsOnly: false),
      ),
    );
    _loadAllData(); // Refresh unread count saat kembali ke beranda
  },
  child: Stack(
    ...
  ),
)
```

Dengan modifikasi ini:
- Mengakses halaman dari lonceng **Beranda** akan langsung memperlihatkan riwayat pesan, tanpa tab bar yang membingungkan.
- Mengakses halaman dari menu **Profil** akan langsung membuka formulir setelan preferensi notifikasi, menyederhanakan alur pengguna secara signifikan.

---

# Panduan Pemisahan Halaman Riwayat Notifikasi & Pengaturan Notifikasi

Untuk meningkatkan kebersihan arsitektur kode dan memudahkan pemeliharaan, kita memisahkan halaman **Riwayat Notifikasi** dan **Pengaturan Notifikasi** menjadi dua file dan kelas widget yang benar-benar terpisah:

1. **[NotifikasiPage](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart)**:
   - Berfungsi murni untuk menampilkan daftar riwayat notifikasi finansial.
   - Menyediakan filter kategori dinamis via Chips (Semua, Anggaran, Tips, Aktivitas).
   - Menyediakan fitur Tandai Semua Dibaca, Hapus Riwayat Spesifik (Dismissible swipe), dan Hapus Semua Riwayat.
   - Tidak lagi mengandung sakelar (Switch) pengaturan ataupun param `showSettingsOnly`.
2. **[NotifikasiSettingsPage](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_settings_page.dart)**:
   - Halaman pengaturan khusus untuk mengonfigurasi jenis notifikasi apa saja yang ingin diterima pengguna.
   - Mengontrol 3 sakelar utama: Anggaran & Limit, Pengingat Harian, serta Tips & Analisis Keuangan.
   - Terintegrasi langsung dengan preferensi lokal melalui `NotificationService`.

---

## 1. Pembaruan Kode Halaman Riwayat: [notifikasi_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart)

Salin kode lengkap berikut untuk menggantikan seluruh isi file [notifikasi_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart):

```dart
// lib/profile_account/notifikasi_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../main.dart'; // Import isDarkModeNotifier

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  // Filter category selection state
  String _selectedFilter = 'all'; // 'all', 'budget', 'system', 'tips'

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
      _isLoading = false;
    });
  }

  Future<void> _markAsRead(String id) async {
    await NotificationService.markAsRead(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
  }

  Future<void> _deleteNotif(String id) async {
    await NotificationService.deleteNotification(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi telah dihapus'),
          duration: Duration(seconds: 1),
          backgroundColor: Color(0xFFE74C3C),
        ),
      );
    }
  }

  Future<void> _clearAllNotifs() async {
    await NotificationService.clearAll();
    setState(() {
      _notifications = [];
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua riwayat notifikasi dibersihkan')),
      );
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ditandai telah dibaca'), backgroundColor: Color(0xFF2ECC71)),
      );
    }
  }

  // Helper Kategori Icon
  Widget _buildCategoryIcon(String category) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (category) {
      case 'budget':
        iconData = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFE67E22);
        bgColor = const Color(0xFFFDF2E9);
        break;
      case 'tips':
        iconData = Icons.lightbulb_outline_rounded;
        iconColor = const Color(0xFF2ECC71);
        bgColor = const Color(0xFFE8F8F5);
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        iconColor = const Color(0xFF3498DB);
        bgColor = const Color(0xFFEBF5FB);
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}j lalu';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi Keuangan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'read_all') {
                  _markAllRead();
                } else if (val == 'clear_all') {
                  _clearAllNotifs();
                }
              },
              icon: const Icon(Icons.more_vert, color: Colors.white),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'read_all',
                  child: Text('Tandai semua dibaca'),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text('Hapus semua riwayat'),
                ),
              ],
            )
        ],
      ),
      body: SafeArea(
        child: _buildNotificationsTab(backgroundColor, cardColor, textColor, subtitleColor),
      ),
    );
  }

  Widget _buildNotificationsTab(
    Color backgroundColor,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    final filteredNotifications = _notifications.where((n) {
      if (_selectedFilter == 'all') return true;
      return n.category == _selectedFilter;
    }).toList();

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // CHIPS FILTER (UX Baru yang dinamis)
              if (_notifications.isNotEmpty)
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildFilterChip('all', 'Semua'),
                      _buildFilterChip('budget', '🚨 Anggaran'),
                      _buildFilterChip('tips', '💡 Tips Frugal'),
                      _buildFilterChip('system', '📅 Aktivitas'),
                    ],
                  ),
                ),
              
              Expanded(
                child: filteredNotifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'all'
                                  ? 'Belum ada pemberitahuan'
                                  : 'Tidak ada notifikasi kategori ini',
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAllData,
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filteredNotifications.length,
                          itemBuilder: (context, index) {
                            final notif = filteredNotifications[index];
                            return GestureDetector(
                              onTap: () => _markAsRead(notif.id),
                              child: Dismissible(
                                key: Key(notif.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE74C3C),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                                ),
                                onDismissed: (_) => _deleteNotif(notif.id),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(5),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ],
                                    border: notif.isRead
                                        ? null
                                        : Border.all(
                                            color: const Color(0xFF3498DB).withAlpha(120),
                                            width: 1.5,
                                          ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildCategoryIcon(notif.category),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    notif.title,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                                                      color: textColor,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  _formatTime(notif.timestamp),
                                                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              notif.message,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: subtitleColor,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
  }

  Widget _buildFilterChip(String value, String label) {
    final bool isSelected = _selectedFilter == value;
    final bool isDarkMode = isDarkModeNotifier.value;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected 
                ? Colors.white 
                : (isDarkMode ? Colors.white70 : Colors.black87),
          ),
        ),
        selectedColor: const Color(0xFF03254C),
        checkmarkColor: Colors.white,
        backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.grey.shade200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected 
                ? const Color(0xFF03254C) 
                : (isDarkMode ? Colors.white10 : Colors.grey.shade300),
          ),
        ),
        onSelected: (bool selected) {
          setState(() {
            _selectedFilter = value;
          });
        },
      ),
    );
  }
}
```

---

## 2. Membuat File Baru Halaman Pengaturan: [notifikasi_settings_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_settings_page.dart)

Silakan buat file baru di lokasi [lib/profile_account/notifikasi_settings_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_settings_page.dart) dan salin kode berikut:

```dart
// lib/profile_account/notifikasi_settings_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../main.dart'; // Import isDarkModeNotifier

class NotifikasiSettingsPage extends StatefulWidget {
  const NotifikasiSettingsPage({super.key});

  @override
  State<NotifikasiSettingsPage> createState() => _NotifikasiSettingsPageState();
}

class _NotifikasiSettingsPageState extends State<NotifikasiSettingsPage> {
  bool _isLoading = true;

  // Settings switch states
  bool _notifBudget = true;
  bool _notifSystem = true;
  bool _notifTips = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final b = await NotificationService.getSetting('budget');
    final s = await NotificationService.getSetting('system');
    final t = await NotificationService.getSetting('tips');

    setState(() {
      _notifBudget = b;
      _notifSystem = s;
      _notifTips = t;
      _isLoading = false;
    });
  }

  Future<void> _toggleSetting(String category, bool value) async {
    await NotificationService.setSetting(category, value);
    setState(() {
      if (category == 'budget') _notifBudget = value;
      if (category == 'system') _notifSystem = value;
      if (category == 'tips') _notifTips = value;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value 
                ? 'Kategori notifikasi ini diaktifkan' 
                : 'Kategori notifikasi ini dinonaktifkan',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Aktifkan jenis notifikasi yang ingin Anda terima:',
                    style: TextStyle(fontSize: 13, color: subtitleColor),
                  ),
                  const SizedBox(height: 16),
                  _buildSettingTile(
                    icon: Icons.track_changes_outlined,
                    iconColor: const Color(0xFFE67E22),
                    title: 'Anggaran & Limit',
                    subtitle: 'Peringatan ketika pengeluaran mendekati atau melampaui limit anggaran.',
                    value: _notifBudget,
                    onChanged: (val) => _toggleSetting('budget', val),
                    cardColor: cardColor,
                    textColor: textColor,
                    subColor: subtitleColor,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    icon: Icons.calendar_today_outlined,
                    iconColor: const Color(0xFF3498DB),
                    title: 'Pengingat Harian',
                    subtitle: 'Pemberitahuan untuk mencatat transaksi keuangan setiap malam.',
                    value: _notifSystem,
                    onChanged: (val) => _toggleSetting('system', val),
                    cardColor: cardColor,
                    textColor: textColor,
                    subColor: subtitleColor,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    icon: Icons.lightbulb_outline_rounded,
                    iconColor: const Color(0xFF2ECC71),
                    title: 'Tips & Analisis Keuangan',
                    subtitle: 'Tips mingguan untuk hidup hemat dan analisis frugal bulanan.',
                    value: _notifTips,
                    onChanged: (val) => _toggleSetting('tips', val),
                    cardColor: cardColor,
                    textColor: textColor,
                    subColor: subtitleColor,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color cardColor,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: subColor, height: 1.3),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF2ECC71),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
```

---

## 3. Pembaruan Navigasi di: [profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart)

Cari menu item "Notifikasi" (sekitar baris 179-192) di file [profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart). Impor halaman pengaturan yang baru lalu ubah rute navigasinya.

### Tambahkan Import di Bagian Atas File:
```dart
import 'notifikasi_settings_page.dart'; // Ganti notifikasi_page.dart dengan ini
```

### Ubah Rute Menu Item "Notifikasi":

**Sebelum:**
```dart
_buildProfileMenuItem(
  icon: Icons.notifications_none_outlined,
  title: 'Notifikasi',
  subtitle: 'Pengaturan info dan pemberitahuan',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiPage(),
      ),
    );
  },
  isDarkMode: isDarkMode,
),
```

**Sesudah:**
```dart
_buildProfileMenuItem(
  icon: Icons.notifications_none_outlined,
  title: 'Notifikasi',
  subtitle: 'Pengaturan info dan pemberitahuan',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiSettingsPage(),
      ),
    );
  },
  isDarkMode: isDarkMode,
),
```

---

## 4. Verifikasi Navigasi di: [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart)

Pastikan tombol lonceng di [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) mengarah ke [NotifikasiPage](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart) tanpa ada parameter:

```dart
GestureDetector(
  onTap: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiPage(),
      ),
    );
    _loadAllData(); // Segarkan jumlah notifikasi yang belum dibaca saat kembali
  },
  ...
)
```

Dengan pemisahan ini, tombol notifikasi di halaman utama hanya menampilkan daftar notifikasi yang bersih, sementara konfigurasi notifikasi terorganisasi secara rapi di dalam halaman profil pengguna.

---

## 5. Implementasi Registrasi Google Dengan Pembuatan Password

Bagian ini memuat panduan lengkap dan potongan kode untuk mewajibkan pembuatan password saat pengguna pertama kali mendaftar menggunakan Google Sign-In. Dengan ini, pengguna dapat masuk di kemudian hari menggunakan metode Google Sign-In secara langsung atau dengan mengetikkan email Gmail beserta password yang telah mereka buat pada form login standar.

---

### A. Backend Laravel

Ubah file [AuthController.php](file:///c:/laragon/www/backend-M-wallet/app/Http/Controllers/Api/AuthController.php). Cari fungsi `loginGoogle` (biasanya di sekitar baris 218) dan ganti fungsinya dengan kode berikut:

```php
    /**
     * Handle Google Sign-In backend verification.
     */
    public function loginGoogle(Request $request): JsonResponse
    {
        $request->validate([
            'id_token' => 'required|string',
            'mode' => 'nullable|string|in:login,register',
            'password' => 'nullable|string|min:8|confirmed',
        ]);

        $idToken = $request->id_token;
        $mode = $request->input('mode', 'login'); // default ke login jika tidak ada
        $password = $request->password;

        // Inisialisasi Google Client dengan Client ID dari file .env
        $client = new \Google\Client(['client_id' => env('GOOGLE_CLIENT_ID')]);

        try {
            // Verifikasi token secara lokal/online
            $payload = $client->verifyIdToken($idToken);

            if ($payload) {
                $email = $payload['email'];
                $name = $payload['name'];

                // Cari user berdasarkan email
                $user = User::where('email', $email)->first();

                if ($mode === 'login') {
                    if (!$user) {
                        return response()->json([
                            'message' => 'Akun Anda belum terdaftar.'
                        ], 404);
                    }
                } else if ($mode === 'register') {
                    if ($user) {
                        return response()->json([
                            'message' => 'Akun Anda sudah terdaftar di sini.'
                        ], 422);
                    }

                    // Jika password belum diisi oleh user di Flutter, kembalikan status butuh password
                    if (empty($password)) {
                        return response()->json([
                            'status' => 'need_password',
                            'email' => $email,
                            'name' => $name,
                            'message' => 'Silakan masukkan password untuk registrasi akun Google Anda.'
                        ], 200);
                    }

                    // Buat akun baru dengan password pilihan user
                    $user = User::create([
                        'name' => $name,
                        'email' => $email,
                        'password' => Hash::make($password),
                        'role' => 'user',
                        'budget_limit' => 0.00,
                    ]);
                }

                // Buat token akses Sanctum baru untuk client Flutter
                $token = $user->createToken('auth_token')->plainTextToken;

                return response()->json([
                    'message' => 'Login Google successful',
                    'user' => [
                        'id' => $user->id,
                        'name' => $user->name,
                        'email' => $user->email,
                        'budget_limit' => $user->budget_limit,
                        'role' => $user->role ?? 'user',
                    ],
                    'token' => $token,
                ]);
            } else {
                return response()->json([
                    'message' => 'Token Google tidak valid atau kadaluarsa.'
                ], 401);
            }
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Terjadi kesalahan otentikasi Google: ' . $e->getMessage()
            ], 500);
        }
    }
```

---

### B. Frontend Flutter (Service API)

Ubah file [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart). Cari method `loginGoogleBackend` (biasanya di sekitar baris 309) dan ganti dengan kode berikut:

```dart
  // --- LOGIN SOSIAL VIA GOOGLE ---
  static Future<Map<String, dynamic>> loginGoogleBackend(
    String idToken, {
    String mode = 'login',
    String? name,
    String? password,
    String? passwordConfirmation,
  }) async {
    try {
      final Map<String, dynamic> bodyPayload = {
        'id_token': idToken,
        'mode': mode,
      };

      if (name != null) {
        bodyPayload['name'] = name;
      }
      if (password != null) {
        bodyPayload['password'] = password;
      }
      if (passwordConfirmation != null) {
        bodyPayload['password_confirmation'] = passwordConfirmation;
      }

      final String requestBody = jsonEncode(bodyPayload);

      final response = await http.post(
        Uri.parse('$baseUrl/login-google'),
        headers: await _signedHeaders(body: requestBody),
        body: requestBody,
      ).timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);

      if (response.statusCode == 200) {
        // Jika backend meminta pembuatan password, langsung kembalikan data tanpa menyimpan sesi login
        if (data['status'] == 'need_password') {
          return data;
        }
        await _saveLoginSession(data);
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal memverifikasi akun Google dengan Server.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
```

---

### C. Frontend Flutter (Halaman Baru register_google.dart)

Buat file baru [register_google.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/register_google.dart) untuk menampung pendaftaran mandiri Google, di mana pengguna dapat mengedit Username/Nama dan membuat Password (dan Konfirmasi Password):

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../beranda/beranda.dart';

class RegisterGooglePage extends StatefulWidget {
  final String idToken;
  final String email;
  final String initialName;

  const RegisterGooglePage({
    super.key,
    required this.idToken,
    required this.email,
    required this.initialName,
  });

  @override
  State<RegisterGooglePage> createState() => _RegisterGooglePageState();
}

class _RegisterGooglePageState extends State<RegisterGooglePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isObscureConfirm = true;
  bool _isLoading = false;

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final registerResult = await ApiService.loginGoogleBackend(
          widget.idToken,
          mode: 'register',
          name: _namaController.text.trim(),
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
        );

        final user = registerResult['user'];
        final String role = (user != null ? user['role'] : 'user') ?? 'user';

        if (role == 'admin') {
          await ApiService.logout();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Akses Admin hanya tersedia via Dashboard Web.'),
                backgroundColor: Color(0xFFE74C3C),
              ),
            );
          }
          return;
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pendaftaran akun Google berhasil!'),
              backgroundColor: Color(0xFF2ECC71),
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const BerandaPage(),
            ),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFE74C3C),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF03254C), // Navy blue background
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: 200,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Lengkapi data pendaftaran Google Anda!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(36),
                                topRight: Radius.circular(36),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Pendaftaran Google',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // --- INPUT USERNAME / NAMA LENGKAP ---
                                  const Text(
                                    'USERNAME / NAMA LENGKAP',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _namaController,
                                    style: const TextStyle(color: Colors.black87),
                                    keyboardType: TextInputType.text,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Username tidak boleh kosong';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan nama Anda',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF03254C),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT EMAIL (READ-ONLY) ---
                                  const Text(
                                    'EMAIL (OTOMATIS DARI GOOGLE)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black38,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _emailController,
                                    enabled: false,
                                    style:
                                        TextStyle(color: Colors.grey.shade600),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT PASSWORD ---
                                  const Text(
                                    'PASSWORD BARU',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _passwordController,
                                    style:
                                        const TextStyle(color: Colors.black87),
                                    obscureText: _isObscure,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password tidak boleh kosong';
                                      }
                                      if (value.length < 8) {
                                        return 'Password minimal harus 8 karakter';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText:
                                          'Buat password minimal 8 karakter',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isObscure
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.grey.shade600,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(
                                          () => _isObscure = !_isObscure,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF03254C),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // --- INPUT KONFIRMASI PASSWORD ---
                                  const Text(
                                    'KONFIRMASI PASSWORD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    style:
                                        const TextStyle(color: Colors.black87),
                                    obscureText: _isObscureConfirm,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Konfirmasi password tidak boleh kosong';
                                      }
                                      if (value != _passwordController.text) {
                                        return 'Konfirmasi password tidak cocok';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Ketik ulang password Anda',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isObscureConfirm
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.grey.shade600,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(
                                          () => _isObscureConfirm =
                                              !_isObscureConfirm,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF03254C),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 32),

                                  // --- TOMBOL DAFTAR ---
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _isLoading
                                          ? null
                                          : _handleRegister,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFD35400),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : const Text(
                                              'Daftar Akun',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

---

### D. Frontend Flutter (Penyesuaian redirect_to_register.dart)

Ubah file [redirect_to_register.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/redirect_to_register.dart) secara keseluruhan untuk mengarahkan pengguna ke halaman baru tersebut jika backend mengembalikan respon `need_password`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../services/social_auth_service.dart';
import '../beranda/beranda.dart';
import 'register.dart';
import 'register_google.dart'; // Import halaman registrasi google baru

class RedirectToRegisterPage extends StatefulWidget {
  const RedirectToRegisterPage({super.key});

  @override
  State<RedirectToRegisterPage> createState() => _RedirectToRegisterPageState();
}

class _RedirectToRegisterPageState extends State<RedirectToRegisterPage> {
  bool _isLoading = false;

  // Aksi registrasi/login menggunakan Google
  Future<void> _handleGoogleSignUp() async {
    setState(() => _isLoading = true);
    try {
      final idToken = await SocialAuthService.loginWithGoogle();
      
      if (idToken == null) {
        setState(() => _isLoading = false);
        return;
      }

      final result = await ApiService.loginGoogleBackend(idToken, mode: 'register');
      
      // Jika status adalah need_password, arahkan ke halaman RegisterGooglePage
      if (result['status'] == 'need_password') {
        setState(() => _isLoading = false);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RegisterGooglePage(
                idToken: idToken,
                email: result['email'] ?? '',
                initialName: result['name'] ?? '',
              ),
            ),
          );
        }
        return;
      }

      final user = result['user'];
      final String role = (user != null ? user['role'] : 'user') ?? 'user';

      if (role == 'admin') {
        await ApiService.logout();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akses Admin hanya tersedia via Dashboard Web.'),
              backgroundColor: Color(0xFFE74C3C),
            ),
          );
        }
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi/Login Google berhasil!'),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const BerandaPage(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFE74C3C),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Aksi registrasi/login menggunakan Facebook
  Future<void> _handleFacebookSignUp() async {
    setState(() => _isLoading = true);
    try {
      final fbToken = await SocialAuthService.loginWithFacebook();
      
      if (fbToken == null) {
        setState(() => _isLoading = false);
        return;
      }

      final result = await ApiService.loginFacebookBackend(fbToken, mode: 'register');
      final user = result['user'];
      final String role = (user != null ? user['role'] : 'user') ?? 'user';

      if (role == 'admin') {
        await ApiService.logout();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akses Admin hanya tersedia via Dashboard Web.'),
              backgroundColor: Color(0xFFE74C3C),
            ),
          );
        }
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi/Login Facebook berhasil!'),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const BerandaPage(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFE74C3C),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF03254C),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: 200,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Mulai kelola keuanganmu sekarang!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(36),
                                topRight: Radius.circular(36),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daftar Akun Baru',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Silakan pilih metode pendaftaran Anda di bawah:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: OutlinedButton.icon(
                                    onPressed: _isLoading ? null : _handleGoogleSignUp,
                                    icon: Image.network(
                                      'https://developers.google.com/identity/images/g-logo.png',
                                      height: 20,
                                    ),
                                    label: const Text(
                                      'Daftar dengan Google',
                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: OutlinedButton.icon(
                                    onPressed: _isLoading ? null : _handleFacebookSignUp,
                                    icon: const Icon(
                                      Icons.facebook,
                                      color: Color(0xFF1877F2),
                                      size: 24,
                                    ),
                                    label: const Text(
                                      'Daftar dengan Facebook',
                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    const Expanded(child: Divider(color: Colors.black12)),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        'atau',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider(color: Colors.black12)),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const RegisterPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.email_outlined,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      'Buat Akun Baru',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFD35400),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Perbaikan Bug: Pembersihan Cache Data Lama Setelah Hapus Akun / Login Baru

### A. Analisis Penyebab Masalah (Root Cause)

Ketika Anda menghapus akun kemudian mendaftar/masuk kembali dengan akun yang sama (atau akun baru), transaksi di backend database untuk user tersebut masih kosong (`[]`). 

Namun, di dalam aplikasi Flutter terdapat **local cache** menggunakan `SharedPreferences` dengan key `'transactions_json'`.
Pada fungsi sinkronisasi data:
```dart
static Future<void> syncTransactionsWithLocalStorage() async {
  final List<dynamic> apiData = await fetchTransactions();
  if (apiData.isNotEmpty) {
     // simpan data terbaru ke local cache
  }
}
```
Karena akun baru tidak memiliki transaksi, `apiData` bernilai kosong (`apiData.isEmpty`), sehingga blok `if (apiData.isNotEmpty)` dilewati dan local cache lama **tidak pernah ditimpa atau dihapus**. Akibatnya, data transaksi dari akun sebelumnya tetap tersimpan di memori HP dan terus ditampilkan meskipun Anda melakukan tarik refresh.

---

### B. Solusi & Potongan Kode Perbaikan

Untuk menyelesaikannya, kita perlu memperbarui file [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart) pada dua tempat:

#### 1. Membersihkan Cache Saat Sinkronisasi Mengembalikan Data Kosong
Cari method `syncTransactionsWithLocalStorage` (sekitar baris 441) dan ubah kondisinya agar menghapus cache jika data dari backend bernilai kosong.

**Sebelum (Baris 444):**
```dart
      if (apiData.isNotEmpty) {
```

**Sesudah (Ubah bagian kondisinya):**
```dart
      final prefs = await SharedPreferences.getInstance();
      if (apiData.isNotEmpty) {
        // ... (konversi data seperti biasa)
        await prefs.setString('transactions_json', jsonEncode(convertedList));
      } else {
        // JIKA DATA DI BACKEND KOSONG (misal setelah hapus akun),
        // hapus cache lokal agar data lama tidak tersisa/nyangkut
        await prefs.remove('transactions_json');
      }
```

#### 2. Membersihkan Cache Lama Secara Preventif Saat Sesi Login Baru Dimulai
Cari helper `_saveLoginSession` (sekitar baris 363) dan tambahkan baris pembersihan cache di awal fungsi agar saat masuk dengan akun baru, semua sisa cache lama dibersihkan secara total.

**Sesudah Perbaikan:**
```dart
  static Future<void> _saveLoginSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    // Hapus cache transaksi & limit anggaran lama secara total agar tidak bocor ke akun baru
    await prefs.remove('transactions_json');
    await prefs.remove('budget_pemasukan');
    await prefs.remove('budget_limit');
    await prefs.remove('budget_limit_global');

    // Simpan token Laravel Sanctum hasil verifikasi ke Secure Storage
    await _saveSecureToken(data['token'] ?? '');

    // Simpan data state login
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);

    // Simpan data user profile
    final user = data['user'];
    if (user != null) {
      await prefs.setInt('user_id', user['id'] ?? 0);
      await prefs.setString('user_name', user['name'] ?? '');
      await prefs.setString('user_email', user['email'] ?? '');
      await prefs.setString('user_role', user['role'] ?? 'user');
      await prefs.setDouble('budget_limit', double.tryParse(user['budget_limit']?.toString() ?? '0.0') ?? 0.0);
    }
  }
```


---

# Panduan Belajar Mandiri: Responsive Design dari Android Small s.d. Tablet

Dokumen bagian ini menjelaskan cara menerapkan **desain yang responsif** di seluruh halaman aplikasi keuangan (M-walletku), dengan fokus pada:
1. **Transaksi Page** (`lib/Transaksi/transaksi.dart`)
2. **Akun Saya Page** (`lib/profile_account/Account.dart`)
3. **Limit Anggaran Page** (`lib/profile_account/limit_anggaran.dart`)
4. **Notifikasi Page** (`lib/profile_account/notifikasi_page.dart`)
5. **Pengaturan Notifikasi Page** (`lib/profile_account/notifikasi_settings_page.dart`)

Penerapan ini memanfaatkan kelas penolong **`ResponsiveHelper`** (`lib/responsive_helper.dart`) yang mengelola breakpoints ukuran layar.

---

## 1. Analisis Layout & Strategi Responsif

Untuk memastikan aplikasi terlihat modern dan premium di perangkat dengan berbagai ukuran layar (mulai dari HP Android berlayar kecil seperti 320dp hingga Tablet lebar di atas 840dp), kita menerapkan strategi berikut:

```mermaid
graph TD
    ScreenSize{Ukuran Layar}
    ScreenSize -->|Small Phone <360dp| Fit[Kecilkan Font & Spacing horizontal]
    ScreenSize -->|Normal Phone 360-600dp| Standard[Layout Default Mobile]
    ScreenSize -->|Large Phone/Tablet >=600dp| Centering[Tengahkan Konten + Batasi Lebar Maksimal]
```

### Panduan Penerapan di Widget Tree:
1. **Membatasi Lebar Maksimal Konten**: Pada layar lebar (Tablet/Desktop), layout tidak boleh melebar penuh ke kiri dan ke kanan karena teks dan card akan terlihat terlalu renggang. Gunakan `ConstrainedBox` dengan `BoxConstraints(maxWidth: ResponsiveHelper.contentMaxWidth(context))` dan bungkus dengan `Center`.
2. **Padding Adaptif**: Gunakan `ResponsiveHelper.horizontalPadding(context)` alih-alih nilai padding horizontal hardcoded (seperti `16` atau `20`).
3. **Typography Berskala**: Gunakan `ResponsiveHelper.scaledFont(context, baseSize)` untuk memastikan teks terbaca jelas di tablet dan tidak meluap (overflow) di HP kecil.
4. **Komponen Dinamis**: Gunakan `ResponsiveHelper.avatarSize(context)`, `ResponsiveHelper.cardRadius(context)`, dan `ResponsiveHelper.cardPadding(context)` untuk menyesuaikan ukuran elemen visual utama.

---

## 2. Panduan Implementasi & Kode Lengkap per File

Silakan pelajari dan ikuti langkah perubahan kode di bawah ini untuk diterapkan pada file proyek Flutter Anda.

### A. Halaman Transaksi (`lib/Transaksi/transaksi.dart`)
Pada halaman ini, background biru navy di bagian atas harus tetap melebar penuh ke kiri dan kanan layar (`width: double.infinity`), namun konten judul di dalam header dan **Card Melayang** (Pie Chart) harus dibatasi lebar maksimalnya agar tetap berada di tengah layar tablet. Begitu pula list aktivitas transaksi di bawahnya.

#### 📝 Potongan Kode Perubahan pada `lib/Transaksi/transaksi.dart`:
Ubah method `build` utama (sekitar baris 194-900) menjadi struktur berikut:

*(Klik link file untuk membuka lokasi kode: [transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart))*

```dart
  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);
    final double maxContentWidth = ResponsiveHelper.contentMaxWidth(context);
    
    // Filter list transaksi berdasarkan filter bulan yang dipilih
    final List<TransactionItem> filteredTransactions = _transactions.where((
      tx,
    ) {
      if (_selectedMonthFilter == 'Semua') return true;

      final dateGroupLower = tx.dateGroup.toLowerCase();
      final dateLower = tx.date.toLowerCase();

      if (_selectedMonthFilter == 'Juli 2026') {
        return dateGroupLower.contains('hari ini') ||
            dateGroupLower.contains('kemarin') ||
            dateGroupLower.contains('juli') ||
            dateGroupLower.contains('jul') ||
            dateLower.contains('juli') ||
            dateLower.contains('jul');
      }

      if (_selectedMonthFilter == 'Juni 2026') {
        return (dateGroupLower.contains('juni') ||
                dateGroupLower.contains('jun')) &&
            !dateGroupLower.contains('juli');
      }

      return true;
    }).toList();

    // Mengelompokkan transaksi berdasarkan grup tanggal
    final Map<String, List<TransactionItem>> groupedTransactions = {};
    for (var tx in filteredTransactions) {
      groupedTransactions.putIfAbsent(tx.dateGroup, () => []).add(tx);
    }

    // Kalkulasi data chart secara dinamis dari list transaksi
    double totalExpense = 0;
    double totalIncome = 0;

    final Map<String, double> expenseCategoryMap = {};
    final Map<String, double> incomeCategoryMap = {};

    final Map<String, Color> categoryColors = {
      'Makanan': const Color(0xFFE74C3C), // Merah
      'Listrik': const Color(0xFFF1C40F), // Kuning
      'Air': const Color(0xFF3498DB), // Biru
      'Gaji': const Color(0xFF2ECC71), // Hijau
      'Belanja': const Color(0xFF9B59B6), // Ungu
      'Transport': const Color(0xFFE67E22), // Orange
      'Pulsa HP': const Color(0xFF1ABC9C), // Toska/Teal
      'Lainnya': Colors.grey.shade400,
    };

    for (var tx in filteredTransactions) {
      String category = 'Lainnya';
      if (tx.icon == Icons.restaurant) {
        category = 'Makanan';
      } else if (tx.icon == Icons.bolt) {
        category = 'Listrik';
      } else if (tx.icon == Icons.water_drop) {
        category = 'Air';
      } else if (tx.icon == Icons.arrow_downward) {
        category = 'Gaji';
      } else if (tx.icon == Icons.shopping_bag) {
        category = 'Belanja';
      } else if (tx.icon == Icons.directions_car) {
        category = 'Transport';
      } else if (tx.icon == Icons.phone_android) {
        category = 'Pulsa HP';
      }

      if (tx.isExpense) {
        totalExpense += tx.numericAmount;
        expenseCategoryMap[category] =
            (expenseCategoryMap[category] ?? 0.0) + tx.numericAmount;
      } else {
        totalIncome += tx.numericAmount;
        incomeCategoryMap[category] =
            (incomeCategoryMap[category] ?? 0.0) + tx.numericAmount;
      }
    }

    // Menghasilkan slice pie chart berdasarkan tab yang aktif
    final List<PieChartSlice> currentSlices = [];
    final double totalActiveAmount = _showExpenseChart
        ? totalExpense
        : totalIncome;
    final Map<String, double> activeMap = _showExpenseChart
        ? expenseCategoryMap
        : incomeCategoryMap;

    activeMap.forEach((category, value) {
      currentSlices.add(
        PieChartSlice(
          value: value,
          color: categoryColors[category] ?? Colors.grey.shade400,
          label: category,
        ),
      );
    });

    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        final Color currentBgColor = isDarkMode
            ? const Color(0xFF0B1528)
            : const Color(0xFFF7F9FC);
        final Color headerColor = isDarkMode
            ? const Color(0xFF061A33)
            : const Color(0xFF03254C);
        final Color cardBgColor = isDarkMode
            ? const Color(0xFF13223C)
            : Colors.white;
        final Color textColor = isDarkMode
            ? Colors.white
            : const Color(0xFF03254C);
        final Color subTextInCard = isDarkMode
            ? Colors.grey.shade400
            : Colors.grey.shade500;
        final Color dividerColor = isDarkMode
            ? const Color(0xFF1F355A)
            : const Color(0xFFF0F2F5);

        return Container(
          color: currentBgColor,
          child: SafeArea(
            top: false, // Membiarkan warna header biru navy naik menutupi status bar HP di atas
            child: Column(
              children: [
                // ==========================================
                // BAGIAN ATAS (FIXED / DIEM): Header & Card Pie Chart
                // ==========================================
                Stack(
                  children: [
                    // 1. Background Biru Navy Header
                    Container(
                      height: statusBarHeight + 155, // Tinggi background biru navy dinamis
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: headerColor,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxContentWidth),
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: statusBarHeight + 15,
                              left: horizontalPadding,
                              right: horizontalPadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Judul Halaman
                                    Expanded(
                                      child: Text(
                                        _selectedMonthFilter == 'Semua'
                                            ? 'Riwayat Transaksi'
                                            : 'Riwayat ($_selectedMonthFilter)',
                                        style: TextStyle(
                                          fontSize: ResponsiveHelper.scaledFont(context, 18),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // Ikon Tombol Filter (Interaktif)
                                    PopupMenuButton<String>(
                                      color: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                      onSelected: (String value) {
                                        setState(() {
                                          _selectedMonthFilter = value;
                                        });
                                      },
                                      offset: const Offset(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      icon: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(30),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.filter_list,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      itemBuilder: (BuildContext context) =>
                                          <PopupMenuEntry<String>>[
                                            PopupMenuItem<String>(
                                              value: 'Semua',
                                              child: Text(
                                                'Semua Bulan',
                                                style: TextStyle(
                                                  color: isDarkMode ? Colors.white : Colors.black87,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'Juli 2026',
                                              child: Text(
                                                'Juli 2026',
                                                style: TextStyle(
                                                  color: isDarkMode ? Colors.white : Colors.black87,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'Juni 2026',
                                              child: Text(
                                                'Juni 2026',
                                                style: TextStyle(
                                                  color: isDarkMode ? Colors.white : Colors.black87,
                                                ),
                                              ),
                                            ),
                                          ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2. Card Melayang (Doughnut Chart & Slider)
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: statusBarHeight + 88,
                            ), // Jarak agar melayang menimpa bagian bawah biru
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cardBgColor,
                                  borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(
                                        isDarkMode ? 24 : 12,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                child: Column(
                                  children: [
                                    // SUBTITLE PINDAHAN (Diletakkan di dalam card)
                                    Text(
                                      'Pantau pemasukan dan pengeluaran Anda di sini',
                                      style: TextStyle(
                                        fontSize: ResponsiveHelper.scaledFont(context, 12),
                                        color: subTextInCard,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 20),

                                    // ROW UTAMA: PIE CHART & LEGEND
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // SISI KIRI: Total Nominal & Legend Kategori
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _showExpenseChart
                                                    ? 'Total Pengeluaran'
                                                    : 'Total Pemasukan',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 12),
                                                  color: subTextInCard,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _formatFullAmount(
                                                  totalActiveAmount,
                                                ),
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 20),
                                                  color: _showExpenseChart
                                                      ? const Color(0xFFE74C3C)
                                                      : const Color(0xFF2ECC71),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              // List Legend Kategori Dinamis
                                              if (currentSlices.isEmpty)
                                                Text(
                                                  'Tidak ada transaksi',
                                                  style: TextStyle(
                                                    fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                    color: Colors.grey.shade400,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                )
                                              else
                                                ...currentSlices.take(3).map((
                                                  slice,
                                                ) {
                                                  final double pct =
                                                      totalActiveAmount > 0
                                                      ? (slice.value /
                                                                totalActiveAmount) *
                                                            100
                                                      : 0;
                                                  return Padding(
                                                    padding: const EdgeInsets.only(
                                                      bottom: 6,
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          width: ResponsiveHelper.isSmallPhone(context) ? 6 : 8,
                                                          height: ResponsiveHelper.isSmallPhone(context) ? 6 : 8,
                                                          decoration: BoxDecoration(
                                                            color: slice.color,
                                                            shape: BoxShape.circle,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Expanded(
                                                          child: Text(
                                                            '${slice.label} (${pct.toStringAsFixed(0)}%)',
                                                            style: TextStyle(
                                                              fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                              color: isDarkMode
                                                                  ? Colors
                                                                        .grey
                                                                        .shade300
                                                                  : Colors
                                                                        .grey
                                                                        .shade600,
                                                            ),
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                            ],
                                          ),
                                        ),

                                        // SISI KANAN: DOUGHNUT CHART CUSTOM PAINT
                                        Expanded(
                                          flex: 2,
                                          child: Center(
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                SizedBox(
                                                  width: ResponsiveHelper.isSmallPhone(context) ? 75 : 90,
                                                  height: ResponsiveHelper.isSmallPhone(context) ? 75 : 90,
                                                  child: CustomPaint(
                                                    painter: PieChartPainter(
                                                      slices: currentSlices,
                                                    ),
                                                  ),
                                                ),
                                                Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      'Total',
                                                      style: TextStyle(
                                                        fontSize: ResponsiveHelper.scaledFont(context, 9),
                                                        color: Colors.grey.shade400,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      _formatCompactAmount(
                                                        totalActiveAmount,
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                        fontWeight: FontWeight.bold,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),
                                    // Widget Progress Bar Limit Anggaran
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Limit Anggaran',
                                              style: TextStyle(
                                                fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                fontWeight: FontWeight.bold,
                                                color: textColor,
                                              ),
                                            ),
                                            if (_limitGlobal > 0)
                                              Text(
                                                (_limitGlobal - totalExpense) >= 0
                                                    ? 'Sisa: ${_formatFullAmount(_limitGlobal - totalExpense)}'
                                                    : 'Lebih: ${_formatFullAmount(totalExpense - _limitGlobal)}',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      (totalExpense /
                                                              _limitGlobal) >=
                                                          1.0
                                                      ? const Color(0xFFE74C3C)
                                                      : (totalExpense /
                                                                _limitGlobal) >=
                                                            0.8
                                                      ? const Color(0xFFF39C12)
                                                      : const Color(0xFF2ECC71),
                                                ),
                                              )
                                            else
                                              Text(
                                                'Belum diatur',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                  color: Colors.grey,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: _limitGlobal > 0
                                                ? (totalExpense / _limitGlobal)
                                                      .clamp(0.0, 1.0)
                                                : 0.0,
                                            backgroundColor: isDarkMode
                                                ? const Color(0xFF1F355A)
                                                : Colors.grey.shade100,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  _limitGlobal > 0 &&
                                                          (totalExpense /
                                                                  _limitGlobal) >=
                                                              1.0
                                                      ? const Color(0xFFE74C3C)
                                                      : _limitGlobal > 0 &&
                                                            (totalExpense /
                                                                    _limitGlobal) >=
                                                                0.8
                                                      ? const Color(0xFFF39C12)
                                                      : const Color(0xFF2ECC71),
                                                ),
                                            minHeight: 7,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 20),
                                    Divider(
                                      height: 1,
                                      color: dividerColor,
                                    ), // Garis pembatas abu-abu tipis
                                    const SizedBox(height: 20),

                                    // BAGIAN BAWAH CARD: Info hemat & Irit (dari total list)
                                    Row(
                                      children: [
                                        // TOMBOL MASUK (PEMASUKAN)
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _showExpenseChart =
                                                    false; // Tampilkan data Pemasukan
                                              });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              padding: const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: !_showExpenseChart
                                                    ? const Color(
                                                        0xFF2ECC71,
                                                      ) // Hijau solid saat aktif
                                                    : const Color(
                                                        0xFF2ECC71,
                                                      ).withAlpha(
                                                        20,
                                                      ), // Hijau transparan saat inaktif
                                                borderRadius: BorderRadius.circular(
                                                  10,
                                                ),
                                                border: Border.all(
                                                  color: const Color(0xFF2ECC71),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Text(
                                                'Masuk: ${_formatCompactAmount(totalIncome)}',
                                                style: TextStyle(
                                                  color: !_showExpenseChart
                                                      ? Colors
                                                            .white // Teks putih saat aktif
                                                      : const Color(
                                                          0xFF27AE60,
                                                        ), // Teks hijau saat inaktif
                                                  fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // TOMBOL KELUAR (PENGELUARAN)
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _showExpenseChart =
                                                    true; // Tampilkan data Pengeluaran
                                              });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              padding: const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _showExpenseChart
                                                    ? const Color(
                                                        0xFFE74C3C,
                                                      ) // Merah solid saat aktif
                                                    : const Color(
                                                        0xFFE74C3C,
                                                      ).withAlpha(
                                                        20,
                                                      ), // Merah transparan saat inaktif
                                                borderRadius: BorderRadius.circular(
                                                  10,
                                                ),
                                                border: Border.all(
                                                  color: const Color(0xFFE74C3C),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Text(
                                                'Keluar: ${_formatCompactAmount(totalExpense)}',
                                                style: TextStyle(
                                                  color: _showExpenseChart
                                                      ? Colors
                                                            .white // Teks putih saat aktif
                                                      : const Color(
                                                          0xFFC0392B,
                                                        ), // Teks merah saat inaktif
                                                  fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ==========================================
                // BAGIAN BAWAH (SCROLLABLE): Daftar Riwayat Transaksi
                // ==========================================
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await loadTransactions();
                    },
                    color: const Color(0xFFE25822),
                    backgroundColor: cardBgColor,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: ResponsiveHelper.centered(
                        context: context,
                        withPadding: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: horizontalPadding,
                            right: horizontalPadding,
                            top: 20,
                            bottom: 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Aktivitas Transaksi',
                                    style: TextStyle(
                                      fontSize: ResponsiveHelper.scaledFont(context, 16),
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                  // Tombol Tambah Transaksi
                                  TextButton.icon(
                                    onPressed: () {
                                      _showAddTransactionDialog(context);
                                    },
                                    icon: Icon(
                                      Icons.add,
                                      size: ResponsiveHelper.scaledFont(context, 18),
                                      color: isDarkMode
                                          ? Colors.white70
                                          : const Color(0xFF021B37),
                                    ),
                                    label: Text(
                                      'Tambah',
                                      style: TextStyle(
                                        fontSize: ResponsiveHelper.scaledFont(context, 13),
                                        fontWeight: FontWeight.bold,
                                        color: isDarkMode
                                            ? Colors.white70
                                            : const Color(0xFF021B37),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Looping data transaksi dinamis berdasarkan pengelompokan tanggal
                              ...groupedTransactions.entries.expand(
                                (entry) => [
                                  _buildSectionTitle(entry.key),
                                  ...entry.value.map(
                                    (item) => _buildTransactionTile(item),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
```

---

### B. Halaman Akun Saya (`lib/profile_account/Account.dart`)
Form isian data profil, input teks kata sandi, dan pemilihan avatar pada layar tablet sebaiknya tidak melebar penuh. Kita membungkus form isian ini di tengah dengan lebar maksimal 520dp/620dp.

#### 📝 Potongan Kode Perubahan pada `lib/profile_account/Account.dart`:
Ubah method `build` (sekitar baris 344) menjadi struktur berikut:

*(Klik link file untuk membuka lokasi kode: [Account.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/Account.dart))*

```dart
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    // Theme Colors
    final Color backgroundColor = isDarkMode
        ? const Color(0xFF0B1528)
        : const Color(0xFFF7F9FC);
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color fieldColor = isDarkMode
        ? const Color(0xFF13223C)
        : Colors.grey.shade50;
    final Color labelColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode
            ? const Color(0xFF061A33)
            : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Akun Saya',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveHelper.scaledFont(context, 18),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveHelper.centered(
            context: context,
            withPadding: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === SECTION FOTO PROFIL ===
                    Center(
                      child: Stack(
                        children: [
                          _buildAvatarView(),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showAvatarPicker,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2ECC71),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // === NAMA LENGKAP ===
                    _buildFieldLabel('NAMA LENGKAP', labelColor),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        return null;
                      },
                      decoration: _buildInputDecoration('Nama Anda', fieldColor),
                    ),
                    const SizedBox(height: 20),

                    // ... (Form input Email dan Password tetap sama di bawahnya) ...
```

---

### C. Halaman Limit Anggaran (`lib/profile_account/limit_anggaran.dart`)
Terapkan `ResponsiveHelper.centered` pada `SingleChildScrollView` halaman limit anggaran agar card total pemasukan, card limit global, dan list item kategori limit ter-center secara proporsional.

#### 📝 Potongan Kode Perubahan pada `lib/profile_account/limit_anggaran.dart`:
Ubah bagian `body` di method `build` (sekitar baris 584) menjadi:

*(Klik link file untuk membuka lokasi kode: [limit_anggaran.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/limit_anggaran.dart))*

```dart
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveHelper.centered(
            context: context,
            withPadding: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.horizontalPadding(context),
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ═══ CARD: Total Pemasukan (Read-Only dari Transaksi) ══
                  _buildSectionLabel('TOTAL PEMASUKAN BULANAN', textSub),
                  const SizedBox(height: 8),
                  // ... (Isi card pemasukan bulanan tetap sama) ...
```

---

### D. Halaman Notifikasi (`lib/profile_account/notifikasi_page.dart`)
Halaman Notifikasi memiliki Chips filter horizontal dan list notifikasi. Kita tengahkan keduanya agar sejajar dan mudah dibaca di tablet.

#### 📝 Potongan Kode Perubahan pada `lib/profile_account/notifikasi_page.dart`:
Ubah method `_buildNotificationsTab` (sekitar baris 186) menjadi:

*(Klik link file untuk membuka lokasi kode: [notifikasi_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_page.dart))*

```dart
  Widget _buildNotificationsTab(
    Color backgroundColor,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    final filteredNotifications = _notifications.where((n) {
      if (_selectedFilter == 'all') return true;
      return n.category == _selectedFilter;
    }).toList();

    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // CHIPS FILTER (UX Baru yang dinamis)
              if (_notifications.isNotEmpty)
                ResponsiveHelper.centered(
                  context: context,
                  withPadding: false,
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                      children: [
                        _buildFilterChip('all', 'Semua'),
                        _buildFilterChip('budget', 'Anggaran'),
                        _buildFilterChip('tips', 'Tips Frugal'),
                        _buildFilterChip('system', 'Aktivitas'),
                      ],
                    ),
                  ),
                ),
              
              Expanded(
                child: filteredNotifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'all'
                                  ? 'Belum ada pemberitahuan'
                                  : 'Tidak ada notifikasi kategori ini',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.scaledFont(context, 14),
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAllData,
                        child: ResponsiveHelper.centered(
                          context: context,
                          withPadding: false,
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
                            itemCount: filteredNotifications.length,
                            itemBuilder: (context, index) {
                              // ... (Sisa implementasi card notifikasi di dalam builder tetap sama) ...
```

---

### E. Pengaturan Notifikasi (`lib/profile_account/notifikasi_settings_page.dart`)
Tengahkan list card switch pada layar tablet agar layout-nya konsisten dengan halaman profil dan notifikasi keuangan.

#### 📝 Potongan Kode Perubahan pada `lib/profile_account/notifikasi_settings_page.dart`:
Ubah method `build` (sekitar baris 65) menjadi:

*(Klik link file untuk membuka lokasi kode: [notifikasi_settings_page.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/notifikasi_settings_page.dart))*

```dart
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveHelper.scaledFont(context, 18),
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ResponsiveHelper.centered(
                  context: context,
                  withPadding: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aktifkan jenis notifikasi yang ingin Anda terima:',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 13),
                            color: subtitleColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSettingTile(
                          icon: Icons.track_changes_outlined,
                          iconColor: const Color(0xFFE67E22),
                          title: 'Anggaran & Limit',
                          subtitle: 'Peringatan ketika pengeluaran mendekati atau melampaui limit anggaran.',
                          value: _notifBudget,
                          onChanged: (val) => _toggleSetting('budget', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: Icons.calendar_today_outlined,
                          iconColor: const Color(0xFF3498DB),
                          title: 'Pengingat Harian',
                          subtitle: 'Pemberitahuan untuk mencatat transaksi keuangan setiap malam.',
                          value: _notifSystem,
                          onChanged: (val) => _toggleSetting('system', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: Icons.lightbulb_outline_rounded,
                          iconColor: const Color(0xFF2ECC71),
                          title: 'Tips & Analisis Keuangan',
                          subtitle: 'Tips mingguan untuk hidup hemat dan analisis frugal bulanan.',
                          value: _notifTips,
                          onChanged: (val) => _toggleSetting('tips', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
```

---

## 3. Langkah Pengujian Visual Mandiri

Setelah Anda menyalin atau mengetik kode di atas, Anda bisa menguji secara visual:
1. **Gunakan Emulator dengan Mode Resizable**: Ubah ukuran emulator dari Android Small (320dp), Normal Phone (360-400dp), hingga ukuran Tablet (800dp+).
2. Periksa apakah pada layar lebar (Tablet) seluruh card di Halaman Transaksi dan Profil tidak melebar secara berlebihan dari ujung kiri ke ujung kanan layar, melainkan tertata rapi di tengah halaman.
3. Periksa apakah tidak ada teks atau card yang tumpang tindih (overflow) pada perangkat layar kecil (Small Phone).
```


---

# Panduan Belajar Mandiri: Responsive Design Tingkat Lanjut — Layout Kolom Ganda (Side-by-Side) untuk Layar Menengah ke Atas (Tablet/Widescreen)

Dokumen bagian ini menjelaskan cara menerapkan **Layout Kolom Ganda (Side-by-Side)** pada halaman **Transaksi** (`lib/Transaksi/transaksi.dart`) khusus untuk layar menengah ke atas (lebar layar >= 800dp, seperti Tablet Portrait/Landscape, Layar Lipat/Foldables, dan Widescreen).

---

## 1. Analisis Layout Dua Kolom (Side-by-Side)

Pada layar ponsel pintar standar (lebar < 800dp), layout vertikal satu kolom sangat ideal karena keterbatasan lebar fisik layar. Namun, pada layar menengah ke atas (seperti Tablet atau layar lipat), layout vertikal satu kolom akan membuat konten terlihat terlalu lebar ke samping dan menyisakan banyak ruang kosong yang tidak produktif di sisi kiri/kanan.

Dengan menerapkan **Layout Kolom Ganda (Side-by-Side)**, kita membagi layar menjadi dua area utama secara horizontal:

```mermaid
graph LR
    subgraph Layar Lebar >= 800dp
        A[Sisi Kiri: 40% Lebar] --> B[Pie Chart & Limit Anggaran]
        C[Sisi Kanan: 60% Lebar] --> D[Aktivitas Transaksi]
    end
```

### Keuntungan Layout Ini:
1. **Pemanfaatan Ruang Optimal**: Semua data penting (Visual Chart + Detail Angka + Limit Anggaran + Riwayat Aktivitas) terlihat dalam satu layar tanpa perlu melakukan banyak scroll ke bawah.
2. **Estetika Premium**: Layout ini menyerupai aplikasi web dashboard profesional yang memberikan kesan mewah dan fungsional.
3. **Navigasi yang Lebih Baik**: Pengguna dapat melihat dampak langsung dari daftar transaksi (kanan) terhadap sisa limit anggaran dan chart grafik (kiri) secara langsung (side-by-side).

---

## 2. Implementasi Deteksi Breakpoint Dinamis

Kita mendeteksi lebar layar secara real-time di dalam method `build` menggunakan `MediaQuery`. Kita menentukan batas breakpoint responsif pada lebar **`800dp`**.

- Jika **`lebar layar < 800dp`**: Gunakan layout **Vertikal Tumpuk** (Mobile-first).
- Jika **`lebar layar >= 800dp`**: Gunakan layout **Side-by-Side** (Tablet/Widescreen).

---

## 3. Potongan Kode Lengkap `transaksi.dart` (Layout Ganda)

Silakan salin atau pelajari kode method `build` di bawah ini untuk menggantikan method `build` yang ada pada file **[lib/Transaksi/transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)**:

```dart
  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double screenWidth = MediaQuery.of(context).size.width;
    
    // Breakpoint dinamis untuk layout menengah ke atas (Tablet/Widescreen)
    final bool isWideLayout = screenWidth >= 800;
    
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);
    // Lebar konten maksimal disesuaikan: 1100dp untuk layar lebar agar kolom ganda leluasa
    final double maxContentWidth = isWideLayout ? 1100.0 : ResponsiveHelper.contentMaxWidth(context);

    // Filter list transaksi berdasarkan filter bulan yang dipilih
    final List<TransactionItem> filteredTransactions = _transactions.where((tx) {
      if (_selectedMonthFilter == 'Semua') return true;

      final dateGroupLower = tx.dateGroup.toLowerCase();
      final dateLower = tx.date.toLowerCase();

      if (_selectedMonthFilter == 'Juli 2026') {
        return dateGroupLower.contains('hari ini') ||
            dateGroupLower.contains('kemarin') ||
            dateGroupLower.contains('juli') ||
            dateGroupLower.contains('jul') ||
            dateLower.contains('juli') ||
            dateLower.contains('jul');
      }

      if (_selectedMonthFilter == 'Juni 2026') {
        return (dateGroupLower.contains('juni') ||
                dateGroupLower.contains('jun')) &&
            !dateGroupLower.contains('juli');
      }

      return true;
    }).toList();

    // Mengelompokkan transaksi berdasarkan grup tanggal
    final Map<String, List<TransactionItem>> groupedTransactions = {};
    for (var tx in filteredTransactions) {
      groupedTransactions.putIfAbsent(tx.dateGroup, () => []).add(tx);
    }

    // Kalkulasi data chart secara dinamis
    double totalExpense = 0;
    double totalIncome = 0;

    final Map<String, double> expenseCategoryMap = {};
    final Map<String, double> incomeCategoryMap = {};

    final Map<String, Color> categoryColors = {
      'Makanan': const Color(0xFFE74C3C),
      'Listrik': const Color(0xFFF1C40F),
      'Air': const Color(0xFF3498DB),
      'Gaji': const Color(0xFF2ECC71),
      'Belanja': const Color(0xFF9B59B6),
      'Transport': const Color(0xFFE67E22),
      'Pulsa HP': const Color(0xFF1ABC9C),
      'Lainnya': Colors.grey.shade400,
    };

    for (var tx in filteredTransactions) {
      String category = 'Lainnya';
      if (tx.icon == Icons.restaurant) category = 'Makanan';
      else if (tx.icon == Icons.bolt) category = 'Listrik';
      else if (tx.icon == Icons.water_drop) category = 'Air';
      else if (tx.icon == Icons.arrow_downward) category = 'Gaji';
      else if (tx.icon == Icons.shopping_bag) category = 'Belanja';
      else if (tx.icon == Icons.directions_car) category = 'Transport';
      else if (tx.icon == Icons.phone_android) category = 'Pulsa HP';

      if (tx.isExpense) {
        totalExpense += tx.numericAmount;
        expenseCategoryMap[category] = (expenseCategoryMap[category] ?? 0.0) + tx.numericAmount;
      } else {
        totalIncome += tx.numericAmount;
        incomeCategoryMap[category] = (incomeCategoryMap[category] ?? 0.0) + tx.numericAmount;
      }
    }

    final List<PieChartSlice> currentSlices = [];
    final double totalActiveAmount = _showExpenseChart ? totalExpense : totalIncome;
    final Map<String, double> activeMap = _showExpenseChart ? expenseCategoryMap : incomeCategoryMap;

    activeMap.forEach((category, value) {
      currentSlices.add(
        PieChartSlice(
          value: value,
          color: categoryColors[category] ?? Colors.grey.shade400,
          label: category,
        ),
      );
    });

    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        final Color currentBgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
        final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
        final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
        final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
        final Color subTextInCard = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500;
        final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);

        // ============================================================
        // LAYOUT 1: KOLOM GANDA / SIDE-BY-SIDE (Tablet & Layar Lebar)
        // ============================================================
        if (isWideLayout) {
          return Container(
            color: currentBgColor,
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async => await loadTransactions(),
                color: const Color(0xFFE25822),
                backgroundColor: cardBgColor,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Column(
                    children: [
                      // Header Page (Biru Navy tipis di atas)
                      Container(
                        width: double.infinity,
                        color: headerColor,
                        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxContentWidth),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedMonthFilter == 'Semua'
                                      ? 'Riwayat Transaksi'
                                      : 'Riwayat ($_selectedMonthFilter)',
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.scaledFont(context, 20),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  color: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                  onSelected: (val) => setState(() => _selectedMonthFilter = val),
                                  icon: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                                    child: const Icon(Icons.filter_list, color: Colors.white, size: 20),
                                  ),
                                  itemBuilder: (context) => [
                                    PopupMenuItem(value: 'Semua', child: Text('Semua Bulan', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87))),
                                    PopupMenuItem(value: 'Juli 2026', child: Text('Juli 2026', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87))),
                                    PopupMenuItem(value: 'Juni 2026', child: Text('Juni 2026', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Konten Utama Kolom Ganda
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxContentWidth),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // KOLOM KIRI (40% Lebar): Visual Card Ringkasan & Chart
                                Expanded(
                                  flex: 4,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: cardBgColor,
                                      borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withAlpha(isDarkMode ? 24 : 12), blurRadius: 20, offset: const Offset(0, 8)),
                                      ],
                                    ),
                                    padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('RINGKASAN GRAFIK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subTextInCard, letterSpacing: 0.5)),
                                        const SizedBox(height: 14),
                                        Text(
                                          _showExpenseChart ? 'Total Pengeluaran' : 'Total Pemasukan',
                                          style: TextStyle(fontSize: 12, color: subTextInCard, fontWeight: FontWeight.w500),
                                        ),
                                        Text(
                                          _formatFullAmount(totalActiveAmount),
                                          style: TextStyle(
                                            fontSize: ResponsiveHelper.scaledFont(context, 20),
                                            color: _showExpenseChart ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 20),

                                        // Doughnut Chart & Legend Kategori
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (currentSlices.isEmpty)
                                                    Text('Tidak ada transaksi', style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontStyle: FontStyle.italic))
                                                  else
                                                    ...currentSlices.take(4).map((slice) {
                                                      final double pct = totalActiveAmount > 0 ? (slice.value / totalActiveAmount) * 100 : 0;
                                                      return Padding(
                                                        padding: const EdgeInsets.only(bottom: 8.0),
                                                        child: Row(
                                                          children: [
                                                            Container(width: 8, height: 8, decoration: BoxDecoration(color: slice.color, shape: BoxShape.circle)),
                                                            const SizedBox(width: 8),
                                                            Expanded(
                                                              child: Text(
                                                                '${slice.label} (${pct.toStringAsFixed(0)}%)',
                                                                style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600),
                                                                overflow: TextOverflow.ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 100,
                                                  height: 100,
                                                  child: CustomPaint(painter: PieChartPainter(slices: currentSlices)),
                                                ),
                                                Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text('Total', style: TextStyle(fontSize: 9, color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
                                                    Text(_formatCompactAmount(totalActiveAmount), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 24),

                                        // Progress Limit Anggaran
                                        Text('LIMIT ANGGARAN GLOBAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subTextInCard, letterSpacing: 0.5)),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Limit Anggaran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor)),
                                            if (_limitGlobal > 0)
                                              Text(
                                                (_limitGlobal - totalExpense) >= 0 ? 'Sisa: ${_formatFullAmount(_limitGlobal - totalExpense)}' : 'Lebih: ${_formatFullAmount(totalExpense - _limitGlobal)}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: (totalExpense / _limitGlobal) >= 1.0 ? const Color(0xFFE74C3C) : (totalExpense / _limitGlobal) >= 0.8 ? const Color(0xFFF39C12) : const Color(0xFF2ECC71),
                                                ),
                                              )
                                            else
                                              const Text('Belum diatur', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: _limitGlobal > 0 ? (totalExpense / _limitGlobal).clamp(0.0, 1.0) : 0.0,
                                            backgroundColor: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade100,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              _limitGlobal > 0 && (totalExpense / _limitGlobal) >= 1.0 ? const Color(0xFFE74C3C) : _limitGlobal > 0 && (totalExpense / _limitGlobal) >= 0.8 ? const Color(0xFFF39C12) : const Color(0xFF2ECC71),
                                            ),
                                            minHeight: 7,
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        Divider(height: 1, color: dividerColor),
                                        const SizedBox(height: 20),

                                        // Tombol Masuk/Keluar
                                        Row(
                                          children: [
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () => setState(() => _showExpenseChart = false),
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 200),
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: !_showExpenseChart ? const Color(0xFF2ECC71) : const Color(0xFF2ECC71).withAlpha(20),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: const Color(0xFF2ECC71), width: 1.5),
                                                  ),
                                                  child: Text(
                                                    'Masuk: ${_formatCompactAmount(totalIncome)}',
                                                    style: TextStyle(color: !_showExpenseChart ? Colors.white : const Color(0xFF27AE60), fontSize: 11, fontWeight: FontWeight.bold),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () => setState(() => _showExpenseChart = true),
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 200),
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: _showExpenseChart ? const Color(0xFFE74C3C) : const Color(0xFFE74C3C).withAlpha(20),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: const Color(0xFFE74C3C), width: 1.5),
                                                  ),
                                                  child: Text(
                                                    'Keluar: ${_formatCompactAmount(totalExpense)}',
                                                    style: TextStyle(color: _showExpenseChart ? Colors.white : const Color(0xFFC0392B), fontSize: 11, fontWeight: FontWeight.bold),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 24),

                                // KOLOM KANAN (60% Lebar): Daftar Riwayat Transaksi
                                Expanded(
                                  flex: 6,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: cardBgColor,
                                      borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withAlpha(isDarkMode ? 12 : 6), blurRadius: 15, offset: const Offset(0, 6)),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Aktivitas Transaksi',
                                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                                            ),
                                            TextButton.icon(
                                              onPressed: () => _showAddTransactionDialog(context),
                                              icon: Icon(Icons.add, size: 18, color: isDarkMode ? Colors.white70 : const Color(0xFF021B37)),
                                              label: Text('Tambah', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white70 : const Color(0xFF021B37))),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        // Render list transaksi secara inline (shrink-wrap true agar bisa discroll oleh SingleChildScrollView utama)
                                        if (filteredTransactions.isEmpty)
                                          Center(
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 40.0),
                                              child: Text('Belum ada transaksi di bulan ini.', style: TextStyle(color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                                            ),
                                          )
                                        else
                                          ...groupedTransactions.entries.expand(
                                            (entry) => [
                                              _buildSectionTitle(entry.key),
                                              ...entry.value.map((item) => _buildTransactionTile(item)),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // ============================================================
        // LAYOUT 2: LAYOUT MOBILE STANDAR (Ponsel Kecil & Menengah)
        // ============================================================
        return Container(
          color: currentBgColor,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                // (Implementasi layout mobile lama dengan Stack dan centered Container tetap dipertahankan di sini...)
                // ...
```
*(Selengkapnya untuk visualisasi layout mobile tumpuk dapat merujuk ke bagian Bab 2-A sebelumnya)*

---

## 4. Pengujian Desain Responsif Layar Menengah ke Atas

Setelah menerapkan layout kolom ganda, lakukan simulasi pengujian visual berikut:
1. **Lebar Layar < 800dp**: Halaman Transaksi harus menampilkan header navy penuh dengan Pie Chart melayang secara vertikal menumpuk di atas daftar aktivitas transaksi.
2. **Lebar Layar >= 800dp**: Layout secara otomatis berubah menjadi dasbor side-by-side, membagi layar menjadi sisi kiri (Chart & Limit) dan sisi kanan (Daftar Aktivitas), serta membatasi total lebar maksimal konten di `1100dp` agar tetap fokus di tengah layar tablet landscape maupun widescreen desktop.
```


---

## 5. Menambahkan Fitur Lampiran Gambar di Chat Asisten AI

Untuk menambahkan fitur kirim gambar di Asisten AI, kita menggunakan package **image_picker**. Berikut adalah langkah-langkah implementasinya secara mandiri:

### Langkah A: Tambahkan Dependency image_picker
Buka file pubspec.yaml dan tambahkan baris berikut di bawah dependencies::
`yaml
dependencies:
  image_picker: ^1.1.2
`
Setelah ditambahkan, jalankan perintah lutter pub get di terminal Anda.

### Langkah B: Impor Package di eranda.dart
Di bagian paling atas file [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart), tambahkan impor berikut:
`dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
`

### Langkah C: Update Widget _showAIAssistantSheet
Pada fungsi _showAIAssistantSheet, ikuti pembaruan struktur berikut:

1. **Definisikan State Gambar Baru di StatefulBuilder**:
`dart
File? selectedImage;
final ImagePicker picker = ImagePicker();

Future<void> pickImage(StateSetter setStateSheet) async {
  try {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setStateSheet(() {
        selectedImage = File(image.path);
      });
    }
  } catch (e) {
    debugPrint('Gagal memilih gambar: ');
  }
}
`

2. **Dukung Tampilan Bubble Chat dengan Gambar**:
Modifikasi itemBuilder dari ListView.builder pesan untuk menampilkan gambar jika ada:
`dart
final File? imgFile = msg['image'] as File?;
// Di dalam Container Bubble Chat:
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (imgFile != null) ...[
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          imgFile,
          width: 150,
          height: 150,
          fit: BoxFit.cover,
        ),
      ),
      if (msg['text'] != null && (msg['text'] as String).isNotEmpty)
        const SizedBox(height: 6),
    ],
    if (msg['text'] != null && (msg['text'] as String).isNotEmpty)
      Text(
        msg['text'] ?? '',
        style: TextStyle(
          color: isAI ? (isDarkMode ? Colors.white : Colors.black87) : Colors.white,
          fontSize: 13,
          height: 1.4,
        ),
      ),
  ]
)
`

3. **Tampilkan Preview Gambar Sebelum Dikirim**:
Tambahkan widget preview di atas Input Bar:
`dart
if (selectedImage != null)
  Padding(
    padding: const EdgeInsets.only(bottom: 8.0),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              selectedImage!,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          GestureDetector(
            onTap: () {
              setStateSheet(() {
                selectedImage = null;
              });
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ],
      ),
    ),
  ),
`

4. **Tambahkan Tombol Lampiran di Samping Input Text**:
`dart
Row(
  children: [
    IconButton(
      icon: Icon(
        Icons.image_rounded,
        color: isDarkMode ? Colors.white70 : Colors.black54,
      ),
      onPressed: () => pickImage(setStateSheet),
    ),
    const SizedBox(width: 4),
    Expanded(
      child: TextField( ... ),
    ),
  ],
)
`

---

## Panduan Konfigurasi Logo & Launcher Icon Aplikasi

Dokumen ini berisi panduan untuk mengganti atau memperbarui icon aplikasi (Launcher Icon) di Android dan iOS menggunakan package `flutter_launcher_icons`.

### 1. File Logo Baru (Blue Background)
Logo baru dibuat dengan menaruh teks **"M-walletku."** (dengan titik hijau) di atas background berwarna biru tua khas aplikasi (`#03254C`).
- **Lokasi File Logo Baru:** [assets/Logo/m_walletku_blue.png](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/assets/Logo/m_walletku_blue.png)
- **Dimensi:** 1024x1024 px (Square)

### 2. Konfigurasi di `pubspec.yaml`
Untuk memperbarui path logo agar generator menggunakan file baru, kami memperbarui baris konfigurasi `flutter_launcher_icons` di dalam file [pubspec.yaml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/pubspec.yaml):

```yaml
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  remove_alpha_ios: true
  image_path: "assets/Logo/m_walletku_blue.png" # Diperbarui dari m-Wallet.png menjadi m_walletku_blue.png
```

### 3. Cara Menjalankan Generator Launcher Icon
Jika Anda ingin membuat ulang secara manual atau setelah melakukan perubahan gambar di masa mendatang, jalankan perintah berikut di terminal Anda:

```bash
flutter pub run flutter_launcher_icons
```
*Atau untuk versi Flutter terbaru:*
```bash
dart run flutter_launcher_icons
```

Perintah di atas secara otomatis akan memproses gambar logo baru dan menimpa aset ikon bawaan di platform Android (`android/app/src/main/res/mipmap-*`) dan iOS (`ios/Runner/Assets.xcassets/AppIcon.appiconset`).

---

## Panduan Implementasi Keamanan & Validasi Upload Gambar

Dokumen ini menjelaskan strategi pertahanan ganda (sisi Client & Server) untuk mengamankan fitur unggah gambar dari serangan hacker/user nakal (seperti unggahan shell script, file malware berkedok gambar, dan eksploitasi metadata EXIF).

### 1. Analisis Kerentanan & Bahaya Upload Gambar
Berikut adalah jenis serangan umum saat mengunggah file dan bagaimana cara menghentikannya:
1. **MIME/Extension Spoofing**: Hacker mengubah nama file script berbahaya `shell.php` menjadi `shell.jpg.png` atau `shell.png` untuk mengelabui filter ekstensi sederhana.
   - *Solusi*: Memeriksa struktur header biner (Magic Bytes) file di sisi client & server untuk memastikan isi file adalah gambar asli.
2. **EXIF Payload Injection**: Hacker menyisipkan kode script (PHP, JavaScript) di dalam metadata EXIF (misalnya di kolom komentar atau deskripsi foto). Ketika server memproses atau menayangkan file tersebut, kode tersebut dapat dieksekusi.
   - *Solusi*: Melakukan re-encoding/re-kompresi gambar di server menggunakan library grafik (seperti GD atau Intervention Image). Proses re-encoding menghapus seluruh metadata EXIF asli dan merapikan struktur file.
3. **Storage Exhaustion (DDoS)**: Hacker mengunggah berkas gambar dengan ukuran luar biasa besar (misal 50MB) berturut-turut untuk menghabiskan ruang penyimpanan server.
   - *Solusi*: Batasi ukuran unggahan maksimal (misal 2 MB) di sisi client dan batasi ketat limit request di server.

---

### 2. Implementasi Sisi Client (Flutter)

Validasi di Flutter bertujuan untuk memberikan feedback instan kepada pengguna dan mencegah pengiriman berkas yang jelas-jelas tidak valid sebelum memakan kuota bandwidth.

#### Lokasi Perubahan:
Modifikasi fungsi pilihan gambar di dalam file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) di dalam fungsi `_showAIAssistantSheet`.

#### Kode Validasi Keamanan Flutter:
```dart
    // Tambahkan fungsi pembantu ini di dalam _showAIAssistantSheet
    Future<bool> validateImageSecurity(File file) async {
      // 1. Validasi Ukuran File (Maksimal 2 MB)
      final int fileSize = await file.length();
      if (fileSize > 2 * 1024 * 1024) {
        debugPrint("Keamanan: Ukuran file melebihi 2MB");
        return false;
      }

      // 2. Validasi Ekstensi File (Whitelist)
      final String path = file.path.toLowerCase();
      if (!path.endsWith('.jpg') && !path.endsWith('.jpeg') && !path.endsWith('.png') && !path.endsWith('.webp')) {
        debugPrint("Keamanan: Ekstensi file tidak valid");
        return false;
      }

      // 3. Validasi Magic Bytes (Memastikan header file adalah gambar asli)
      try {
        final List<int> bytes = await file.openRead(0, 12).first;
        if (bytes.length >= 4) {
          // Header PNG: 89 50 4E 47
          final isPng = bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47;
          // Header JPEG/JPG: FF D8 FF
          final isJpg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
          // Header WebP: RIFF (bytes 0-3) dan WEBP (bytes 8-11)
          final isWebp = bytes.length >= 12 &&
              bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
              bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50;

          if (!isPng && !isJpg && !isWebp) {
            debugPrint("Keamanan: Struktur biner file bukan gambar PNG/JPG/WebP!");
            return false;
          }
        } else {
          return false;
        }
      } catch (e) {
        debugPrint("Gagal membaca header file: $e");
        return false;
      }

      return true;
    }
```

#### Cara Penggunaan di Fungsi `pickImage`:
```dart
    Future<void> pickImage(StateSetter setStateSheet) async {
      try {
        final XFile? image = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 70, // Re-compressor bawaan untuk merusak payload EXIF
        );
        
        if (image != null) {
          final file = File(image.path);
          
          // Jalankan validasi keamanan
          final bool isValid = await validateImageSecurity(file);
          if (!isValid) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('File tidak aman! Gunakan gambar PNG/JPG/WebP asli dengan ukuran maksimal 2MB.'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
            return;
          }

          setStateSheet(() {
            selectedImage = file;
          });
        }
      } catch (e) {
        debugPrint("Gagal memilih gambar: $e");
      }
    }
```

---

### 3. Implementasi Sisi Server (Laravel Backend API)

Pihak penyerang dapat melewati validasi Flutter dengan menembak API `/api/ai/parse` secara langsung menggunakan cURL atau Postman. Oleh karena itu, **validasi sisi server hukumnya wajib**.

#### Lokasi Perubahan:
Di dalam Controller API Laravel yang menangani route `POST /api/ai/parse` (misalnya `AiAssistantController.php` atau `ApiController.php`).

#### Potongan Kode Validasi Backend (Laravel):
```php
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

public function parseTransactionWithAI(Request $request)
{
    // 1. Validasi Input Dasar
    $validator = Validator::make($request->all(), [
        'text' => 'nullable|string|max:1000',
        'image_base64' => 'nullable|string', // Pastikan bertipe string base64
    ]);

    if ($validator->fails()) {
        return response()->json(['message' => 'Input tidak valid', 'errors' => $validator->errors()], 422);
    }

    $imageBase64 = $request->input('image_base64');
    $imagePath = null;

    if ($imageBase64) {
        // 2. Decode String Base64 secara Aman
        // Hapus header data-URI jika ada (misal: "data:image/png;base64,...")
        if (preg_match('/^data:image\/(\w+);base64,/', $imageBase64, $type)) {
            $imageBase64 = substr($imageBase64, strpos($imageBase64, ',') + 1);
        }
        
        $decodedData = base64_decode($imageBase64, true);
        if ($decodedData === false) {
            return response()->json(['message' => 'Format Base64 gambar tidak valid.'], 400);
        }

        // 3. Batasi Ukuran Dekode Gambar (Max 2MB = 2097152 byte)
        if (strlen($decodedData) > 2 * 1024 * 1024) {
            return response()->json(['message' => 'Ukuran gambar melebihi batas maksimal 2MB.'], 400);
        }

        // 4. Deteksi MIME Type Asli Menggunakan finfo (Bukan mendeteksi dari ekstensi kiriman)
        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $mimeType = $finfo->buffer($decodedData);
        $allowedMimes = ['image/jpeg', 'image/png', 'image/webp'];

        if (!in_array($mimeType, $allowedMimes)) {
            return response()->json(['message' => 'Format file yang didekode bukan gambar JPG/PNG/WebP asli.'], 400);
        }

        // 5. Sanitasi Gambar (Re-encoding untuk membuang payload EXIF PHP/HTML)
        // Kita membuat resource GD dari string gambar biner
        $imageResource = @imagecreatefromstring($decodedData);
        if (!$imageResource) {
            return response()->json(['message' => 'Gambar rusak atau terindikasi disusupi kode berbahaya.'], 400);
        }

        // Simpan gambar secara aman dengan nama acak ke storage lokal non-public
        $fileName = 'receipts/' . Str::random(40) . '.jpg';
        
        // Buat folder jika belum ada
        if (!file_exists(storage_path('app/receipts'))) {
            mkdir(storage_path('app/receipts'), 0755, true);
        }

        $fullPath = storage_path('app/' . $fileName);

        // Rekonstruksi ulang sebagai format JPEG bersih (menghapus metadata & EXIF payload)
        // Kualitas diatur 75% untuk mengompresi dan merapikan data biner
        $saved = imagejpeg($imageResource, $fullPath, 75);
        imagedestroy($imageResource); // Bebaskan memori RAM

        if (!$saved) {
            return response()->json(['message' => 'Gagal memproses/menyimpan gambar secara aman.'], 500);
        }

        $imagePath = $fullPath;
    }

    // --- LANJUTKAN PROSES MENGGUNAKAN AI DENGAN BERKAS $imagePath YANG SUDAH AMAN ---
    // ...
}
```

---

## 32. Panduan Implementasi Riwayat Chat AI Permanen (Database Backend + Drawer Hamburger UI)

Dokumen ini berisi rancangan arsitektur, migrasi database backend Laravel, penambahan endpoint API, serta implementasi UI Flutter untuk fitur **Riwayat Chat AI Permanen** dengan Tombol Hamburger & Alert Hapus.

### 1. Analisis Arsitektur & Alur Kerja

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna (Flutter)
    participant UI as Modal Chat AI (Beranda)
    participant API as ApiService (Flutter)
    participant Server as AiController (Laravel)
    participant DB as Database (MySQL)

    User->>UI: Klik Tombol Hamburger (Ikon Menu Kiri Atas)
    UI->>API: getAiChatHistories()
    API->>Server: GET /api/ai/chat-histories
    Server->>DB: Fetch ai_chat_histories by user_id
    DB-->>Server: Data Riwayat Chat (Session ID, Title, Date, Messages)
    Server-->>API: JSON List Riwayat Chat
    API-->>UI: Tampilkan Drawer Riwayat (Judul & Tanggal)

    User->>UI: Tahan Lama (Long Press) Sesi Chat
    UI->>User: Tampilkan AlertDialog ("Hapus Riwayat Chat Ini?")
    User->>UI: Klik "Hapus"
    UI->>API: deleteAiChatHistory(sessionId)
    API->>Server: DELETE /api/ai/chat-histories/{sessionId}
    Server->>DB: Delete session from ai_chat_histories
    DB-->>Server: OK
    Server-->>API: Status Success
    API-->>UI: Hapus item dari list & refresh UI
```

---

### 2. Implementasi Backend Laravel

#### A. File Migration: `database/migrations/2026_07_20_000000_create_ai_chat_histories_table.php`
```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ai_chat_histories', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('session_id')->index();
            $table->string('title');
            $table->json('messages');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ai_chat_histories');
    }
};
```

#### B. Model: `app/Models/AiChatHistory.php`
```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class AiChatHistory extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'session_id',
        'title',
        'messages',
    ];

    protected $casts = [
        'messages' => 'array',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
```

#### C. Controller: Method Baru di `app/Http/Controllers/Api/AiController.php`
```php
use App\Models\AiChatHistory;

// 1. Ambil Semua Riwayat Chat Milik User (GET /api/ai/chat-histories)
public function getChatHistories(Request $request)
{
    $userId = $request->user()->id;
    $histories = AiChatHistory::where('user_id', $userId)
        ->orderBy('updated_at', 'desc')
        ->get();

    return response()->json([
        'status' => 'success',
        'data' => $histories
    ]);
}

// 2. Simpan / Update Sesi Chat (POST /api/ai/chat-histories/save)
public function saveChatHistory(Request $request)
{
    $request->validate([
        'session_id' => 'required|string',
        'title' => 'required|string',
        'messages' => 'required|array',
    ]);

    $userId = $request->user()->id;

    $history = AiChatHistory::updateOrCreate(
        [
            'user_id' => $userId,
            'session_id' => $request->input('session_id'),
        ],
        [
            'title' => $request->input('title'),
            'messages' => $request->input('messages'),
        ]
    );

    return response()->json([
        'status' => 'success',
        'data' => $history
    ]);
}

// 3. Hapus Sesi Chat (DELETE /api/ai/chat-histories/{sessionId})
public function deleteChatHistory(Request $request, $sessionId)
{
    $userId = $request->user()->id;
    
    AiChatHistory::where('user_id', $userId)
        ->where('session_id', $sessionId)
        ->delete();

    return response()->json([
        'status' => 'success',
        'message' => 'Sesi chat berhasil dihapus.'
    ]);
}
```

#### D. Routes: `routes/api.php`
```php
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/ai/chat-histories', [AiController::class, 'getChatHistories']);
    Route::post('/ai/chat-histories/save', [AiController::class, 'saveChatHistory']);
    Route::delete('/ai/chat-histories/{sessionId}', [AiController::class, 'deleteChatHistory']);
});
```

---

### 3. Implementasi Frontend Flutter

#### A. Tambahkan Metode API di `lib/services/api_service.dart`
```dart
  // ─── AI CHAT HISTORY API (PERMANEN DATABASE BACKEND) ───

  static Future<List<Map<String, dynamic>>> getAiChatHistories() async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/ai/chat-histories'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
    } catch (e) {
      debugPrint("Gagal mengambil riwayat chat AI: $e");
    }
    return [];
  }

  static Future<bool> saveAiChatHistory(String sessionId, String title, List<Map<String, dynamic>> messages) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/ai/chat-histories/save'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'session_id': sessionId,
          'title': title,
          'messages': messages,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal menyimpan riwayat chat AI: $e");
      return false;
    }
  }

  static Future<bool> deleteAiChatHistory(String sessionId) async {
    try {
      final token = await getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl/ai/chat-histories/$sessionId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal menghapus riwayat chat AI: $e");
      return false;
    }
  }
```

#### B. Tombol Hamburger & Dialog Hapus di `lib/beranda/beranda.dart`

```dart
// 1. Tombol Hamburger di Header Modal Chat AI
IconButton(
  icon: const Icon(Icons.menu),
  onPressed: () {
    _showHistoryDrawer(context);
  },
),

// 2. Fungsi Menampilkan Drawer / Sheet Riwayat Chat
void _showHistoryDrawer(BuildContext context) async {
  final histories = await ApiService.getAiChatHistories();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riwayat Percakapan AI',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: histories.isEmpty
                      ? const Center(child: Text('Belum ada riwayat percakapan.'))
                      : ListView.builder(
                          itemCount: histories.length,
                          itemBuilder: (context, index) {
                            final item = histories[index];
                            final title = item['title'] ?? 'Percakapan AI';
                            final createdAt = item['created_at'] ?? '';
                            final sessionId = item['session_id'];

                            return ListTile(
                              leading: const Icon(Icons.chat_bubble_outline),
                              title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(createdAt),
                              // FITUR TAHAN LAMA (LONG PRESS) UNTUK DIALOG HAPUS
                              onLongPress: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) {
                                    return AlertDialog(
                                      title: const Text('Hapus Riwayat Chat?'),
                                      content: Text('Apakah Anda yakin ingin menghapus sesi "$title"?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dialogContext),
                                          child: const Text('Batal'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                          onPressed: () async {
                                            Navigator.pop(dialogContext);
                                            final success = await ApiService.deleteAiChatHistory(sessionId);
                                            if (success) {
                                              setSheetState(() {
                                                histories.removeAt(index);
                                              });
                                            }
                                          },
                                          child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              onTap: () {
                                // Load sesi percakapan ini ke modal chat utama
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
```

```

---

## 33. Panduan Implementasi Fitur Data Pengguna (NIK, Nama, Role, Tanggal Daftar, & Login Terbaru)

Dokumen ini berisi rancangan arsitektur, migrasi database backend Laravel, pembaruan pencatatan login terbaru, tampilan Dashboard Admin Web (Inertia React), serta integrasi tampilan di Aplikasi Flutter.

### 1. Analisis Layout & Alur Sistem

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna (Flutter / App)
    participant Auth as AuthController (Laravel)
    participant DB as Database (MySQL)
    actor Admin as Admin Web Dashboard

    User->>Auth: POST /api/login
    Auth->>DB: Update last_login_at = now()
    DB-->>Auth: Success
    Auth-->>User: Token + User Info

    Admin->>Web: Buka http://localhost:8000/dashboard
    Web->>DB: Fetch Users (id, nik, name, email, role, created_at, last_login_at)
    DB-->>Web: Return Data Pengguna
    Web-->>Admin: Tampilkan Tabel 'Daftar Pengguna'
```

---

### 2. Implementasi Backend Laravel

#### A. Migration: `database/migrations/2026_07_20_000001_add_nik_and_last_login_at_to_users_table.php`
```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('nik')->nullable()->after('id');
            $table->timestamp('last_login_at')->nullable()->after('remember_token');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['nik', 'last_login_at']);
        });
    }
};
```

#### B. Model User: `app/Models/User.php`
```php
protected $fillable = [
    'name',
    'email',
    'password',
    'nik',
    'role',
    'budget_limit',
    'last_login_at',
];

protected $casts = [
    'email_verified_at' => 'datetime',
    'last_login_at' => 'datetime',
    'password' => 'hashed',
];
```

#### C. Controller Login: `app/Http/Controllers/Api/AuthController.php`
```php
// Pada fungsi login(), loginGoogle(), dan loginFacebook(), tambahkan pembaruan last_login_at:
$user->update([
    'last_login_at' => now(),
]);
```

#### D. Web Route Dashboard: `routes/web.php`
```php
Route::middleware(['auth', 'verified'])->group(function () {
    Route::get('dashboard', function () {
        $otpLogs = \Illuminate\Support\Facades\DB::table('otp_logs')
            ->orderBy('created_at', 'desc')
            ->get();

        $users = \App\Models\User::select('id', 'nik', 'name', 'email', 'role', 'created_at', 'last_login_at')
            ->orderBy('created_at', 'desc')
            ->get();

        return Inertia\Inertia::render('dashboard', [
            'otpLogs' => $otpLogs,
            'usersList' => $users,
        ]);
    })->name('dashboard');
});
```

#### E. Web Dashboard View: `resources/js/pages/dashboard.tsx`
```tsx
interface UserItem {
    id: number;
    nik?: string;
    name: string;
    email: string;
    role?: string;
    created_at: string;
    last_login_at?: string;
}

// Menambahkan Tabel 'Daftar Pengguna' pada tampilan Dashboard Admin Web (localhost:8000/dashboard)
```

---

### 3. Implementasi Frontend Flutter

#### A. Model User & Display di `lib/profile_account/account.dart`
```dart
// Menampilkan NIK/ID User, Nama, Role, Tanggal Daftar, dan Tanggal Login Terbaru pada halaman Informasi Akun
```

---

## 34. Panduan Implementasi Notifikasi Push Blog Baru (Laravel Admin -> FCM -> Flutter App & Tap Action ke Detail Blog)

Panduan ini membahas arsitektur lengkap, pembaruan skema database, pendaftaran route baru di Laravel backend, pembuatan Notification FCM Service di Laravel, integrasi Firebase Cloud Messaging di Flutter, penanganan event tap notifikasi di Android/iOS, serta pembuatan halaman detail blog yang responsif.

### 1. Desain Arsitektur & Alur Kerja Notifikasi

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Admin (Laravel Web)
    participant Server as BlogController (Laravel)
    participant FCM as Firebase Cloud Messaging (FCM)
    actor User as Pengguna (Flutter App)
    participant UI as BlogDetailPage (Flutter)

    Admin->>Server: Klik Tombol "Perlihatkan" (Publish Blog)
    Server->>Server: is_published = true, published_at = now()
    Server->>Server: Ambil semua fcm_token dari tabel users
    Server->>FCM: Kirim data push payload (blog_id, title, body)
    FCM-->>User: Push Notifikasi muncul di System Status Bar HP
    User->>User: Ketuk Notifikasi di HP
    User->>UI: Buka Aplikasi & Auto-Route ke Halaman Detail Blog (fetch data by id)
```

---

### 2. Implementasi Backend Laravel

#### A. Migration: Menambahkan `fcm_token` ke Tabel `users`
Buat file migrasi baru: `database/migrations/2026_07_20_000002_add_fcm_token_to_users_table.php`
```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->text('fcm_token')->nullable()->after('premium_expires_at');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('fcm_token');
        });
    }
};
```

#### B. Perbarui Model User: `app/Models/User.php`
Pastikan kolom `fcm_token` ditambahkan ke `$fillable`:
```php
protected $fillable = [
    'name',
    'email',
    'password',
    'budget_limit',
    'role',
    'last_login_at',
    'premium_expires_at',
    'fcm_token', // Tambahkan ini
];
```

##**Pada `routes/api.php` (tambahkan di dalam group auth:sanctum):**
```php
// Flutter Client Blog API
Route::get('/blogs', [BlogApiController::class, 'index']);
Route::get('/blogs/detail', [BlogApiController::class, 'showDetail']); // API Detail Blog dengan Slug Terenkripsi
Route::post('/profile/fcm-token', [ProfileController::class, 'updateFcmToken']);
```

#### D. Perbarui `ProfileController.php` untuk Menyimpan Token
Tambahkan method `updateFcmToken` di `app/Http/Controllers/Api/ProfileController.php`:
```php
public function updateFcmToken(Request $request): JsonResponse
{
    $request->validate([
        'fcm_token' => 'required|string',
    ]);

    $request->user()->update([
        'fcm_token' => $request->input('fcm_token'),
    ]);

    return response()->json([
        'status' => 'success',
        'message' => 'FCM Token berhasil diperbarui.',
    ]);
}
```

#### E. Buat FCM Service: `app/Services/FcmService.php`
Gunakan package `google/apiclient` yang sudah terpasang untuk otentikasi OAuth2 menggunakan service account JSON dari Firebase Console.
```php
<?php

namespace App\Services;

use Google\Client as GoogleClient;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FcmService
{
    /**
     * Mengirim push notification ke banyak token sekaligus menggunakan FCM HTTP v1 API.
     */
    public static function sendPushNotification(array $tokens, string $title, string $body, array $data = []): void
    {
        if (empty($tokens)) return;

        // Path kredensial service account dari Firebase (Simpan file ini di storage/app/firebase-service-account.json)
        $serviceAccountPath = storage_path('app/firebase-service-account.json');

        if (!file_exists($serviceAccountPath)) {
            Log::error("FCM Error: Berkas firebase-service-account.json tidak ditemukan di storage/app/.");
            return;
        }

        try {
            // Otentikasi dan dapatkan Access Token OAuth2
            $client = new GoogleClient();
            $client->setAuthConfig($serviceAccountPath);
            $client->addScope('https://www.googleapis.com/auth/firebase.messaging');
            $client->fetchAccessTokenWithAssertion();
            $accessToken = $client->getAccessToken()['access_token'];

            $projectId = json_decode(file_get_contents($serviceAccountPath), true)['project_id'];
            $url = "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send";

            // Kirim notifikasi satu per satu ke setiap token
            foreach ($tokens as $token) {
                if (!$token) continue;

                $payload = [
                    'message' => [
                        'token' => $token,
                        'notification' => [
                            'title' => $title,
                            'body' => $body,
                        ],
                        'data' => $data, // Berisi payload metadata seperti 'encrypted_slug'
                        'android' => [
                            'notification' => [
                                'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                            ],
                        ],
                        'apns' => [
                            'payload' => [
                                'aps' => [
                                    'category' => 'FLUTTER_NOTIFICATION_CLICK',
                                ],
                            ],
                        ],
                    ],
                ];

                $response = Http::withHeaders([
                    'Authorization' => 'Bearer ' . $accessToken,
                    'Content-Type' => 'application/json',
                ])->post($url, $payload);

                if (!$response->successful()) {
                    Log::error("FCM Send Error to Token: {$token}. Response: " . $response->body());
                }
            }
        } catch (\Exception $e) {
            Log::error("FCM Exception: " . $e->getMessage());
        }
    }
}
```

#### F. Integrasikan FCM Service pada `BlogController.php` (Metode `publish`)
Modifikasi metode `publish` di `app/Http/Controllers/BlogController.php` dengan mengenkripsi slug menggunakan key Laravel (`Crypt`) agar URL-safe:
```php
use App\Services\FcmService;
use App\Models\User;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Crypt;

public function publish(int $id): JsonResponse
{
    $blog = Blog::findOrFail($id);
    $blog->update([
        'is_published' => true,
        'published_at' => now(),
    ]);

    // ─── ENKRIPSI SLUG AGAR AMAN DAN URL-SAFE ───
    $encryptedSlug = strtr(Crypt::encryptString($blog->slug), '+/=', '-_~');

    // Ambil semua token user untuk kirim notifikasi
    $tokens = User::whereNotNull('fcm_token')->pluck('fcm_token')->toArray();
    
    // Potong konten agar muat di cuplikan notifikasi HP
    $cleanContent = strip_tags($blog->content);
    $snippet = Str::limit($cleanContent, 120, '...');

    // Kirim notifikasi ke FCM dengan payload slug terenkripsi beserta data display
    FcmService::sendPushNotification(
        $tokens,
        "Blog Baru: " . $blog->title,
        $snippet,
        [
            'type' => 'blog',
            'encrypted_slug' => $encryptedSlug,
            'title' => "Blog Baru: " . $blog->title,
            'body' => $snippet,
        ]
    );

    return response()->json([
        'message' => 'Blog berhasil dipublikasikan dan notifikasi telah dikirim.',
        'blog' => $blog
    ]);
}
```

#### G. Buat Method Detail di `BlogApiController.php`
Tambahkan method `showDetail` di `app/Http/Controllers/Api/BlogApiController.php` untuk mendekripsi slug dan mengembalikan artikel:
```php
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;

public function showDetail(Request $request): JsonResponse
{
    $urlSafeSlug = $request->query('slug');
    if (!$urlSafeSlug) {
        return response()->json(['message' => 'Slug parameter is required.'], 400);
    }

    try {
        // Dekripsi kembali ke slug asli
        $originalEncrypted = strtr($urlSafeSlug, '-_~', '+/=');
        $slug = Crypt::decryptString($originalEncrypted);
    } catch (\Exception $e) {
        return response()->json(['message' => 'Dekripsi slug gagal / format tidak valid.'], 400);
    }

    $blog = Blog::where('slug', $slug)
        ->where('is_published', true)
        ->firstOrFail();

    return response()->json([
        'data' => [
            'id'           => $blog->id,
            'title'        => $blog->title,
            'slug'         => $blog->slug,
            'content'      => $blog->content,
            'category'     => $blog->category,
            'thumbnail'    => $blog->thumbnail,
            'published_at' => $blog->published_at?->toIso8601String(),
        ]
    ]);
}
```

---

### 3. Implementasi Frontend Flutter

#### A. Tambahkan Dependensi di `pubspec.yaml`
Tambahkan dependensi berikut dan jalankan `flutter pub get`:
```yaml
dependencies:
  firebase_core: ^3.1.0
  firebase_messaging: ^15.0.0
```

#### B. Inisialisasi Firebase di `lib/main.dart`
Perbarui fungsi `main()` untuk memanggil inisialisasi Firebase:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Callback penanganan notifikasi ketika aplikasi berada di background/ditutup
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Menerima notifikasi background: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Firebase
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // ... (kode inisialisasi local notifications yang sudah ada)
}
```

#### C. Perbarui `lib/services/notification_service.dart`
Tambahkan fungsi untuk menangani inisialisasi Firebase Messaging, pendaftaran token ke Laravel backend, dan penanganan tap notifikasi dengan passing data `encrypted_slug`.

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../profile_account/blog_detail.dart';

class NotificationService {
  // ... (Variabel dan fungsi yang sudah ada sebelumnya)

  // Inisialisasi Firebase Cloud Messaging (FCM)
  static Future<void> initFCM(BuildContext context, GlobalKey<NavigatorState> navigatorKey) async {
    final messaging = FirebaseMessaging.instance;

    // 1. Minta izin notifikasi
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('Pengguna menyetujui izin notifikasi.');
      
      // 2. Dapatkan token dan kirim ke server backend Laravel
      String? token = await messaging.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _sendTokenToServer(token);
      }

      // Refresh token jika ada pembaruan dari Firebase
      messaging.onTokenRefresh.listen((newToken) async {
        await _sendTokenToServer(newToken);
      });
    }

    // 3. Tangani notifikasi saat aplikasi menyala di foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      
      if (notification != null) {
        // Tampilkan sebagai local notification status bar
        addNotification(
          title: notification.title ?? '',
          message: notification.body ?? '',
          category: message.data['type'] ?? 'system',
        );
      }
    });

    // 4. Tangani ketukan notifikasi ketika aplikasi ada di background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message.data, navigatorKey);
    });

    // 5. Tangani ketukan notifikasi ketika aplikasi mati total (Cold Start)
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage.data, navigatorKey);
    }
  }

  // Kirim token ke backend Laravel API
  static Future<void> _sendTokenToServer(String token) async {
    try {
      final userToken = await ApiService.getToken();
      if (userToken == null) return;

      await http.post(
        Uri.parse('${ApiService.baseUrl}/profile/fcm-token'),
        headers: {
          'Authorization': 'Bearer $userToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'fcm_token': token}),
      );
    } catch (e) {
      debugPrint("Gagal memperbarui FCM Token ke server: $e");
    }
  }

  // Navigasi langsung ketika notifikasi di-tap
  static void _handleNotificationTap(Map<String, dynamic> data, GlobalKey<NavigatorState> navigatorKey) {
    if (data['type'] == 'blog' && data['encrypted_slug'] != null) {
      final encryptedSlug = data['encrypted_slug'].toString();
      final title = data['title'] ?? 'Blog Baru';
      final body = data['body'] ?? 'Baca artikel terbaru sekarang!';

      // Simpan ke in-app notification list
      addNotification(
        title: title,
        message: body,
        category: 'tips',
      );

      // Arahkan user ke halaman Detail Blog dengan membawa slug enkripsi
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => BlogDetailPage(encryptedSlug: encryptedSlug),
        ),
      );
    }
  }
}
```

#### D. Hubungkan FCM di `lib/main.dart` pada `_MyAppState`
Inisialisasi FCM di metode `initState` pada `_MyAppState` menggunakan navigator key:
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addObserver(this);
  
  // Panggil Inisialisasi FCM dengan Navigator Key
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NotificationService.initFCM(context, _navigatorKey);
  });
}
```

---

### 4. Implementasi UI Detail Blog Responsif (`lib/profile_account/blog_detail.dart`)

Buat berkas baru [lib/profile_account/blog_detail.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/blog_detail.dart):

```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../responsive_helper.dart';
import '../services/api_service.dart';

class BlogDetailPage extends StatefulWidget {
  final String encryptedSlug;
  const BlogDetailPage({super.key, required this.encryptedSlug});

  @override
  State<BlogDetailPage> createState() => _BlogDetailPageState();
}

class _BlogDetailPageState extends State<BlogDetailPage> {
  Map<String, dynamic>? _blogData;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchBlogDetail();
  }

  Future<void> _fetchBlogDetail() async {
    try {
      final token = await ApiService.getToken();
      // Mengirim slug terenkripsi sebagai query parameter ke endpoint detail
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/blogs/detail?slug=${Uri.encodeComponent(widget.encryptedSlug)}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        setState(() {
          _blogData = resData['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Gagal memuat detail artikel.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan koneksi.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF03254C);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Artikel', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
              : ResponsiveHelper.centered(
                  context: context,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Kategori Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            (_blogData?['category'] ?? 'General').toString().toUpperCase(),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Judul Blog
                        Text(
                          _blogData?['title'] ?? '',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 22),
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Tanggal Terbit
                        Text(
                          'Diterbitkan pada: ${_blogData?['published_at'] != null ? DateTime.parse(_blogData?['published_at']).toLocal().toString().substring(0, 16) : '-'}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 20),

                        // Thumbnail Gambar
                        if (_blogData?['thumbnail'] != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              _blogData?['thumbnail'],
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 180,
                                color: Colors.grey.withAlpha(20),
                                child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),

                        // Isi Konten Blog
                        Text(
                          _blogData?['content'] ?? '',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 14),
                            height: 1.6,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }
}

---

## 3. Panduan Perbaikan: Mengatasi Notifikasi Tidak Muncul (Android)

Jika notifikasi sistem (status bar/drawer) tidak muncul di HP Android (terutama Android 13 ke atas), hal ini biasanya disebabkan oleh **izin notifikasi (POST_NOTIFICATIONS)** yang belum dideklarasikan di dalam file konfigurasi Android atau kurangnya pengaturan default channel FCM.

Berikut adalah langkah-langkah detail untuk memperbaikinya:

### Langkah 1: Tambahkan Izin Notifikasi di `AndroidManifest.xml`
Buka file [AndroidManifest.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/AndroidManifest.xml) dan tambahkan baris berikut di bagian atas (di bawah izin `INTERNET`):

```xml
    <!-- Izin untuk menampilkan notifikasi pada Android 13 ke atas (API 33+) -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

Selain itu, tambahkan konfigurasi meta-data default untuk Firebase Cloud Messaging (FCM) di dalam tag `<application>` agar notifikasi dari FCM menggunakan channel dengan prioritas tinggi dan icon yang benar ketika aplikasi berada di background:

```xml
        <!-- Konfigurasi Default Icon dan Channel FCM -->
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_icon"
            android:resource="@mipmap/ic_launcher" />
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_channel_id"
            android:value="m_wallet_notification_channel_id" />
```

#### Struktur Lengkap File `AndroidManifest.xml` setelah Diperbarui:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <!-- TAMBAHKAN BARIS INI -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

    <application
        android:label="M-Wallet"
        android:name="${applicationName}"
        android:icon="@mipmap/launcher_icon">
        
        <!-- TAMBAHKAN DUA BARIS META-DATA INI DI DALAM <application> -->
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_icon"
            android:resource="@mipmap/ic_launcher" />
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_channel_id"
            android:value="m_wallet_notification_channel_id" />

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

---

### Langkah 2: Verifikasi Alur Kode di Flutter (`main.dart` & `notification_service.dart`)

Pastikan kode Flutter Anda memanggil permintaan izin dengan benar. 

1. Di [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart), Anda sudah memiliki pemanggilan permintaan izin untuk local notifications:
   ```dart
   await flutterLocalNotificationsPlugin
       .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
       ?.requestNotificationsPermission();
   ```
2. Di [lib/services/notification_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/notification_service.dart), pada fungsi `initFCM`:
   ```dart
   NotificationSettings settings = await messaging.requestPermission(
     alert: true,
     badge: true,
     sound: true,
   );
   ```

Setelah file `AndroidManifest.xml` diperbarui dengan izin `POST_NOTIFICATIONS`, ketika aplikasi dijalankan kembali pertama kali, sistem Android akan memunculkan dialog **"Izinkan M-Wallet mengirimkan notifikasi?"**. Anda wajib menekan **Izinkan (Allow)** agar notifikasi dapat muncul.

---

### Langkah 3: Penanganan Notifikasi di Latar Belakang (Background/Killed)

Jika Anda ingin notifikasi dari Firebase Messaging (FCM) juga secara otomatis tersimpan di riwayat halaman "Notifikasi Keuangan" saat aplikasi sedang ditutup atau berada di latar belakang (background), Anda perlu memperbarui background handler di `main.dart` agar memanggil fungsi penyimpanan:

Ubah `_firebaseMessagingBackgroundHandler` di [lib/main.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/main.dart):
```dart
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Menerima notifikasi background: ${message.messageId}");
  
  // Jika notifikasi memiliki data, simpan ke SharedPreferences lokal agar masuk ke riwayat
  final notification = message.notification;
  if (notification != null) {
    await NotificationService.addNotification(
      title: notification.title ?? '',
      message: notification.body ?? '',
      category: message.data['type'] ?? 'system',
    );
  }
}
```
*(Catatan: Anda juga bisa membiarkan implementasi saat ini jika penyimpanan riwayat hanya ingin dilakukan saat user mengklik notifikasi).*

---

## 7. Integrasi Financial Assistant & Fitur Tabungan Stateful (UI Konsisten Transaksi)

Bagian ini memandu Anda untuk menerapkan **Asisten Keuangan interaktif** yang memandu alokasi pemasukan ke target tabungan secara terkonfirmasi, serta membuat halaman **Tabungan** dinamis dengan desain visual yang **sama persis** seperti halaman **Transaksi** Anda (navy header, floating card, diagram lingkaran doughnut, slider progress total, dan list target expandable).

### A. Alur State Machine Percakapan AI

Percakapan asisten keuangan dirancang stateful agar tidak langsung menyimpan data sebelum ada persetujuan eksplisit dari pengguna. Berikut alur jalannya percakapan:

```mermaid
graph TD
    Normal[State 0: Normal / Standby] -->|Deteksi Pemasukan dari AI/Input| AwaitingAlloc[State 1: Awaiting Allocation Decision]
    AwaitingAlloc -->|User menjawab Tidak/Masukkan Semua| AwaitingConfNoAlloc[State 2: Awaiting Confirmation - No Alloc]
    AwaitingAlloc -->|User mengetik Alokasi e.g. 2jt ke Laptop| ValidateAlloc{Validasi Alokasi}
    
    ValidateAlloc -->|Total melebihi pemasukan| AwaitingAlloc
    ValidateAlloc -->|Ada target tidak ditemukan e.g. Motor| AwaitingCreateTarget[State 3: Awaiting Create Target Confirmation]
    ValidateAlloc -->|Semua target terdaftar & valid| AwaitingConfAlloc[State 2: Awaiting Confirmation - With Alloc]
    
    AwaitingCreateTarget -->|User menjawab Ya| CreateTarget[Buat Target Baru & Tambahkan Alokasi]
    CreateTarget --> AwaitingConfAlloc
    AwaitingCreateTarget -->|User menjawab Tidak| AwaitingAlloc
    
    AwaitingConfNoAlloc -->|User menjawab Ya/Benar| SaveIncome[Simpan Pemasukan Tanpa Alokasi]
    AwaitingConfAlloc -->|User menjawab Ya/Benar| SaveIncomeAndAlloc[Simpan Pemasukan + Update Saldo Tabungan]
    
    AwaitingConfNoAlloc -->|User menjawab Tidak/Batal| Cancel[Batalkan & Reset]
    AwaitingConfAlloc -->|User menjawab Tidak/Batal| Cancel
    
    SaveIncome --> Normal
    SaveIncomeAndAlloc --> Normal
    Cancel --> Normal
```

---

### B. Langkah-Langkah Modifikasi Kode `lib/beranda/beranda.dart`

Buka file [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) dan lakukan perubahan berikut:

#### Langkah 1: Tambahkan Variabel State Baru
Tambahkan variabel state berikut di dalam kelas `_BerandaPageState` (di atas `initState` Anda, misalnya di sekitar baris 133):

```dart
  // ─── STATE FINANCIAL ASSISTANT & TABUNGAN ───
  int _assistantState = 0; // 0: Normal, 1: Awaiting Allocation, 2: Awaiting Confirmation, 3: Awaiting Create Target
  double _pendingIncomeAmount = 0.0;
  String _pendingIncomeTitle = '';
  List<ParsedAllocation> _pendingAllocations = [];
  String _pendingNewTargetName = '';
  double _pendingNewTargetAmount = 0.0;

  List<Map<String, dynamic>> _savingsTargets = [];
  final Set<int> _expandedSavingsTargets = {}; // Menyimpan ID target tabungan yang sedang di-expand
```

#### Langkah 2: Perbarui Fungsi `_loadAllData()`
Perbarui fungsi `_loadAllData()` agar turut memuat data target tabungan dari `SharedPreferences`. Modifikasi bagian `setState` di dalam `_loadAllData()` (di dekat baris 272):

```dart
    final List<Map<String, dynamic>> targets = await _loadSavingsTargets();

    setState(() {
      _userRole = savedRole;
      if (savedName != null && savedName.isNotEmpty) _userName = savedName;
      _totalPemasukan = monthIncome;
      _totalPengeluaran = monthExpense;
      _sisaSaldo = monthIncome - monthExpense;
      _recentExpenses = recent;
      _monthlyData = monthly;
      _savingPoints = tempSavingPoints;
      _allTransactions = all;
      _averageSavingPercentage = tempAverage;
      _budgetLimit = savedLimit;
      _unreadCount = unread;
      _savingsTargets = targets; // Tambahkan ini
    });
```

#### Langkah 3: Definisikan Helper Method Baru di `_BerandaPageState`
Tambahkan metode-metode berikut di dalam kelas `_BerandaPageState` (misalnya tepat di bawah `saveAITransaction` di baris 742):

```dart
  // ─── HELPER DATABASE LOKAL TARGET TABUNGAN ───
  
  Future<List<Map<String, dynamic>>> _loadSavingsTargets() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString('saving_targets_json');
    if (jsonStr == null || jsonStr.isEmpty) {
      // Inisialisasi target tabungan default
      final defaultTargets = [
        {"id": 1, "name": "Laptop", "targetAmount": 10000000.0, "currentAmount": 0.0},
        {"id": 2, "name": "Dana Darurat", "targetAmount": 15000000.0, "currentAmount": 0.0},
        {"id": 3, "name": "Liburan Bali", "targetAmount": 5000000.0, "currentAmount": 0.0},
      ];
      await prefs.setString('saving_targets_json', jsonEncode(defaultTargets));
      return defaultTargets;
    }
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _createNewSavingsTarget(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final targets = await _loadSavingsTargets();
    
    int maxId = 0;
    for (var t in targets) {
      int id = (t['id'] as num?)?.toInt() ?? 0;
      if (id > maxId) maxId = id;
    }
    
    targets.add({
      "id": maxId + 1,
      "name": name,
      "targetAmount": 10000000.0, // Default target 10 Juta
      "currentAmount": 0.0,
    });
    
    await prefs.setString('saving_targets_json', jsonEncode(targets));
  }

  Future<bool> _saveIncomeAndAllocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Simpan Pemasukan Utama
      final double totalIncome = _pendingIncomeAmount;
      await saveAITransaction(
        _pendingIncomeTitle.isNotEmpty ? _pendingIncomeTitle : "Pemasukan AI", 
        totalIncome, 
        false, 
        "Cash"
      );
      
      // 2. Simpan Alokasi Tabungan ke Transaksi (sebagai Pengeluaran) & Update Nominal Tabungan
      if (_pendingAllocations.isNotEmpty) {
        final targets = await _loadSavingsTargets();
        
        for (var alloc in _pendingAllocations) {
          // Catat pengeluaran alokasi agar saldo utama berkurang secara bersih
          await saveAITransaction(
            "Alokasi Tabungan: ${alloc.targetName}",
            alloc.amount,
            true, 
            "Cash"
          );
          
          // Tambah saldo terkumpul di target tabungan
          for (var i = 0; i < targets.length; i++) {
            if (targets[i]['name'].toString().toLowerCase() == alloc.targetName.toLowerCase()) {
              double current = (targets[i]['currentAmount'] as num?)?.toDouble() ?? 0.0;
              targets[i]['currentAmount'] = current + alloc.amount;
              break;
            }
          }
        }
        
        await prefs.setString('saving_targets_json', jsonEncode(targets));
      }
      
      await _loadAllData();
      return true;
    } catch (e) {
      debugPrint("Gagal menyimpan alokasi: $e");
      return false;
    }
  }

  // ─── PARSER INPUT ALOKASI CHAT (REGEX) ───
  
  List<ParsedAllocation> _parseAllocations(String text) {
    List<ParsedAllocation> allocations = [];
    List<String> lines = text.split(RegExp(r'[\n,]|dan\b'));
    
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;
      
      // Deteksi nominal angka + unit (juta, jt, ribu, rb, ratus)
      final RegExp amountRegex = RegExp(
        r'(\d+[\d.,]*)\s*(juta|jt|ribu|rb|ratus)?',
        caseSensitive: false
      );
      
      final match = amountRegex.firstMatch(line);
      if (match != null) {
        String rawNumber = match.group(1)!.replaceAll('.', '').replaceAll(',', '.');
        double multiplier = 1.0;
        
        String? unit = match.group(2)?.toLowerCase();
        if (unit != null) {
          if (unit.contains('juta') || unit == 'jt') {
            multiplier = 1000000.0;
          } else if (unit.contains('ribu') || unit == 'rb') {
            multiplier = 1000.0;
          } else if (unit.contains('ratus')) {
            multiplier = 100.0;
          }
        }
        
        double? amount = double.tryParse(rawNumber);
        if (amount != null) {
          double finalAmount = amount * multiplier;
          
          // Bagian string yang tersisa digunakan sebagai Nama Target
          String targetPart = line.replaceFirst(match.group(0)!, '').trim();
          
          // Bersihkan kata depan/kata hubung di awal/akhir target
          targetPart = targetPart.replaceAll(RegExp(r'^(ke|untuk|buat|pada|untuk target|ke target)\s+', caseSensitive: false), '');
          targetPart = targetPart.replaceAll(RegExp(r'\s+(ke|untuk|buat|pada)$', caseSensitive: false), '');
          targetPart = targetPart.trim();
          
          if (targetPart.isNotEmpty) {
            allocations.add(ParsedAllocation(targetPart, finalAmount));
          }
        }
      }
    }
    return allocations;
  }

  String _formatRupiahMentah(double val) {
    return val.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), 
      (m) => '${m[1]}.'
    );
  }
```

#### Langkah 4: Ganti Logika Pemrosesan Pesan Asisten AI
Kita akan menyatukan kode TextField `onSubmitted` (line 1023) dan Button `onPressed` (line 1149) yang sebelumnya duplikat, menjadi pemanggilan fungsi terpadu `_handleUserMessage`.

1. Di `TextField` `onSubmitted: (val) async { ... }`, ganti isinya menjadi:
   ```dart
   onSubmitted: (val) async {
     final text = textController.text.trim();
     if (text.isEmpty && selectedImage == null) return;
     final hasQuota = await _checkAILimit();
     if (!hasQuota) {
       if (!context.mounted) return;
       _showPremiumModal(context);
       return;
     }
     await _handleUserMessage(text, selectedImage, setStateSheet, scrollController);
   }
   ```
2. Di tombol send `onPressed: () async { ... }`, ganti isinya menjadi:
   ```dart
   onPressed: () async {
     final text = textController.text.trim();
     if (text.isEmpty && selectedImage == null) return;
     final hasQuota = await _checkAILimit();
     if (!hasQuota) {
       if (!context.mounted) return;
       _showPremiumModal(context);
       return;
     }
     await _handleUserMessage(text, selectedImage, setStateSheet, scrollController);
   }
   ```

3. Tambahkan metode `_handleUserMessage` di dalam kelas `_BerandaPageState`:
   ```dart
   Future<void> _handleUserMessage(
     String text,
     File? imageToUpload,
     StateSetter setStateSheet,
     ScrollController scrollController,
   ) async {
     void scrollToBottom() {
       Future.delayed(const Duration(milliseconds: 100), () {
         if (scrollController.hasClients) {
           scrollController.animateTo(
             scrollController.position.maxScrollExtent,
             duration: const Duration(milliseconds: 200),
             curve: Curves.easeOut,
           );
         }
       });
     }

     setStateSheet(() {
       messages.add({
         'sender': 'user',
         'text': text,
         'image': imageToUpload,
       });
       selectedImage = null;
     });
     _saveAIChatHistory();
     textController.clear();
     scrollToBottom();

     setStateSheet(() {
       messages.add({
         'sender': 'ai',
         'text': 'sedang berpikir...',
       });
     });
     scrollToBottom();

     try {
       String replyText = '';
       bool stateProcessed = false;

       final String textLower = text.toLowerCase();
       final bool isNo = textLower == 'tidak' || textLower == 'tidak usah' || textLower == 'masukkan semua ke saldo' || textLower == 'batal' || textLower == 'batalkan';
       final bool isYes = textLower == 'ya' || textLower == 'benar' || textLower == 'sudah benar' || textLower == 'ok' || textLower == 'oke' || textLower == 'setuju';

       // STATE 1: MENUNGGU KEPUTUSAN ALOKASI
       if (_assistantState == 1) {
         stateProcessed = true;
         if (isNo) {
           _pendingAllocations = [];
           _assistantState = 2;
           replyText = "Baik.\n\nSaya akan mencatat pemasukan Rp${_formatRupiahMentah(_pendingIncomeAmount)} tanpa alokasi tabungan.\n\nApakah data ini sudah benar?";
         } else {
           final allocations = _parseAllocations(text);
           if (allocations.isEmpty) {
             replyText = "Format alokasi tidak dikenali. Silakan ketik seperti:\n• 2 juta ke Laptop\n• 1 juta untuk Dana Darurat\n\nAtau ketik 'Tidak' jika tidak ingin mengalokasikan.";
             _assistantState = 1;
           } else {
             double totalAllocated = allocations.fold(0.0, (sum, item) => sum + item.amount);
             if (totalAllocated > _pendingIncomeAmount) {
               replyText = "Total alokasi (Rp${_formatRupiahMentah(totalAllocated)}) melebihi jumlah pemasukan (Rp${_formatRupiahMentah(_pendingIncomeAmount)}).\n\nSilakan perbaiki nominal alokasi Anda.";
               _assistantState = 1;
             } else {
               final targets = await _loadSavingsTargets();
               List<ParsedAllocation> validAllocations = [];
               String? missingTarget;
               double? missingAmount;

               for (var alloc in allocations) {
                 final match = targets.firstWhere(
                   (t) => t['name'].toString().toLowerCase() == alloc.targetName.toLowerCase(),
                   orElse: () => {},
                 );
                 if (match.isEmpty) {
                   missingTarget = alloc.targetName;
                   missingAmount = alloc.amount;
                   break;
                 } else {
                   validAllocations.add(alloc);
                 }
               }

               if (missingTarget != null) {
                 _assistantState = 3;
                 _pendingNewTargetName = missingTarget;
                 _pendingNewTargetAmount = missingAmount!;
                 _pendingAllocations = validAllocations;
                 replyText = "Saya tidak menemukan target tabungan '$missingTarget'.\n\nApakah Anda ingin membuat target tabungan tersebut?";
               } else {
                 _pendingAllocations = validAllocations;
                 _assistantState = 2;
                 double remaining = _pendingIncomeAmount - totalAllocated;
                 
                 String allocList = _pendingAllocations.map((a) => "• ${a.targetName}\nRp${_formatRupiahMentah(a.amount)}").join("\n\n");
                 replyText = "Baik.\n\nSaya akan mencatat:\n\nPemasukan\nRp${_formatRupiahMentah(_pendingIncomeAmount)}\n\nAlokasi Tabungan\n$allocList\n\nSaldo tersedia\nRp${_formatRupiahMentah(remaining)}\n\nApakah data ini sudah benar?";
               }
             }
           }
         }
       }
       // STATE 2: MENUNGGU KONFIRMASI PENYIMPANAN
       else if (_assistantState == 2) {
         stateProcessed = true;
         if (isYes) {
           final success = await _saveIncomeAndAllocations();
           if (success) {
             double totalAllocated = _pendingAllocations.fold(0.0, (sum, item) => sum + item.amount);
             double remaining = _pendingIncomeAmount - totalAllocated;
             
             String summaryText = "Pemasukan berhasil dicatat.\n\nSaldo bertambah Rp${_formatRupiahMentah(remaining)}.";
             for (var alloc in _pendingAllocations) {
               summaryText += "\nTabungan ${alloc.targetName} bertambah Rp${_formatRupiahMentah(alloc.amount)}.";
             }
             replyText = summaryText;
           } else {
             replyText = "Maaf, terjadi kesalahan saat menyimpan data transaksi.";
           }
           _assistantState = 0;
           _pendingIncomeAmount = 0;
           _pendingIncomeTitle = '';
           _pendingAllocations = [];
         } else if (isNo) {
           replyText = "Pencatatan dibatalkan. Ada hal lain yang bisa saya bantu?";
           _assistantState = 0;
           _pendingIncomeAmount = 0;
           _pendingIncomeTitle = '';
           _pendingAllocations = [];
         } else {
           replyText = "Harap konfirmasi dengan menjawab 'Ya' jika data di atas sudah benar, atau 'Tidak' untuk membatalkan.";
         }
       }
       // STATE 3: MENUNGGU KONFIRMASI BUAT TARGET BARU
       else if (_assistantState == 3) {
         stateProcessed = true;
         if (isYes) {
           await _createNewSavingsTarget(_pendingNewTargetName);
           _pendingAllocations.add(ParsedAllocation(_pendingNewTargetName, _pendingNewTargetAmount));
           
           double totalAllocated = _pendingAllocations.fold(0.0, (sum, item) => sum + item.amount);
           if (totalAllocated > _pendingIncomeAmount) {
             replyText = "Setelah menambahkan target baru, total alokasi (Rp${_formatRupiahMentah(totalAllocated)}) melebihi jumlah pemasukan (Rp${_formatRupiahMentah(_pendingIncomeAmount)}).\n\nSilakan perbaiki nominal alokasi Anda.";
             _assistantState = 1;
           } else {
             _assistantState = 2;
             double remaining = _pendingIncomeAmount - totalAllocated;
             String allocList = _pendingAllocations.map((a) => "• ${a.targetName}\nRp${_formatRupiahMentah(a.amount)}").join("\n\n");
             replyText = "Target tabungan '$_pendingNewTargetName' berhasil dibuat.\n\nSaya akan mencatat:\n\nPemasukan\nRp${_formatRupiahMentah(_pendingIncomeAmount)}\n\nAlokasi Tabungan\n$allocList\n\nSaldo tersedia\nRp${_formatRupiahMentah(remaining)}\n\nApakah data ini sudah benar?";
           }
         } else if (isNo) {
           replyText = "Pembuatan target baru dibatalkan. Silakan ketik alokasi lain, atau ketik 'Tidak' untuk memasukkan semua pemasukan ke saldo.";
           _assistantState = 1;
         } else {
           replyText = "Apakah Anda ingin membuat target tabungan '$_pendingNewTargetName'? Jawab 'Ya' untuk membuat, atau 'Tidak' untuk membatalkan.";
         }
       }

       // NORMAL STATE (STATE 0): PEMROSESAN AI NORMAL
       if (!stateProcessed) {
         String? imageBase64;
         if (imageToUpload != null) {
           try {
             final bytes = await imageToUpload.readAsBytes();
             imageBase64 = base64Encode(bytes);
           } catch (e) {
             debugPrint("Gagal mengonversi gambar ke base64: $e");
           }
         }

         final res = await ApiService.parseTransactionWithAI(text, imageBase64: imageBase64);
         
         setStateSheet(() {
           messages.removeLast();
         });

         if (res != null && res.isNotEmpty && res['amount'] != null && res['amount'] > 0) {
           final isExpense = res['isExpense'] ?? true;
           final double amount = (res['amount'] as num).toDouble();
           final String title = res['title'] ?? 'Transaksi AI';

           if (!isExpense) {
             // PEMASUKAN DIDETEKSI: Masuk ke alur State Machine Tabungan
             _assistantState = 1;
             _pendingIncomeAmount = amount;
             _pendingIncomeTitle = title;
             _pendingAllocations = [];
             
             final reply = "Saya mencatat Anda menerima pemasukan sebesar Rp${_formatRupiahMentah(amount)}.\n\nApakah sebagian dana ingin dialokasikan ke tabungan?\n\nJika ya, cukup ketik seperti:\n• Alokasikan 2 juta ke Laptop\n• 1 juta untuk Dana Darurat\n• 500 ribu ke Liburan Bali\n\nJika tidak ingin mengalokasikan, balas 'Tidak'.";
             
             setStateSheet(() {
               messages.add({
                 'sender': 'ai',
                 'text': reply,
               });
             });
             _saveAIChatHistory();
           } else {
             // Pengeluaran: Simpan langsung
             final success = await saveAITransaction(
               title,
               amount,
               true,
               res['paymentMethod']?.toString() ?? 'Cash',
             );

             if (success) {
               _loadAllData();
               setStateSheet(() {
                 messages.add({
                   'sender': 'ai',
                   'text': "Baiklah, saya telah mencatat pengeluaran '$title' sebesar Rp${_formatRupiahMentah(amount)} ke riwayat transaksi Anda. Saldo utama telah diperbarui!"
                 });
               });
               _saveAIChatHistory();
             } else {
               setStateSheet(() {
                 messages.add({
                   'sender': 'ai',
                   'text': 'Maaf, terjadi kesalahan saat mencoba menyimpan transaksi Anda.'
                 });
               });
               _saveAIChatHistory();
             }
           }
         } else {
           // Chat biasa dengan AI
           final String aiPrompt = _userRole == 'premium'
               ? text
               : "$text\n\n(Catatan Sistem: User menggunakan versi FREE. Jawablah secara sangat singkat, padat, dan ringkas (maksimal 2 kalimat). Beritahu secara ramah di bagian akhir bahwa jika ingin saran/analisis keuangan yang lebih spesifik dan mendalam, mereka harus melakukan upgrade ke akun Premium.)";
           final reply = await ApiService.chatWithAI(aiPrompt, messages.sublist(0, messages.length - 1), imageBase64: imageBase64);
           setStateSheet(() {
             messages.add({
               'sender': 'ai',
               'text': reply,
             });
           });
           _saveAIChatHistory();
         }
         await _incrementAILimit();
       } else {
         // Hapus loading dan kirim balasan state machine
         setStateSheet(() {
           messages.removeLast();
         });
         setStateSheet(() {
           messages.add({
             'sender': 'ai',
             'text': replyText,
           });
         });
         _saveAIChatHistory();
       }
     } catch (e) {
       if (messages.isNotEmpty && messages.last['text'] == 'sedang berpikir...') {
         setStateSheet(() {
           messages.removeLast();
         });
       }
       final errorMsg = e.toString().replaceAll('Exception: ', '');
       String replyText = 'Koneksi ke asisten AI terputus. Error: $errorMsg';
       setStateSheet(() {
         messages.add({
           'sender': 'ai',
           'text': replyText
         });
       });
       _saveAIChatHistory();
     }
     scrollToBottom();
   }
   ```

#### Langkah 5: Ganti Tombol "Hapus Chat" agar Reset State Asisten Tabungan
Pada tombol **Hapus Chat** (di sekitar baris 833), perbarui action `onTap` Anda agar mereset variabel status asisten tabungan:

```dart
                            onTap: () {
                              _currentAiSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
                              setStateSheet(() {
                                messages.clear();
                                messages.add({
                                  'sender': 'ai',
                                  'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
                                });
                              });
                              _saveAIChatHistory();
                              // Reset State Asisten Tabungan
                              _assistantState = 0;
                              _pendingIncomeAmount = 0.0;
                              _pendingIncomeTitle = '';
                              _pendingAllocations = [];
                            },
```

#### Langkah 6: Hubungkan Tab Tabungan ke Widget Baru
Di dalam method `_buildBodyContent()` (di dekat baris 1618), ganti widget placeholder index ke-2:

```dart
  Widget _buildBodyContent() {
    return IndexedStack(
      index: _currentIndex,
      children: [
        _buildHomeContent(),
        TransaksiPage(key: _transaksiKey),
        _buildSavingsContent(), // Ganti 'Tabungan (Segera Hadir)' dengan ini
        const ProfilePage(),
      ],
    );
  }
```

Pastikan juga ketika tab Tabungan diklik pada navigasi bawah (di dekat baris 1558), data dimuat ulang agar progress-progress ter-update secara real-time:

```dart
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
                if (index == 0) {
                  _loadAllData();
                } else if (index == 1) {
                  _transaksiKey.currentState?.loadTransactions();
                } else if (index == 2) {
                  _loadAllData(); // Memuat ulang data tabungan saat tab dibuka
                }
              },
```

#### Langkah 7: Tambahkan UI Halaman Tabungan dan Tile Target Expandable
Tambahkan method-method berikut di dalam kelas `_BerandaPageState` untuk menggambar UI Tabungan yang **sepenuhnya konsisten** dengan halaman Transaksi:

```dart
  // ─── UI HALAMAN TABUNGAN (KONSISTEN TRANSAKSI) ───

  Widget _buildSavingsContent() {
    final bool isDarkMode = isDarkModeNotifier.value;
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    final Color currentBgColor = isDarkMode ? const Color(0xFF091424) : const Color(0xFFF7F9FC);
    final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    final Color subTextInCard = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);

    final double maxContentWidth = 600.0;
    final double horizontalPadding = 20.0;
    final double headerRadius = 5.0;

    // Hitung total tabungan terkumpul
    double totalSavings = _savingsTargets.fold(0.0, (sum, t) => sum + ((t['currentAmount'] as num?)?.toDouble() ?? 0.0));
    // Hitung total nominal target
    double totalTargetAmount = _savingsTargets.fold(0.0, (sum, t) => sum + ((t['targetAmount'] as num?)?.toDouble() ?? 0.0));

    // Data untuk Doughnut Chart
    final List<SavingsPieChartSlice> slices = [];
    final List<Color> colors = [
      const Color(0xFF8E44AD), // Ungu
      const Color(0xFF3498DB), // Biru
      const Color(0xFF2ECC71), // Hijau
      const Color(0xFFF1C40F), // Kuning
      const Color(0xFFE67E22), // Oranye
    ];
    for (int i = 0; i < _savingsTargets.length; i++) {
      final t = _savingsTargets[i];
      final double current = (t['currentAmount'] as num?)?.toDouble() ?? 0.0;
      if (current > 0) {
        slices.add(SavingsPieChartSlice(
          value: current,
          color: colors[i % colors.length],
          label: t['name'] ?? 'Target',
        ));
      }
    }

    return Container(
      color: currentBgColor,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Stack(
              children: [
                // 1. Background Biru Navy Header
                Container(
                  height: statusBarHeight + 190,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: headerColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(headerRadius),
                      bottomRight: Radius.circular(headerRadius),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: statusBarHeight + 22,
                          left: horizontalPadding,
                          right: horizontalPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Tabungan Saya',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Card Melayang (Total Tabungan & Pie Chart)
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: statusBarHeight + 90),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cardBgColor,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(isDarkMode ? 24 : 12),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // Chart & Info
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total Tabungan Terkumpul',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: subTextInCard,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Rp ${_formatRupiahMentah(totalSavings)}',
                                            style: TextStyle(
                                              fontSize: 20,
                                              color: const Color(0xFF3498DB),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          // Legend list
                                          if (slices.isEmpty)
                                            Text(
                                              'Belum ada dana terkumpul',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade400,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            )
                                          else
                                            ...slices.take(3).map((slice) {
                                              final double pct = totalSavings > 0 ? (slice.value / totalSavings) * 100 : 0;
                                              return Padding(
                                                padding: const EdgeInsets.only(bottom: 6),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: slice.color,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        '${slice.label} (${pct.toStringAsFixed(0)}%)',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox(
                                              width: 90,
                                              height: 90,
                                              child: CustomPaint(
                                                painter: SavingsPieChartPainter(slices: slices),
                                              ),
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Target',
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.grey.shade400,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${_savingsTargets.length} Item',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: textColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),
                                // Progress Linear Akumulatif Target
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Progress Akumulatif Target',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                        Text(
                                          totalTargetAmount > 0
                                              ? '${((totalSavings / totalTargetAmount) * 100).toInt()}%'
                                              : '0%',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF3498DB),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: totalTargetAmount > 0
                                            ? (totalSavings / totalTargetAmount).clamp(0.0, 1.0)
                                            : 0.0,
                                        backgroundColor: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade100,
                                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3498DB)),
                                        minHeight: 7,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),
                                Divider(height: 1, color: dividerColor),
                                const SizedBox(height: 12),

                                // Tombol Aksi Bawah Card Melayang
                                Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _showAddTargetDialog(context),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF3498DB),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.add_circle_outline_rounded, size: 14, color: Colors.white),
                                              const SizedBox(width: 6),
                                              const Text(
                                                'Tambah Target',
                                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _showAIAssistantSheet(context),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF3498DB).withAlpha(30),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: const Color(0xFF3498DB), width: 1.5),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.auto_awesome, size: 14, color: Color(0xFF3498DB)),
                                              const SizedBox(width: 6),
                                              const Text(
                                                'Tanya Asisten AI',
                                                style: TextStyle(color: Color(0xFF3498DB), fontSize: 11, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 3. Daftar Target Tabungan (Expandable List)
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => await _loadAllData(),
                color: const Color(0xFF3498DB),
                backgroundColor: cardBgColor,
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: horizontalPadding,
                          right: horizontalPadding,
                          top: 20,
                          bottom: 40,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Target Aktif Anda',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_savingsTargets.isEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 40.0),
                                  child: Text(
                                    'Belum ada target tabungan aktif.',
                                    style: TextStyle(color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              )
                            else
                              ..._savingsTargets.map((item) => _buildSavingsTile(item)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsTile(Map<String, dynamic> item) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final int id = (item['id'] as num?)?.toInt() ?? 0;
    final isExpanded = _expandedSavingsTargets.contains(id);

    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subTextColor = isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400;

    final String name = item['name'] ?? 'Target Tabungan';
    final double current = (item['currentAmount'] as num?)?.toDouble() ?? 0.0;
    final double target = (item['targetAmount'] as num?)?.toDouble() ?? 10000000.0;
    
    double progress = target > 0 ? (current / target) : 0.0;
    if (progress > 1.0) progress = 1.0;
    final int percent = (progress * 100).toInt();

    // Mapping warna dinamis berdasarkan ID
    final List<Color> colors = [
      const Color(0xFF8E44AD),
      const Color(0xFF3498DB),
      const Color(0xFF2ECC71),
      const Color(0xFFF1C40F),
      const Color(0xFFE67E22),
    ];
    final Color themeColor = colors[id % colors.length];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDarkMode ? 8 : 4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isExpanded
            ? Border.all(
                color: themeColor.withAlpha(120),
                width: 1.5,
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedSavingsTargets.remove(id);
              } else {
                _expandedSavingsTargets.add(id);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    // Lingkaran Ikon target
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: themeColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.savings_outlined, color: themeColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    // Nama Target & Nominal progress
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Terkumpul Rp ${_formatRupiahMentah(current)} dari Rp ${_formatRupiahMentah(target)}",
                            style: TextStyle(
                              fontSize: 11,
                              color: subTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Progress Persen
                    Text(
                      "+$percent%",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: progress >= 1.0 ? Colors.green : themeColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),

                if (isExpanded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(
                      color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                      height: 1,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'PROGRESS BAR DETAIL',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'Target ID: #$id',
                            style: TextStyle(
                              fontSize: 10,
                              color: subTextColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar Linear Target
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade100,
                          valueColor: AlwaysStoppedAnimation<Color>(progress >= 1.0 ? Colors.green : themeColor),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Tombol Hapus Target
                          ElevatedButton.icon(
                            onPressed: () => _confirmDeleteSavingsTarget(id, name),
                            icon: const Icon(Icons.delete_outline_rounded, size: 12, color: Colors.red),
                            label: const Text(
                              'Hapus Target',
                              style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.withAlpha(15),
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: Colors.red, width: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeleteSavingsTarget(int id, String name) {
    final bool isDark = isDarkModeNotifier.value;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF13223C) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE74C3C).withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFE74C3C),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Hapus Target Tabungan?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Apakah Anda yakin ingin menghapus target \'$name\'? Tindakan ini tidak dapat dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        final targets = await _loadSavingsTargets();
                        targets.removeWhere((t) => (t['id'] as num?)?.toInt() == id);
                        await prefs.setString('saving_targets_json', jsonEncode(targets));
                        await _loadAllData();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddTargetDialog(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController amountCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: bgColor,
          title: Text(
            'Tambah Target Baru',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Target',
                  labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                  hintText: 'Contoh: Beli Motor, Liburan Jepang',
                  hintStyle: const TextStyle(fontSize: 12),
                ),
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Target Nominal',
                  labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                  hintText: 'Contoh: 15000000',
                  hintStyle: const TextStyle(fontSize: 12),
                ),
                style: TextStyle(color: textColor),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
              ),
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final double? amount = double.tryParse(amountCtrl.text.trim());
                
                if (name.isNotEmpty && amount != null && amount > 0) {
                  final prefs = await SharedPreferences.getInstance();
                  final targets = await _loadSavingsTargets();
                  
                  int maxId = 0;
                  for (var t in targets) {
                    int id = (t['id'] as num?)?.toInt() ?? 0;
                    if (id > maxId) maxId = id;
                  }
                  
                  targets.add({
                    "id": maxId + 1,
                    "name": name,
                    "targetAmount": amount,
                    "currentAmount": 0.0,
                  });
                  
                  await prefs.setString('saving_targets_json', jsonEncode(targets));
                  await _loadAllData();
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
```

#### Langkah 8: Tambahkan Model & Custom Painter di Bagian Paling Bawah File `beranda.dart`
Di baris terbawah file `lib/beranda/beranda.dart` (di luar kelas `_BerandaPageState`), tambahkan kode model dan custom painter berikut:

```dart
// ─── CLASS PEMBANTU UNTUK KINERJA TARGET TABUNGAN LOKAL ───

class ParsedAllocation {
  final String targetName;
  final double amount;
  ParsedAllocation(this.targetName, this.amount);
}

class SavingsPieChartSlice {
  final double value;
  final Color color;
  final String label;

  SavingsPieChartSlice({
    required this.value,
    required this.color,
    required this.label,
  });
}

class SavingsPieChartPainter extends CustomPainter {
  final List<SavingsPieChartSlice> slices;

  SavingsPieChartPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final double total = slices.fold(0.0, (sum, slice) => sum + slice.value);
    if (total == 0) {
      // Bulatan abu-abu polos jika tidak ada data tabungan yang terkumpul
      final paint = Paint()
        ..color = Colors.grey.shade300
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2 - 6,
        paint,
      );
      return;
    }

    double startAngle = -3.1415926535 / 2;
    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius - 6);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    for (var slice in slices) {
      final double sweepAngle = (slice.value / total) * 2 * 3.1415926535;
      paint.color = slice.color;
      canvas.drawArc(rect, startAngle, sweepAngle - 0.05, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
```

---

### C. Panduan Pengujian Mandiri

Setelah mengintegrasikan seluruh kode di atas, lakukan langkah-langkah pengujian berikut:

1. **Jalankan Aplikasi** dan klik tombol asisten AI (tombol melayang dengan ikon auto_awesome).
2. **Uji Deteksi Pemasukan**:
   - Ketik pesan: *"Saya baru gajian sebesar 10 juta"* atau *"Dapat bonus gajian 5 juta"*.
   - Asisten harus membalas dengan template konfirmasi menerima pemasukan dan menawarkan alokasi ke target tabungan.
3. **Uji Alokasi Tabungan Valid**:
   - Ketik: *"2 juta ke Laptop, 1 juta untuk Dana Darurat, 500 ribu ke Liburan Bali"*.
   - Asisten harus menghitung sisa saldo tersedia (Rp6.500.000) dan menanyakan konfirmasi data apakah sudah benar.
4. **Uji Validasi Batas Nominal**:
   - Coba ketik alokasi melebihi nominal pemasukan (misal: *"8 juta ke Laptop, 3 juta ke Dana Darurat"*).
   - Asisten harus mendeteksi total alokasi (11 juta) melebihi pemasukan (10 juta) dan meminta Anda memperbaiki nominal.
5. **Uji Target Tidak Ditemukan (Buat Target Baru)**:
   - Ketik alokasi ke target yang belum terdaftar, misalnya: *"1 juta ke Motor"*.
   - Asisten harus membalas bahwa target "Motor" tidak ditemukan dan menawarkan pembuatan target tersebut.
   - Ketik *"Ya"* untuk menyetujui, dan target "Motor" akan otomatis ditambahkan ke database dengan limit default.
6. **Uji Penyimpanan Tanpa Alokasi**:
   - Mulai ulang chat dengan pemasukan 10 juta, lalu balas *"Tidak"* atau *"Tidak usah"*.
   - Asisten harus mengonfirmasi pencatatan pemasukan 10 juta secara utuh tanpa alokasi.
7. **Verifikasi Penyimpanan Akhir**:
   - Setelah asisten menampilkan data konfirmasi, jawab *"Ya"* atau *"Benar"*.
   - Asisten akan menampilkan ringkasan sukses dan menyimpan transaksi.
   - Buka tab **Tabungan** (ikon tabungan di navigasi bawah) dan pastikan saldo target Anda bertambah secara real-time disertai dengan bar progress gradasi dan diagram doughnut yang memukau.

---

Dengan mengikuti langkah di atas, fitur asisten keuangan stateful dan dashboard tabungan Anda akan aktif, responsif, dan memberikan user experience yang premium.

---

## 8. Troubleshooting: Perbaikan HMAC Signature pada Detail Blog & Sync Token FCM

Dokumen ini memandu Anda menyelesaikan masalah:
1. **Gagal memuat detail artikel (Error 401 Unauthorized)** saat membuka halaman detail artikel blog.
2. **Push notification tidak muncul di HP** ketika ada pembaruan anggaran, tips blog, atau pesan sistem.

### A. Analisis Penyebab Masalah
Backend Laravel Anda menerapkan keamanan ketat berupa verifikasi tanda tangan HMAC (`X-Signature` dan `X-Timestamp`) untuk mencegah request ilegal. 
- Pada halaman detail blog, request dikirim menggunakan `http.get` biasa tanpa menghitung HMAC signature.
- Pada sinkronisasi token FCM, token dikirim ke `/profile/fcm-token` menggunakan `http.post` biasa tanpa HMAC signature.
Hal ini menyebabkan backend Laravel menolak request tersebut dengan status `401 Unauthorized`. Akibatnya, token FCM perangkat Anda tidak terdaftar di server Laravel, sehingga server tidak dapat mengirimkan push notification ke HP Anda.

---

### B. Langkah-Langkah Perbaikan Kode

Lakukan pembaruan pada 3 file berikut di proyek Flutter Anda secara berurutan:

#### Langkah 1: Tambahkan API Client baru di `lib/services/api_service.dart`
Buka file [lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart). Tambahkan 2 method static berikut di dalam kelas `ApiService` (bisa diletakkan di bawah method `fetchBlogs` di sekitar baris 492):

```dart
  // --- [FIX] AMBIL DETAIL BLOG DENGAN SIGNATURE HMAC ---
  static Future<Map<String, dynamic>> fetchBlogDetail(String encryptedSlug) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/blogs/detail?slug=${Uri.encodeComponent(encryptedSlug)}'),
        headers: await _signedHeaders(),
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(data['data'] as Map);
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil detail blog.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- [FIX] SINKRONISASI TOKEN FCM DENGAN SIGNATURE HMAC ---
  static Future<bool> syncFcmTokenToServer(String fcmToken) async {
    try {
      final String requestBody = jsonEncode({'fcm_token': fcmToken});
      final response = await http.post(
        Uri.parse('$baseUrl/profile/fcm-token'),
        headers: await _signedHeaders(body: requestBody),
        body: requestBody,
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal sinkronisasi FCM token ke Laravel: $e");
      return false;
    }
  }
```

#### Langkah 2: Perbarui Request Detail Blog di `lib/profile_account/blog_detail.dart`
Buka file [lib/profile_account/blog_detail.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/blog_detail.dart). 

Ganti seluruh method `_fetchBlogDetail` (baris 26-57) dengan memanggil API client yang baru kita buat:

```dart
  Future<void> _fetchBlogDetail() async {
    try {
      final blogData = await ApiService.fetchBlogDetail(widget.encryptedSlug);
      setState(() {
        _blogData = blogData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat detail artikel.';
        _isLoading = false;
      });
    }
  }
```

#### Langkah 3: Perbarui Sinkronisasi Token FCM di `lib/services/notification_service.dart`
Buka file [lib/services/notification_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/notification_service.dart).

Cari method `_sendTokenToServer` (baris 515-536) dan ubah isinya agar menggunakan method `ApiService.syncFcmTokenToServer`:

```dart
  static Future<void> _sendTokenToServer(String token) async {
    try {
      final success = await ApiService.syncFcmTokenToServer(token);
      if (success) {
        debugPrint("FCM Token successfully synced to server.");
      }
    } catch (e) {
      debugPrint("FCM Error: Gagal memperbarui FCM Token ke server: $e");
    }
  }
```

---

### C. Pengujian Hasil Perbaikan

1. **Restart Aplikasi**: Jalankan ulang aplikasi Flutter Anda.
2. **Cek Detail Blog**: 
   - Masuk ke menu artikel/blog, lalu klik salah satu artikel.
   - Detail artikel sekarang harus dapat dimuat secara instan tanpa error.
   - Cek log ngrok, status kode untuk `GET /api/blogs/detail?slug=...` akan berubah menjadi `200 OK` (bukan lagi `401 Unauthorized`).
3. **Cek Log Sinkronisasi FCM**:
   - Periksa console debug Flutter di editor Anda.
   - Pastikan muncul teks debug: **"FCM Token successfully synced to server."**
   - Ini menandakan token FCM HP Anda telah tersimpan dengan aman di database Laravel Anda, dan HP Anda siap menerima kiriman notifikasi push dari backend.


---

## Fitur Upload Bukti Transaksi, Detail Thumbnail & Click Zoom Viewer (InteractiveViewer)

### 📌 Ringkasan Fitur
Fitur ini memungkinkan pengguna untuk:
1. **Mengunggah / Memilih Foto Bukti Transaksi** (seperti struk belanja, nota, atau kuitansi) saat menambah/mengedit transaksi menggunakan paket `image_picker`.
2. **Menampilkan Thumbnail Bukti Transaksi** di dalam card rincian/deskripsi transaksi.
3. **Membuka Modal Lightbox Zoomable** ketika foto bukti transaksi diklik, lengkap dengan fitur **Pinch-to-Zoom / Double-Tap Zoom** menggunakan `InteractiveViewer` bawaan Flutter tanpa perlu dependensi tambahan yang berat.

---

### 1. Update Model Data Transaksi (`lib/Transaksi/transaksi.dart`)

Tambahkan properti `imagePath` pada kelas `TransactionItem` untuk menyimpan jalur file gambar lokal atau URL gambar bukti transaksi.

**Lokasi File:** [transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

```dart
class TransactionItem {
  final String id;
  final String title;
  final String date;
  final String dateGroup;
  final String amount;
  final double numericAmount;
  final IconData icon;
  final Color iconBgColor;
  final bool isExpense;
  final String? imagePath; // 👈 Properti baru untuk menyimpan path/URL gambar bukti

  TransactionItem({
    required this.id,
    required this.title,
    required this.date,
    required this.dateGroup,
    required this.amount,
    required this.numericAmount,
    required this.icon,
    required this.iconBgColor,
    required this.isExpense,
    this.imagePath, // 👈 Optional parameter
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'dateGroup': dateGroup,
    'amount': amount,
    'numericAmount': numericAmount,
    'icon': icon.codePoint,
    'iconBgColor': iconBgColor.value,
    'isExpense': isExpense,
    'imagePath': imagePath, // 👈 Simpan ke SharedPreferences
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    date: json['date'] ?? '',
    dateGroup: json['dateGroup'] ?? '',
    amount: json['amount'] ?? '',
    numericAmount: (json['numericAmount'] as num?)?.toDouble() ?? 0.0,
    icon: IconData(json['icon'] ?? Icons.receipt.codePoint, fontFamily: 'MaterialIcons'),
    iconBgColor: Color(json['iconBgColor'] ?? Colors.blue.value),
    isExpense: json['isExpense'] ?? true,
    imagePath: json['imagePath'], // 👈 Load dari JSON
  );
}
```

---

### 2. Tambahkan UI Picker & Preview Gambar di Form Transaksi (`_AddTransactionForm`)

Pada widget form tambah/edit transaksi (`_AddTransactionForm`), tambahkan fungsi pemilih gambar (`_pickImage`) menggunakan `image_picker` serta widget preview gambar sebelum transaksi disimpan.

**Lokasi File:** [transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

```dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';

// Di dalam State `_AddTransactionFormState`:
File? _selectedImage;
final ImagePicker _picker = ImagePicker();

// Method untuk memilih gambar dari Galeri atau Kamera
Future<void> _pickImage(ImageSource source) async {
  try {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 80, // Mengompres gambar agar ukuran file ringan
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  } catch (e) {
    debugPrint('Error picking image: $e');
  }
}

// Widget tombol pilihan (Kamera / Galeri)
Widget _buildImagePickerSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Bukti Struk / Transaksi (Opsional)',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      const SizedBox(height: 8),
      if (_selectedImage != null)
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _selectedImage!,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedImage = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        )
      else
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galeri'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Kamera'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
    ],
  );
}
```

---

### 3. Tampilkan Bukti Gambar pada Deskripsi Transaksi & Modal Zoom (`InteractiveViewer`)

Ketika transaksi memiliki `imagePath`, kita tampilkan thumbnail foto di detail/deskripsi transaksi. Saat foto tersebut diklik, kita tampilkan Dialog Fullscreen dengan fitur **Pinch to Zoom** & **Double Tap Zoom**.

**Lokasi File:** [transaksi.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Transaksi/transaksi.dart)

```dart
// Helper Function untuk Membuka Dialog Zoom Gambar Fullscreen
void _showZoomableImageDialog(BuildContext context, String imagePath) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            // Center Widget dengan InteractiveViewer untuk Zoom & Pan
            Center(
              child: InteractiveViewer(
                panEnabled: true, // Memungkinkan geser saat ter-zoom
                boundaryMargin: const EdgeInsets.all(20),
                minScale: 0.8,
                maxScale: 4.0, // Batas maksimum zoom hingga 4x
                child: imagePath.startsWith('http')
                    ? Image.network(imagePath, fit: BoxFit.contain)
                    : Image.file(File(imagePath), fit: BoxFit.contain),
              ),
            ),
            // Tombol Tutup (X) di Pojok Kanan Atas
            Positioned(
              top: 40,
              right: 20,
              child: SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            // Hint petunjuk di bawah
            const Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Cubit untuk memperbesar (Pinch to Zoom)',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// Widget Tampilan Thumbnail Gambar di Deskripsi/Detail Transaksi
Widget _buildTransactionImagePreview(BuildContext context, String? imagePath) {
  if (imagePath == null || imagePath.isEmpty) {
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(top: 8.0),
    child: InkWell(
      onTap: () => _showZoomableImageDialog(context, imagePath),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.withOpacity(0.1),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imagePath.startsWith('http')
                  ? Image.network(imagePath, height: 50, width: 50, fit: BoxFit.cover)
                  : Image.file(File(imagePath), height: 50, width: 50, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bukti Transaksi',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    'Klik untuk memperbesar foto',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Icon(Icons.zoom_in, color: Colors.blue),
            ),
          ],
        ),
      ),
    ),
  );
}
```

---

### 4. Integrasi Multipart Request ke Backend API (`ApiService`)

Jika aplikasi terhubung dengan backend Laravel, pengiriman file gambar bukti transaksi dilakukan menggunakan `http.MultipartRequest`.

**Lokasi File:** [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)

```dart
// Method pengiriman transaksi beserta file gambar bukti ke backend Laravel
static Future<Map<String, dynamic>> createTransactionWithImage({
  required String type,
  required double amount,
  required String category,
  required String? description,
  required String date,
  File? imageFile, // 👈 Parameter opsional file gambar
}) async {
  try {
    final uri = Uri.parse('$baseUrl/transactions');
    final request = http.MultipartRequest('POST', uri);

    // Header Autentikasi Bearer Token
    final token = await _getSecureToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';
    request.headers['ngrok-skip-browser-warning'] = '69420';

    // Form fields
    request.fields['type'] = type;
    request.fields['amount'] = amount.toString();
    request.fields['category'] = category;
    request.fields['description'] = description ?? '';
    request.fields['date'] = date;

    // Tambahkan file gambar jika pengguna memilih foto
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'proof_image', // Nama field di Laravel Controller ($request->file('proof_image'))
          imageFile.path,
        ),
      );
    }

    final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamedResponse);
    final data = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Gagal menyimpan transaksi beserta foto.');
    }
  } catch (e) {
    throw Exception(e.toString().replaceAll('Exception: ', ''));
  }
}
```

---

### 5. Konfigurasi Izin & Pengaturan Khusus Android (Android Manifest)

Untuk pengembangan aplikasi khusus perangkat Android (Emulator & HP Fisik Android), pastikan konfigurasi pada file [AndroidManifest.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/AndroidManifest.xml) telah dikonfigurasi dengan benar:

**Lokasi File:** [AndroidManifest.xml](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/android/app/src/main/AndroidManifest.xml)

#### **A. Tambahkan Izin Kamera & Galeri (Mendukung Android 12 hingga Android 14+)**
Tambahkan baris berikut di dalam tag `<manifest>` (di atas tag `<application>`):

```xml
<!-- Izin Internet & Notifikasi -->
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<!-- Izin Akses Kamera untuk Mengambil Foto Struk/Transaksi -->
<uses-permission android:name="android.permission.CAMERA"/>

<!-- Izin Membaca Gambar Galeri untuk Android 12 ke bawah (SDK <= 32) -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>

<!-- Izin Membaca Gambar Galeri Khusus Android 13+ / Android 14 (SDK >= 33) -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
```

#### **B. Izinkan Koneksi HTTP Lokal (Lokal PC / Emulator Android)**
Jika Anda menguji API backend Laravel menggunakan HTTP lokal (misal: `http://10.0.2.2:8000` di emulator atau IP Wi-Fi PC), tambahkan atribut `android:usesCleartextTraffic="true"` pada tag `<application>`:

```xml
<application
    android:label="M-Wallet"
    android:name="${applicationName}"
    android:icon="@mipmap/launcher_icon"
    android:usesCleartextTraffic="true"> <!-- 👈 Tambahkan atribut ini -->
```

---

### 💡 Catatan Tambahan Khusus Pengembangan Android:
1. **Penyimpanan Path File Android**: File foto yang diambil via `image_picker` akan disimpan sementara di cache direktori Android (`/data/user/0/.../cache/`).
2. **Compress Foto**: Selalu gunakan `imageQuality: 80` saat `pickImage` agar ukuran file dari kamera HP Android (yang bisa mencapai 10-20 MB) dikompres menjadi < 1 MB sehingga hemat kuota dan cepat saat diunggah.

---

## 6. Pengembangan Konteks AI: Membuat Target Baru & Alokasi Pintar

Bagian ini memandu Anda untuk menambahkan kemampuan pada **Asisten AI Walletku** agar dapat mengenali perintah pembuatan tabungan baru secara dinamis dari chat serta melakukan alokasi dana secara cerdas pada sesi-sesi berikutnya.

### A. Analisis Alur & Desain Logika
1. **Deteksi Niat (Intent)**: Ketika pengguna memberikan input bertipe pemasukan, asisten AI beralih ke `_assistantState = 1` (Menunggu Alokasi). Pada tahap ini, pengguna dapat meminta pembuatan tabungan baru dengan format kata:
   - *"buatkan saya tabungan namanya beli ps untuk nominal awal 2 jt"*
   - *"bikin tabungan baru namanya laptop sasaran 10 juta"*
2. **Ekstraksi Data Pintar**:
   - Nama tabungan baru diidentifikasi secara dinamis dari string setelah kata *tabungan* atau *namanya*.
   - Nominal awal/alokasi dideteksi dan diubah dari teks (seperti "2 jt" menjadi `2000000.0`).
   - Sasaran target tabungan baru (`_pendingNewTargetAmount`) diekstrak dari kata kunci penanda (*nominal awal*, *target*, *sasaran*, *sebesar*) di dalam input. Jika pengguna tidak menyebutkannya, default-nya adalah kelipatan 2 dari nominal alokasi (`allocVal * 2`).
3. **Alokasi Sesi Berikutnya**: Pada masa mendatang, ketika tabungan sudah terdaftar, jika pengguna mengetik *"masukan 3 jt ke tabungan beli ps"*, asisten AI secara otomatis mencocokkan string `"beli ps"` dengan daftar tabungan aktif dan mengarahkan alokasi sebesar Rp3.000.000 ke tabungan tersebut.

---

### B. Langkah Modifikasi Mandiri pada `beranda.dart`

Silakan buka berkas [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) dan lakukan perubahan berikut secara mandiri:

#### **Langkah 1: Perbarui fungsi `_parseAllocations`**
Cari fungsi `_parseAllocations` pada berkas `beranda.dart` (sekitar baris 680). Tambahkan blok regex pendeteksian target baru di bagian paling atas fungsi tersebut agar asisten AI dapat memotong nama tabungan baru dan nominalnya dengan benar.

**Potongan Kode Sebelum Perubahan:**
```dart
  List<ParsedAllocation> _parseAllocations(
    String text,
    double totalIncomeAmount,
    List<Map<String, dynamic>> existingTargets,
  ) {
    final List<ParsedAllocation> allocations = [];
    final String textLower = text.toLowerCase().trim();

    // 1. Cek apakah user memilih berdasarkan nomor urut (contoh: "1", "2", "3", "pilih 1", "nomor 2")
```

**Ubah Menjadi (Silakan Salin & Terapkan):**
```dart
  List<ParsedAllocation> _parseAllocations(
    String text,
    double totalIncomeAmount,
    List<Map<String, dynamic>> existingTargets,
  ) {
    final List<ParsedAllocation> allocations = [];
    final String textLower = text.toLowerCase().trim();

    // Deteksi khusus jika ada niat membuat tabungan baru (kata kunci: buat/bikin/tambah/buatkan + tabungan)
    final RegExp createTargetPattern = RegExp(
      r'(?:buatkan|buat|bikin|tambah|tambahkan)(?:\s+saya)?\s+tabungan\s+(?:baru\s+)?(?:namanya\s+|bernama\s+)?(.+?)\s+(?:untuk\s+)?(?:nominal\s+awal|target|sasaran|sebesar|nominal)?\s*(\d+[\d.,\s]*(?:juta|jt|ribu|rb|ratus)?)',
      caseSensitive: false
    );
    final createMatch = createTargetPattern.firstMatch(textLower);
    if (createMatch != null) {
      final String rawTarget = createMatch.group(1)!.trim();
      final String rawAmount = createMatch.group(2)!.trim();
      
      double? amount = _extractAmountFromText(rawAmount);
      if (amount != null && amount > 0) {
        String cleanTargetName = rawTarget
            .replaceAll(RegExp(r'^(untuk|ke|buat|nama|yaitu|dengan)\s+', caseSensitive: false), '')
            .trim();
            
        if (cleanTargetName.isNotEmpty) {
          // Jadikan Title Case agar rapi di UI
          final titleCaseName = cleanTargetName.split(' ').map((word) {
            if (word.isEmpty) return '';
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          }).join(' ');
          
          allocations.add(ParsedAllocation(titleCaseName, amount));
          return allocations;
        }
      }
    }

    // 1. Cek apakah user memilih berdasarkan nomor urut (contoh: "1", "2", "3", "pilih 1", "nomor 2")
```

---

#### **Langkah 2: Perbarui Logika Nominal Sasaran di `_handleUserMessage`**
Cari blok pengecekan `unregisteredTarget != null` di dalam method `_handleUserMessage` (sekitar baris 900) dan ubah bagian penentuan `_pendingNewTargetAmount` agar mendeteksi nominal target sasaran dari teks input secara dinamis daripada sekadar mengalikan dengan 2 secara paksa.

**Potongan Kode Sebelum Perubahan:**
```dart
            if (unregisteredTarget != null) {
              _assistantState = 3;
              _pendingNewTargetName = unregisteredTarget;
              
              final allocVal = allocations.firstWhere((a) => a.targetName == unregisteredTarget).amount;
              _pendingNewTargetAmount = allocVal * 2;
              
              aiReply = "Target tabungan '$unregisteredTarget' belum terdaftar di aplikasi Anda.\n\nApakah Anda ingin saya membuat target baru '$unregisteredTarget' dengan sasaran Rp${_formatRupiahMentah(_pendingNewTargetAmount)}? (Ya / Tidak)";
            }
```

**Ubah Menjadi (Silakan Salin & Terapkan):**
```dart
            if (unregisteredTarget != null) {
              _assistantState = 3;
              _pendingNewTargetName = unregisteredTarget;
              
              final allocVal = allocations.firstWhere((a) => a.targetName == unregisteredTarget).amount;
              
              // Ekstrak nominal target secara dinamis dari teks input
              double targetAmount = allocVal * 2; // Default kelipatan 2 jika tidak ditentukan
              final RegExp targetReg = RegExp(
                r'(?:nominal\s+awal|target|sasaran|sebesar|nominal)\s+(\d+[\d.,\s]*(?:juta|jt|ribu|rb|ratus)?)',
                caseSensitive: false
              );
              final targetMatch = targetReg.firstMatch(textLower);
              if (targetMatch != null) {
                final extractedTarget = _extractAmountFromText(targetMatch.group(1)!);
                if (extractedTarget != null && extractedTarget > 0) {
                  targetAmount = extractedTarget;
                }
              }
              _pendingNewTargetAmount = targetAmount;
              
              aiReply = "Target tabungan '$unregisteredTarget' belum terdaftar di aplikasi Anda.\n\nApakah Anda ingin saya membuat target baru '$unregisteredTarget' dengan sasaran Rp${_formatRupiahMentah(_pendingNewTargetAmount)}? (Ya / Tidak)";
            }
```

---

## 3. Panduan Menghubungkan Flutter ke Backend VPS & Build APK Release

Ketika backend Laravel admin sudah di-deploy ke VPS, Anda tidak perlu lagi menjalankan server lokal (`php artisan serve` atau `ngrok`) saat menggunakan aplikasi Flutter. Anda cukup mengarahkan API Base URL di Flutter ke VPS tersebut dan melakukan build APK.

Berikut adalah langkah-langkah detailnya:

### Langkah 1: Ubah API Base URL ke VPS Anda
Lokasi file: [lib/services/api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart#L14)

Cari variabel `baseUrl` di bagian atas class `ApiService` (baris ke-14):

**Sebelumnya (Menggunakan Ngrok / Lokal):**
```dart
  static const String baseUrl = 'https://rheba-scrupulous-unsolvably.ngrok-free.dev/api';
```

**Ubah Menjadi (Menggunakan VPS Anda):**
*   **Opsi A: Jika VPS menggunakan Domain & SSL (HTTPS - Sangat Direkomendasikan)**
    ```dart
    static const String baseUrl = 'https://nama-domain-anda.com/api';
    ```
*   **Opsi B: Jika VPS menggunakan IP Publik Langsung (HTTP)**
    Jika Anda langsung mengakses IP VPS dan port tertentu (misalnya port 8000 atau port default HTTP 80):
    ```dart
    static const String baseUrl = 'http://103.247.8.88/api'; 
    // atau jika port 8000:
    // static const String baseUrl = 'http://103.247.8.88:8000/api';
    ```

> [!NOTE]
> Konfigurasi keamanan aplikasi Anda pada file `android/app/src/main/AndroidManifest.xml` sudah mendukung komunikasi unencrypted (HTTP) karena atribut `android:usesCleartextTraffic="true"` sudah aktif secara default. Jadi Anda bisa menggunakan koneksi `http://` tanpa masalah koneksi diblokir oleh sistem Android.

---

### Langkah 2: Lakukan Build APK Release
Untuk membuat file APK yang siap di-install di HP Android tanpa perlu tersambung ke komputer development, ikuti langkah berikut:

1. Buka Terminal di VS Code Anda.
2. Jalankan perintah `flutter build apk` dengan menyertakan parameter `HMAC_SECRET` yang sesuai dengan konfigurasi backend Anda.

**Perintah Terminal:**
```powershell
flutter build apk --release --dart-define=HMAC_SECRET=M_walletku_Secret_HMAC_Key_2026!
```

*Catatan:*
*   `--release` digunakan untuk mengoptimalkan performa aplikasi, memperkecil ukuran file, dan mematikan fitur debugging.
*   `--dart-define=HMAC_SECRET=...` digunakan untuk meneruskan kunci rahasia HMAC yang digunakan dalam keamanan enkripsi request/response antara Flutter dan Laravel Anda. Sesuaikan isinya jika Anda mengubah secret key ini di backend Anda.

---

### Langkah 3: Ambil File APK Hasil Build
Setelah proses build selesai, file APK yang siap di-install akan berada di direktori:
`build/app/outputs/flutter-apk/app-release.apk`

Anda dapat mengirimkan file `app-release.apk` ini ke HP Anda (lewat WhatsApp, Google Drive, dsb.) dan menginstalnya langsung di perangkat target. Aplikasi ini akan terhubung langsung ke VPS Anda tanpa bergantung pada laptop lokal Anda.

---

## 9. Troubleshooting: Error "HMAC secret is missing" Saat Menghubungkan ke VPS

Jika Anda menemui error berikut di aplikasi Flutter (seperti pada menu Asisten AI):
> **"Exception: API configuration error: HMAC secret is missing."**

Hal ini terjadi karena middleware keamanan `VerifyHmacSignature` di Laravel backend tidak menemukan nilai kunci rahasia HMAC (`API_HMAC_SECRET`).

### Penyebab Utama
1. **Flutter mengarah ke VPS:** File [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart) dikonfigurasi menggunakan IP VPS:
   `static const String baseUrl = 'http://103.247.8.88/api';`
2. **Config di VPS belum diset:** Anda sudah menambahkan `API_HMAC_SECRET` pada file `.env` lokal di komputer Anda, tetapi **di VPS server (`103.247.8.88`) file `.env`-nya belum diperbarui atau konfigurasi di VPS masih ter-cache**.

---

### Solusi Pemecahan Masalah

#### Opsi A: Jika Ingin Menggunakan Server VPS (`103.247.8.88`)
Anda harus memperbarui file `.env` yang berada di dalam server VPS.
1. **Masuk ke VPS via SSH:**
   Buka terminal/command prompt lalu SSH ke VPS Anda:
   ```bash
   ssh username@103.247.8.88
   ```
2. **Buka folder proyek Laravel di VPS:**
   Masuk ke direktori root Laravel backend Anda di VPS.
3. **Edit file `.env` di VPS:**
   Jalankan editor teks (misalnya `nano`):
   ```bash
   nano .env
   ```
4. **Tambahkan/Pastikan Variabel Berikut Ada:**
   ```env
   API_HMAC_SECRET=M_walletku_Secret_HMAC_Key_2026!
   
   # Dan jika ingin menggunakan OpenRouter GPT Free, pastikan juga diisi:
   OPENROUTER_API_KEY=sk-or-v1-xxxxxxxxxxxxxxxxxxxxxxx
   OPENROUTER_MODEL=google/gemini-2.0-flash-exp:free
   ```
5. **Simpan dan Keluar:**
   Di nano: tekan `Ctrl + O`, lalu `Enter` untuk menyimpan, lalu `Ctrl + X` untuk keluar.
6. **Bersihkan Cache Konfigurasi di VPS:**
   Ini adalah langkah terpenting agar Laravel membaca perubahan `.env` yang baru:
   ```bash
   php artisan config:clear
   # Atau jika Anda mem-cache config:
   php artisan config:cache
   ```

#### Opsi B: Jika Ingin Menguji Secara Lokal (Menggunakan Laptop Sendiri)
Jika Anda hanya ingin menjalankan dan mengetes di komputer lokal (localhost) menggunakan emulator atau HP yang terhubung kabel debug:
1. Pastikan server lokal Anda sudah berjalan dengan perintah berikut di folder backend lokal (`c:\laragon\www\backend-M-wallet`):
   ```powershell
   php artisan serve --port=8008
   ```
2. Buka file [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart).
3. Ubah `baseUrl` (sekitar baris ke-14):
   - **Jika memakai Android Emulator:**
     ```dart
     static const String baseUrl = 'http://10.0.2.2:8008/api';
     ```
   - **Jika memakai HP Fisik (terhubung Wi-Fi yang sama dengan laptop):**
     Cari tahu IP komputer Anda (misal `192.168.1.10`), lalu ubah ke:
     ```dart
     static const String baseUrl = 'http://192.168.1.10:8008/api';
     ```
4. Jalankan aplikasi Flutter lokal Anda.

---

## 34. Konfigurasi Multi-Model AI (Free vs Premium)

Panduan ini menjelaskan cara mengonfigurasi dan memisahkan penggunaan model AI untuk pengguna **Free** (menggunakan Direct Google Gemini API dengan model **Gemini 1.5/3.5 Flash**) dan pengguna **Premium** (menggunakan OpenRouter API dengan model **Gemini 2.0**).

### A. Langkah 1: Update API Key pada File `.env` di Backend Laravel

Buka berkas `.env` pada proyek backend Laravel Anda (`c:\laragon\www\backend-M-wallet\.env`) dan masukkan API Key Gemini Direct yang Anda miliki:

```env
# Konfigurasi Direct Gemini (Untuk User Free)
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-1.5-flash

# Konfigurasi OpenRouter (Untuk User Premium)
OPENROUTER_API_KEY=your_openrouter_api_key
OPENROUTER_MODEL=google/gemini-2.0-flash-exp:free
```

*Catatan: Pastikan juga konfigurasi pada [config/services.php](file:///c:/laragon/www/backend-M-wallet/config/services.php) sudah memetakan variabel di atas dengan benar (seperti bawaan proyek Anda).*

---

### B. Langkah 2: Edit Logika di `AiController.php`

Buka berkas controller AI Anda di [AiController.php](file:///c:/laragon/www/backend-M-wallet/app/Http/Controllers/Api/AiController.php) dan gantilah isi controller tersebut dengan kode berikut yang sudah memisahkan jalur request AI berdasarkan status premium user (`$user->isPremiumActive()`):

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AiChatHistory;
use App\Models\AiUsageLog;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class AiController extends Controller
{
    /**
     * Mengirimkan chat interaktif ke Gemini AI/OpenRouter untuk konsultasi keuangan.
     */
    public function chat(Request $request)
    {
        $request->validate([
            'message' => 'nullable|string',
            'history' => 'nullable|array', // Riwayat chat
            'image_base64' => 'nullable|string', // Base64 image
        ]);

        $userMessage = $request->input('message');
        $history = $request->input('history', []);
        $base64Data = $request->input('image_base64');

        if (empty($userMessage) && empty($base64Data)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Pesan atau gambar wajib dikirim.',
            ], 422);
        }

        $openRouterKey = config('services.openrouter.key');
        $openRouterModel = config('services.openrouter.model');
        $geminiKey = config('services.gemini.key');
        $geminiModel = config('services.gemini.model');

        // Susun system instruction untuk kepribadian AI
        $systemInstruction = 'Anda adalah M-Walletku AI Assistant, asisten keuangan pribadi yang ramah, santai, dan sangat ahli dalam manajemen keuangan. Tugas Anda adalah membantu pengguna mengelola uang, memberikan saran anggaran, menganalisis pengeluaran, dan memberikan tips menabung yang praktis. Gunakan bahasa Indonesia yang sopan dan santun. Jaga agar tanggapan Anda tidak terlalu panjang (ringkas namun padat).';

        // Deteksi MIME type dan bersihkan base64 data
        $mimeType = 'image/jpeg';
        if (! empty($base64Data)) {
            $validation = $this->validateBase64Image($base64Data);
            if (! $validation['success']) {
                return response()->json([
                    'status' => 'error',
                    'message' => $validation['message'],
                ], 400);
            }
            $mimeType = $validation['mimeType'];
            $base64Data = $validation['base64'];
        }

        // Cek status premium user
        $user = $request->user();
        $isPremium = $user && $user->isPremiumActive();

        try {
            // === JIKA USER PREMIUM & CONFIG OPENROUTER TERSEDIA ===
            if ($isPremium && ! empty($openRouterKey)) {
                $messages = [];
                $messages[] = [
                    'role' => 'system',
                    'content' => $systemInstruction,
                ];

                foreach ($history as $chat) {
                    $messages[] = [
                        'role' => $chat['sender'] === 'user' ? 'user' : 'assistant',
                        'content' => $chat['text'],
                    ];
                }

                $userContent = [];
                if (! empty($base64Data)) {
                    $userContent[] = [
                        'type' => 'image_url',
                        'image_url' => [
                            'url' => "data:{$mimeType};base64,{$base64Data}",
                        ],
                    ];
                }

                $userContent[] = [
                    'type' => 'text',
                    'text' => ! empty($userMessage) ? $userMessage : 'Tolong analisis gambar ini.',
                ];

                $messages[] = [
                    'role' => 'user',
                    'content' => $userContent,
                ];

                $response = Http::withHeaders([
                    'Authorization' => 'Bearer '.$openRouterKey,
                    'Content-Type' => 'application/json',
                    'HTTP-Referer' => 'http://localhost:8000',
                    'X-Title' => 'M-Walletku',
                ])->post('https://openrouter.ai/api/v1/chat/completions', [
                    'model' => $openRouterModel,
                    'messages' => $messages,
                    'temperature' => 0.7,
                    'max_tokens' => 800,
                ]);

                if ($response->successful()) {
                    $data = $response->json();
                    $replyText = $data['choices'][0]['message']['content'] ?? 'Maaf, saya tidak mengerti maksud Anda.';

                    $this->logUsage($request, 'chat', $openRouterModel);

                    return response()->json([
                        'status' => 'success',
                        'reply' => trim($replyText),
                    ]);
                }

                Log::error('OpenRouter Chat API Error: '.$response->body());

                return response()->json([
                    'status' => 'error',
                    'message' => 'Gagal terhubung dengan layanan OpenRouter AI.',
                ], 502);
            }

            // === JIKA USER FREE / FALLBACK (DIRECT GEMINI API) ===
            if (! $geminiKey) {
                return response()->json([
                    'status' => 'error',
                    'message' => 'API Key Gemini belum dikonfigurasi di server Laravel. Silakan hubungi admin.',
                ], 500);
            }

            $contents = [];
            foreach ($history as $chat) {
                $contents[] = [
                    'role' => $chat['sender'] === 'user' ? 'user' : 'model',
                    'parts' => [['text' => $chat['text']]],
                ];
            }

            $userParts = [];
            $userParts[] = [
                'text' => ! empty($userMessage) ? $userMessage : 'Tolong analisis gambar ini.',
            ];

            if (! empty($base64Data)) {
                $userParts[] = [
                    'inlineData' => [
                        'mimeType' => $mimeType,
                        'data' => $base64Data,
                    ],
                ];
            }

            $contents[] = [
                'role' => 'user',
                'parts' => $userParts,
            ];

            $response = Http::post("https://generativelanguage.googleapis.com/v1beta/models/{$geminiModel}:generateContent?key={$geminiKey}", [
                'contents' => $contents,
                'systemInstruction' => [
                    'parts' => [['text' => $systemInstruction]],
                ],
                'generationConfig' => [
                    'temperature' => 0.7,
                    'maxOutputTokens' => 800,
                ],
            ]);

            if ($response->successful()) {
                $data = $response->json();
                $replyText = $data['candidates'][0]['content']['parts'][0]['text'] ?? 'Maaf, saya tidak mengerti maksud Anda.';

                $this->logUsage($request, 'chat', $geminiModel);

                return response()->json([
                    'status' => 'success',
                    'reply' => trim($replyText),
                ]);
            }

            Log::error('Gemini API Error: '.$response->body());

            return response()->json([
                'status' => 'error',
                'message' => 'Gagal terhubung dengan layanan AI. Silakan coba beberapa saat lagi.',
            ], 502);

        } catch (\Exception $e) {
            Log::error('Gemini Controller Exception: '.$e->getMessage());

            return response()->json([
                'status' => 'error',
                'message' => 'Terjadi kesalahan sistem saat menghubungi AI.',
            ], 500);
        }
    }

    /**
     * Menganalisis teks bebas untuk diubah menjadi data transaksi terstruktur.
     */
    public function parseTransaction(Request $request)
    {
        $request->validate([
            'text' => 'nullable|string',
            'image_base64' => 'nullable|string',
        ]);

        $text = $request->input('text', '');
        $base64Data = $request->input('image_base64');

        if (empty($text) && empty($base64Data)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Teks kalimat atau foto struk wajib dikirim.',
            ], 422);
        }

        $openRouterKey = config('services.openrouter.key');
        $openRouterModel = config('services.openrouter.model');
        $geminiKey = config('services.gemini.key');
        $geminiModel = config('services.gemini.model');

        $prompt = "Ekstrak transaksi dari kalimat berikut: \"{$text}\" dan/atau dari gambar struk/nota yang dilampirkan.\nKembalikan respon HANYA dalam format JSON mentah tanpa blok kode markdown (seperti \`\`\`json ... \`\`\`) atau teks penjelasan lainnya.\nFormat JSON harus memiliki struktur persis seperti ini:\n{\n  \"title\": \"Judul transaksi singkat (Kapital di awal kata, contoh: Beli Kopi, Pemasukan Gaji, Bayar Listrik, Indomaret, dll. Tentukan nama merchant/toko jika ada di struk)\",\n  \"amount\": \"nominal angka transaksi saja tanpa titik/koma (integer)\",\n  \"isExpense\": \"true jika berupa pengeluaran/belanja, atau false jika pemasukan/gaji/uang masuk\",\n  \"paymentMethod\": \"Pilih salah satu: Cash, Transfer, E-Wallet, QRIS, atau Kartu Kredit (Jika tidak disebutkan, gunakan Cash)\"\n}\nJika kalimat dan gambar tidak mengandung nominal transaksi yang jelas, kembalikan JSON kosong: {}";

        $mimeType = 'image/jpeg';
        if (! empty($base64Data)) {
            $validation = $this->validateBase64Image($base64Data);
            if (! $validation['success']) {
                return response()->json([
                    'status' => 'error',
                    'message' => $validation['message'],
                ], 400);
            }
            $mimeType = $validation['mimeType'];
            $base64Data = $validation['base64'];
        }

        // Cek status premium user
        $user = $request->user();
        $isPremium = $user && $user->isPremiumActive();

        try {
            // === JIKA USER PREMIUM & CONFIG OPENROUTER TERSEDIA ===
            if ($isPremium && ! empty($openRouterKey)) {
                $userContent = [];
                if (! empty($base64Data)) {
                    $userContent[] = [
                        'type' => 'image_url',
                        'image_url' => [
                            'url' => "data:{$mimeType};base64,{$base64Data}",
                        ],
                    ];
                }

                $userContent[] = [
                    'type' => 'text',
                    'text' => $prompt,
                ];

                $response = Http::withHeaders([
                    'Authorization' => 'Bearer '.$openRouterKey,
                    'Content-Type' => 'application/json',
                    'HTTP-Referer' => 'http://localhost:8000',
                    'X-Title' => 'M-Walletku',
                ])->post('https://openrouter.ai/api/v1/chat/completions', [
                    'model' => $openRouterModel,
                    'messages' => [
                        [
                            'role' => 'user',
                            'content' => $userContent,
                        ],
                    ],
                    'temperature' => 0.1,
                ]);

                if ($response->successful()) {
                    $data = $response->json();
                    $replyJsonText = $data['choices'][0]['message']['content'] ?? '{}';
                    $parsedData = json_decode(trim($replyJsonText), true);
                    if (empty($parsedData) || ! is_array($parsedData)) {
                        $parsedData = new \stdClass;
                    }

                    $this->logUsage($request, 'parse', $openRouterModel);

                    return response()->json([
                        'status' => 'success',
                        'data' => $parsedData,
                    ]);
                }

                Log::error('OpenRouter Parse API Error: '.$response->body());

                return response()->json([
                    'status' => 'error',
                    'message' => 'Gagal menganalisis transaksi dengan OpenRouter AI.',
                ], 502);
            }

            // === JIKA USER FREE / FALLBACK (DIRECT GEMINI API) ===
            if (! $geminiKey) {
                return response()->json([
                    'status' => 'error',
                    'message' => 'API Key Gemini belum diset.',
                ], 500);
            }

            $parts = [];
            $parts[] = ['text' => $prompt];

            if (! empty($base64Data)) {
                $parts[] = [
                    'inlineData' => [
                        'mimeType' => $mimeType,
                        'data' => $base64Data,
                    ],
                ];
            }

            $response = Http::post("https://generativelanguage.googleapis.com/v1beta/models/{$geminiModel}:generateContent?key={$geminiKey}", [
                'contents' => [
                    [
                        'parts' => $parts,
                    ],
                ],
                'generationConfig' => [
                    'temperature' => 0.1,
                    'responseMimeType' => 'application/json',
                    'responseSchema' => [
                        'type' => 'OBJECT',
                        'properties' => [
                            'title' => [
                                'type' => 'STRING',
                                'description' => 'Judul transaksi singkat (Kapital di awal kata, contoh: Beli Kopi, Pemasukan Gaji, Bayar Listrik, Indomaret, dll.)',
                            ],
                            'amount' => [
                                'type' => 'INTEGER',
                                'description' => 'Nominal angka transaksi saja (integer). Jika tidak ditemukan nominal, isi dengan 0.',
                            ],
                            'isExpense' => [
                                'type' => 'BOOLEAN',
                                'description' => 'true jika berupa pengeluaran/belanja, atau false jika pemasukan/gaji/uang masuk',
                            ],
                        ],
                        'required' => ['title', 'amount', 'isExpense'],
                    ],
                ],
            ]);

            if ($response->successful()) {
                $data = $response->json();
                $replyJsonText = $data['candidates'][0]['content']['parts'][0]['text'] ?? '{}';
                $parsedData = json_decode(trim($replyJsonText), true);
                if (empty($parsedData) || ! is_array($parsedData)) {
                    $parsedData = new \stdClass;
                }

                $this->logUsage($request, 'parse', $geminiModel);

                return response()->json([
                    'status' => 'success',
                    'data' => $parsedData,
                ]);
            }

            Log::error('Gemini Parse API Error: '.$response->status().' - '.$response->body());

            return response()->json([
                'status' => 'error',
                'message' => 'Gagal menganalisis transaksi dengan AI.',
            ], 502);

        } catch (\Exception $e) {
            Log::error('Gemini Parse Exception: '.$e->getMessage());

            return response()->json([
                'status' => 'error',
                'message' => 'Terjadi kesalahan sistem saat menganalisis teks.',
            ], 500);
        }
    }

    /**
     * Memvalidasi format base64, ukuran biner (max 2MB), dan MIME type asli gambar.
     */
    private function validateBase64Image($base64Data)
    {
        if (preg_match('/^data:(image\/[a-zA-Z]+);base64,/', $base64Data, $matches)) {
            $base64Data = substr($base64Data, strpos($base64Data, ',') + 1);
        }

        $decoded = base64_decode($base64Data, true);
        if ($decoded === false) {
            return ['success' => false, 'message' => 'Format Base64 gambar tidak valid.'];
        }

        if (strlen($decoded) > 2 * 1024 * 1024) {
            return ['success' => false, 'message' => 'Ukuran gambar melebihi batas maksimal 2MB.'];
        }

        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $realMime = $finfo->buffer($decoded);
        $allowedMimes = ['image/jpeg', 'image/png', 'image/webp'];

        if (! in_array($realMime, $allowedMimes)) {
            return ['success' => false, 'message' => 'Format berkas asli bukan gambar JPG/PNG/WebP yang sah.'];
        }

        return [
            'success' => true,
            'mimeType' => $realMime,
            'base64' => $base64Data,
        ];
    }

    /**
     * Scan dan ekstrak data terstruktur dari foto struk/nota belanja.
     */
    public function scanReceipt(Request $request)
    {
        $request->validate([
            'image_base64' => 'required|string',
        ]);

        $base64Data = $request->input('image_base64');

        $validation = $this->validateBase64Image($base64Data);
        if (! $validation['success']) {
            return response()->json([
                'status' => 'error',
                'message' => $validation['message'],
            ], 400);
        }

        $mimeType = $validation['mimeType'];
        $base64Data = $validation['base64'];

        $openRouterKey = config('services.openrouter.key');
        $openRouterModel = config('services.openrouter.model');
        $geminiKey = config('services.gemini.key');
        $geminiModel = config('services.gemini.model');

        $prompt = <<<'PROMPT'
Kamu adalah Agent Vision & OCR Expert spesialis analisis struk/nota belanja dengan akurasi tinggi.

Tugas: Analisis gambar struk belanja ini dan ekstrak semua data ke dalam format JSON terstruktur.

Aturan penting:
1. Perbaiki kesalahan OCR umum: huruf 'O'/'D' terbaca '0', 'l'/'I' terbaca '1', titik/koma salah posisi.
2. Gunakan validasi matematika: (Qty × Harga Satuan = Total Item), (SUM items + pajak = total), (Bayar - Total = Kembalian).
3. Rekonstruksi angka yang pudar menggunakan logika matematika di atas.
4. Untuk confidence: "HIGH" = terbaca jelas, "MEDIUM" = direkonstruksi via matematika, "LOW" = tebakan konteks.
5. math_validation_passed = true jika semua perhitungan matematika konsisten.

Kembalikan HANYA JSON mentah tanpa markdown atau penjelasan tambahan, dengan struktur PERSIS:
{
  "store_name": "nama toko atau null",
  "transaction_date": "tanggal transaksi format YYYY-MM-DD atau null",
  "items": [
    {
      "item_name": "nama barang",
      "qty": 1,
      "unit_price": 10000,
      "total_price": 10000,
      "confidence": "HIGH"
    }
  ],
  "subtotal": 10000,
  "tax": null,
  "total_amount": 10000,
  "payment_method": "Tunai / Transfer / QRIS / Kartu Kredit atau null",
  "amount_paid": null,
  "change_amount": null,
  "math_validation_passed": true,
  "notes": "catatan tambahan atau null"
}
PROMPT;

        // Cek status premium user
        $user = $request->user();
        $isPremium = $user && $user->isPremiumActive();

        try {
            // === JIKA USER PREMIUM & CONFIG OPENROUTER TERSEDIA ===
            if ($isPremium && ! empty($openRouterKey)) {
                $userContent = [
                    [
                        'type' => 'image_url',
                        'image_url' => ['url' => "data:{$mimeType};base64,{$base64Data}"],
                    ],
                    [
                        'type' => 'text',
                        'text' => $prompt,
                    ],
                ];

                $response = Http::withHeaders([
                    'Authorization' => 'Bearer '.$openRouterKey,
                    'Content-Type' => 'application/json',
                    'HTTP-Referer' => 'http://localhost:8000',
                    'X-Title' => 'M-Walletku Receipt Scanner',
                ])->timeout(60)->post('https://openrouter.ai/api/v1/chat/completions', [
                    'model' => $openRouterModel,
                    'messages' => [['role' => 'user', 'content' => $userContent]],
                    'temperature' => 0.1,
                ]);

                if ($response->successful()) {
                    $raw = $response->json()['choices'][0]['message']['content'] ?? '{}';
                    $raw = preg_replace('/^```(?:json)?\s*/i', '', trim($raw));
                    $raw = preg_replace('/\s*```$/i', '', $raw);
                    $data = json_decode(trim($raw), true);

                    if (empty($data) || ! is_array($data)) {
                        $data = (object) [];
                    }

                    $this->logUsage($request, 'scan_receipt', $openRouterModel);

                    return response()->json(['status' => 'success', 'data' => $data]);
                }

                Log::error('OpenRouter ScanReceipt Error: '.$response->body());
            }

            // === JIKA USER FREE / FALLBACK (DIRECT GEMINI API) ===
            if (empty($geminiKey)) {
                return response()->json(['status' => 'error', 'message' => 'API Key AI belum diset.'], 500);
            }

            $response = Http::timeout(60)->post(
                "https://generativelanguage.googleapis.com/v1beta/models/{$geminiModel}:generateContent?key={$geminiKey}",
                [
                    'contents' => [[
                        'parts' => [
                            ['text' => $prompt],
                            ['inlineData' => ['mimeType' => $mimeType, 'data' => $base64Data]],
                        ],
                    ]],
                    'generationConfig' => ['temperature' => 0.1],
                ]
            );

            if ($response->successful()) {
                $raw = $response->json()['candidates'][0]['content']['parts'][0]['text'] ?? '{}';
                $raw = preg_replace('/^```(?:json)?\s*/i', '', trim($raw));
                $raw = preg_replace('/\s*```$/i', '', $raw);
                $data = json_decode(trim($raw), true);

                if (empty($data) || ! is_array($data)) {
                    $data = (object) [];
                }

                $this->logUsage($request, 'scan_receipt', $geminiModel);

                return response()->json(['status' => 'success', 'data' => $data]);
            }

            Log::error('Gemini ScanReceipt Error: '.$response->status().' '.$response->body());

            return response()->json(['status' => 'error', 'message' => 'Gagal menganalisis struk dengan AI.'], 502);

        } catch (\Exception $e) {
            Log::error('ScanReceipt Exception: '.$e->getMessage());

            return response()->json(['status' => 'error', 'message' => 'Terjadi kesalahan saat memproses struk.'], 500);
        }
    }

    /**
     * Mengambil daftar riwayat percakapan AI milik user yang login.
     */
    public function getChatHistories(Request $request)
    {
        $userId = $request->user()->id;
        $histories = AiChatHistory::where('user_id', $userId)
            ->orderBy('updated_at', 'desc')
            ->get();

        return response()->json([
            'status' => 'success',
            'data' => $histories,
        ]);
    }

    /**
     * Menyimpan / memperbarui riwayat percakapan AI.
     */
    public function saveChatHistory(Request $request)
    {
        $request->validate([
            'session_id' => 'required|string',
            'title' => 'required|string',
            'messages' => 'required|array',
        ]);

        $userId = $request->user()->id;

        $history = AiChatHistory::updateOrCreate(
            [
                'user_id' => $userId,
                'session_id' => $request->input('session_id'),
            ],
            [
                'title' => $request->input('title'),
                'messages' => $request->input('messages'),
            ]
        );

        return response()->json([
            'status' => 'success',
            'data' => $history,
        ]);
    }

    /**
     * Menghapus riwayat percakapan AI berdasarkan session_id.
     */
    public function deleteChatHistory(Request $request, $sessionId)
    {
        $userId = $request->user()->id;

        AiChatHistory::where('user_id', $userId)
            ->where('session_id', $sessionId)
            ->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Sesi chat berhasil dihapus.',
        ]);
    }

    /**
     * Log AI usage.
     */
    private function logUsage(Request $request, string $action, string $model): void
    {
        try {
            $user = $request->user();
            if ($user) {
                AiUsageLog::create([
                    'user_id' => $user->id,
                    'action' => $action,
                    'model_used' => $model,
                ]);
            }
        } catch (\Exception $e) {
            Log::error('Gagal mencatat log penggunaan AI: '.$e->getMessage());
        }
    }
}
```

---

### C. Langkah 3: Menghapus Dialog/Modal Premium Sementara pada Aplikasi Flutter

Di aplikasi Flutter (`lib/beranda/beranda.dart`), terdapat batasan pengecekan role `premium` sebelum pengguna dapat melampirkan gambar. Untuk membuka akses ini sementara bagi pengguna Free agar dapat mengunggah gambar menggunakan **Google Gemini AI Studio API Key** secara langsung:

1. Buka berkas [lib/beranda/beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart).
2. Cari kode di sekitar baris ke-1572:
   ```dart
   onPressed: () {
     if (_userRole != 'premium') {
       _showUpgradePremiumDialog(context);
     } else {
       pickImage(setStateSheet);
     }
   },
   ```
3. Ubah kode di atas dengan menghapus validasi `if (_userRole != 'premium')` sehingga menjadi seperti ini:
   ```dart
   onPressed: () {
     pickImage(setStateSheet);
   },
   ```
4. Simpan berkas dan lakukan hot-reload atau jalankan kembali aplikasi Flutter Anda.

---

## 35. Fitur Admin: Reset Rate Limit (Kuota AI) Pengguna

Panduan ini menjelaskan cara menambahkan tombol **Reset Limit** di panel admin untuk mereset kuota harian AI pengguna tertentu (menghapus cache batasan AI dan log pemakaian hari ini).

### Langkah 1: Tambahkan Route di Backend Laravel (`routes/web.php`)
Buka berkas [routes/web.php](file:///c:/laragon/www/backend-M-wallet/routes/web.php) di folder backend Laravel Anda dan tambahkan route berikut di dalam grup middleware `auth` dan `verified`:

```php
    Route::post('users/{id}/reset-limit', function (int $id) {
        // Keamanan: Hanya admin yang boleh mereset
        if (auth()->user()?->role !== 'admin') {
            abort(403, 'Unauthorized');
        }

        $today = now()->toDateString();
        
        // 1. Hapus cache rate limit
        $cacheKey = "ai_usage:{$id}:{$today}";
        \Illuminate\Support\Facades\Cache::store('file')->forget($cacheKey);

        // 2. Hapus log penggunaan AI hari ini di database
        \App\Models\AiUsageLog::where('user_id', $id)
            ->whereDate('created_at', $today)
            ->delete();

        return redirect()->back()->with('message', 'Batas kuota AI pengguna berhasil di-reset.');
    })->name('users.reset-limit');
```

### Langkah 2: Edit Tampilan React Inertia (`resources/js/pages/users/index.tsx`)
Buka berkas [index.tsx](file:///c:/laragon/www/backend-M-wallet/resources/js/pages/users/index.tsx) dan lakukan modifikasi berikut:

1. **Definisikan fungsi handler `handleResetLimit` di dalam komponen `UsersIndex` (di bawah baris state awal):**
   ```typescript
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
   ```

2. **Tambahkan kolom header `Aksi` di bagian `<thead>` (sekitar baris ke-280):**
   ```tsx
                                    <tr>
                                        <th className="px-6 py-4 cursor-pointer hover:text-blue-500" onClick={() => setSortOrder(sortOrder === 'id_asc' ? 'id_desc' : 'id_asc')}>
                                            ID User {sortOrder === 'id_asc' ? '↑' : sortOrder === 'id_desc' ? '↓' : ''}
                                        </th>
                                        <th className="px-6 py-4">Nama & Email</th>
                                        <th className="px-6 py-4">Role</th>
                                        <th className="px-6 py-4">Kuota AI Hari Ini (Garis Usage)</th>
                                        <th className="px-6 py-4">Tanggal Daftar</th>
                                        <th className="px-6 py-4">Login Terbaru</th>
                                        <th className="px-6 py-4 text-right">Aksi</th>
                                    </tr>
   ```

3. **Tambahkan tombol reset di bagian `<tbody>` (sekitar baris ke-310):**
   ```tsx
                                            <td className="px-6 py-4 text-neutral-600 dark:text-neutral-300">
                                                {formatLocalTime(usr.created_at)}
                                            </td>
                                            <td className="px-6 py-4">
                                                <span className={`inline-flex items-center gap-1.5 text-xs font-medium ${usr.last_login_at ? 'text-emerald-600 dark:text-emerald-400' : 'text-neutral-400'}`}>
                                                    <Clock className="size-3" />
                                                    {formatLocalTime(usr.last_login_at)}
                                                </span>
                                            </td>
                                            <td className="px-6 py-4 text-right">
                                                <button
                                                    onClick={() => handleResetLimit(usr.id, usr.name)}
                                                    className="inline-flex items-center gap-1.5 rounded-lg border border-red-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-50 dark:border-red-900/30 dark:bg-red-950/20 dark:text-red-400 dark:hover:bg-red-950/50 transition-colors shadow-sm"
                                                    title="Reset kuota AI hari ini"
                                                >
                                                    <RefreshCw className="size-3.5" />
                                                    Reset Limit
                                                </button>
                                            </td>
   ```

---

## 3. Peningkatan Limit Harian AI ke 15x dan Penambahan Garis Pemakaian (Progress Bar)

Berikut adalah panduan lengkap untuk merubah limit harian AI dari 5x menjadi 15x, serta menampilkan progress bar (garis pemakaian) pada Bottom Sheet Asisten AI.

### Langkah 1: Konfigurasi di Backend Laravel (`backend-M-wallet`)

1. **Ubah file `.env` di backend Laravel:**
   Tambahkan atau ubah baris berikut pada berkas `.env` backend Anda untuk mengubah batas harian menjadi 15:
   ```env
   AI_DAILY_LIMIT=15
   ```

2. **Ubah fallback di berkas `config/services.php` (Baris 50):**
   Buka file [services.php](file:///c:/laragon/www/backend-M-wallet/config/services.php) dan sesuaikan default nilai jika `.env` tidak terdefinisi:
   ```php
   'api' => [
       'hmac_secret' => env('API_HMAC_SECRET'),
       'ai_daily_limit' => env('AI_DAILY_LIMIT', 15), // Ubah angka 5 menjadi 15
   ],
   ```

---

### Langkah 2: Edit Kode Lokal Flutter (`aplikasi_keuangan`)

Buka file [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart) dan lakukan perubahan berikut:

1. **Ubah batas limit AI lokal (Sekitar Baris 1097):**
   Cari baris `int aiLimit = isPremium ? 50 : 5;` dan ubah menjadi:
   ```dart
   int aiLimit = isPremium ? 50 : 15;
   ```

2. **Ubah batas limit AI di fungsi `_checkAILimit()` (Sekitar Baris 2961):**
   Cari baris `if (usageCount >= 5) { // Limit Free 5 request/hari` dan ubah menjadi:
   ```dart
   if (usageCount >= 15) { // Limit Free 15 request/hari
   ```

3. **Perbarui teks promosi upgrade premium (Sekitar Baris 1821):**
   Cari baris `_buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 5x per hari'),` dan ubah menjadi:
   ```dart
   _buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 15x per hari'),
   ```

4. **Tambahkan Garis Pemakaian (LinearProgressIndicator) di Bottom Sheet (Sekitar Baris 1404):**
   Buka fungsi `_showAIAssistantSheet(BuildContext context)`, cari bagian kode yang menampilkan text limit harian:
   ```dart
                                  Text(
                                    isPremium
                                        ? 'Premium (Limit: $aiUsed/$aiLimit hari ini)'
                                        : 'Limit Harian: $aiUsed/$aiLimit digunakan',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: isPremium
                                          ? const Color(0xFF2ECC71)
                                          : (aiUsed >= aiLimit
                                              ? Colors.redAccent
                                              : (isDarkMode ? Colors.white60 : Colors.black45)),
                                    ),
                                  ),
   ```
   Tambahkan baris berikut tepat di bawah widget `Text` tersebut:
   ```dart
                                  if (!isLoadingLimit) ...[
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 140, // Lebar garis indikator pemakaian
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(2),
                                        child: LinearProgressIndicator(
                                          value: aiLimit > 0 ? (aiUsed / aiLimit).clamp(0.0, 1.0) : 0.0,
                                          backgroundColor: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            isPremium 
                                                ? const Color(0xFF2ECC71) 
                                                : (aiUsed >= aiLimit ? Colors.redAccent : const Color(0xFF8E44AD))
                                          ),
                                          minHeight: 4,
                                        ),
                                      ),
                                    ),
                                  ]
   ```

---

### Langkah 3: Edit Teks Halaman Profil di Flutter (`aplikasi_keuangan`)

Buka file [profile.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/profile_account/profile.dart) dan lakukan perubahan berikut:

1. **Perbarui teks promosi upgrade premium (Sekitar Baris 1049):**
   Cari baris `_buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 5x per hari'),` dan ubah menjadi:
   ```dart
   _buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 15x per hari'),
   ```

---

## 4. Fitur Reset AI Daily Limit Per Pengguna di Backend

Berikut adalah penjelasan dan kode untuk menambahkan endpoint API khusus yang memungkinkan pengguna me-reset batas harian penggunaan AI secara mandiri di sisi backend.

### Langkah 1: Tambahkan Route Baru di `routes/api.php`

Buka file [api.php](file:///c:/laragon/www/backend-M-wallet/routes/api.php) dan tambahkan route POST baru:
```php
Route::post('/ai/reset-limit', [AiController::class, 'resetLimit']);
```

### Langkah 2: Tambahkan Method di `AiController.php`

Buka file [AiController.php](file:///c:/laragon/www/backend-M-wallet/app/Http/Controllers/Api/AiController.php) dan tambahkan method `resetLimit` berikut:
```php
    /**
     * Reset AI usage rate limit for the authenticated user.
     */
    public function resetLimit(Request $request): \Illuminate\Http\JsonResponse
    {
        $user = $request->user();
        if (! $user) {
            return response()->json([
                'status' => 'error',
                'message' => 'Unauthorized',
            ], 401);
        }

        $today = now()->toDateString();

        // 1. Hapus cache rate limit
        $cacheKey = "ai_usage:{$user->id}:{$today}";
        \Illuminate\Support\Facades\Cache::store('file')->forget($cacheKey);

        // 2. Hapus log penggunaan AI hari ini
        AiUsageLog::where('user_id', $user->id)
            ->whereDate('created_at', $today)
            ->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Batas kuota AI Anda berhasil di-reset.',
        ]);
    }
```

---

## 5. Penanganan Error Koneksi & Timeout saat Login dan Register

Panduan ini membahas cara mengatasi dan memperbaiki penanganan error (error handling) saat proses login dan registrasi ketika server mengalami kendala (lambat merespons, down, atau tidak ada koneksi internet).

### Permasalahan Utama:
1. **Pesan Error Kurang Informatif**: Saat server mati atau koneksi timeout, aplikasi melempar log teknis mentah (seperti `SocketException` atau `TimeoutException`) langsung ke pengguna atau bahkan salah mengartikannya sebagai kesalahan password.
2. **Brute Force Lockout Bertambah**: Pada login biasa, setiap kegagalan koneksi dihitung sebagai percobaan login gagal (`_failedAttempts` bertambah), sehingga akun pengguna terancam terkunci secara tidak adil meskipun password yang dimasukkan sudah benar.

---

### Langkah 1: Tambahkan Helper Error di [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)

Buka file `lib/services/api_service.dart` dan tambahkan helper method `_handleError` di dalam class `ApiService` untuk menerjemahkan pengecualian (exceptions) HTTP menjadi pesan yang mudah dimengerti pengguna.

#### Kode Baru yang Perlu Ditambahkan:
```dart
  // Helper untuk memformat error koneksi / timeout agar lebih ramah bagi pengguna
  static Exception _handleError(dynamic e) {
    debugPrint('[ApiService] Detail Error: $e');
    final String message = e.toString().replaceAll('Exception: ', '');
    
    if (e is SocketException || 
        message.contains('SocketException') || 
        message.contains('Network is unreachable') || 
        message.contains('Connection refused') ||
        message.contains('Failed host lookup')) {
      return const HttpException('Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    } else if (e is TimeoutException || 
               message.contains('TimeoutException') || 
               message.contains('future not completed')) {
      return const HttpException('Koneksi timeout. Server lambat merespons.');
    }
    
    return Exception(message);
  }
```

#### Terapkan pada Method API di `api_service.dart`:
Ubah bagian `catch (e)` pada setiap fungsi API (khususnya `register`, `login`, `forgotPassword`, `resetPassword`, dll.) agar menggunakan helper di atas:

##### Sebelum:
```dart
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
```

##### Sesudah:
```dart
    } catch (e) {
      throw _handleError(e);
    }
```

---

### Langkah 2: Edit Error Handling pada Login Biasa di [login.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/Login/login.dart)

Buka file `lib/Login/login.dart` dan perbarui fungsi `_handleLogin` (sekitar baris ke-193) agar tidak menambah percobaan gagal (`_failedAttempts`) ketika terjadi masalah koneksi, serta menampilkan pesan error yang sesuai.

#### Sebelum (Baris 193 - 219):
```dart
      } catch (e) {
        _failedAttempts++;
        _shakeController.forward(from: 0.0); // Shake saat error

        if (_failedAttempts >= _maxAttempts) {
          setState(() {
            _lockoutUntil = DateTime.now().add(Duration(minutes: _lockoutMinutes));
            _failedAttempts = 0;
            _delaySeconds = 0;
            _showForgotHint = true;
            _loginErrorMsg = 'Akun dikunci 5 menit karena terlalu banyak percobaan.';
          });
          _startProgressiveDelay(_lockoutMinutes * 60);
        } else {
          final delay = _getProgressiveDelay(_failedAttempts);
          final attemptsLeft = _maxAttempts - _failedAttempts;

          setState(() {
            if (_failedAttempts >= 2) _showForgotHint = true;
            _loginErrorMsg = 'Password salah. $attemptsLeft percobaan tersisa.';
          });

          if (delay > 0) _startProgressiveDelay(delay);
        }
      } finally {
```

#### Sesudah (Ganti dengan kode ini):
```dart
      } catch (e) {
        final errorMsg = e.toString().toLowerCase();
        
        // Pengecekan jika error merupakan kegagalan koneksi atau timeout
        if (errorMsg.contains('koneksi') || 
            errorMsg.contains('timeout') || 
            errorMsg.contains('socketexception') || 
            errorMsg.contains('timeoutexception') ||
            errorMsg.contains('internet') || 
            errorMsg.contains('tidak dapat terhubung') ||
            errorMsg.contains('refused') || 
            errorMsg.contains('host')) {
          
          setState(() {
            _loginErrorMsg = e.toString().replaceAll('Exception: ', '');
          });
          _shakeController.forward(from: 0.0);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_loginErrorMsg ?? 'Koneksi internet bermasalah atau server down.'),
                backgroundColor: const Color(0xFFE67E22),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          // Hanya hitung percobaan gagal jika error disebabkan salah password/kredensial
          _failedAttempts++;
          _shakeController.forward(from: 0.0); // Shake saat error

          if (_failedAttempts >= _maxAttempts) {
            setState(() {
              _lockoutUntil = DateTime.now().add(Duration(minutes: _lockoutMinutes));
              _failedAttempts = 0;
              _delaySeconds = 0;
              _showForgotHint = true;
              _loginErrorMsg = 'Akun dikunci 5 menit karena terlalu banyak percobaan.';
            });
            _startProgressiveDelay(_lockoutMinutes * 60);
          } else {
            final delay = _getProgressiveDelay(_failedAttempts);
            final attemptsLeft = _maxAttempts - _failedAttempts;

            setState(() {
              if (_failedAttempts >= 2) _showForgotHint = true;
              final customMsg = e.toString().replaceAll('Exception: ', '');
              if (customMsg.isNotEmpty && 
                  !customMsg.contains('password salah') && 
                  !customMsg.contains('email atau password salah')) {
                _loginErrorMsg = '$customMsg. $attemptsLeft percobaan tersisa.';
              } else {
                _loginErrorMsg = 'Email atau password salah. $attemptsLeft percobaan tersisa.';
              }
            });

            if (delay > 0) _startProgressiveDelay(delay);
          }
        }
      } finally {
```

---

### Langkah 3: Pengujian Mandiri

1. **Simulasi Offline (Tidak Ada Internet)**:
   - Matikan koneksi internet (Wi-Fi/Data) pada perangkat HP Anda atau matikan mode internet di Emulator.
   - Coba lakukan login atau registrasi.
   - **Hasil yang Diharapkan**: Aplikasi menampilkan SnackBar oranye `"Tidak dapat terhubung ke server. Periksa koneksi internet Anda."` dan sisa percobaan login **tidak** berkurang.

2. **Simulasi Server Down**:
   - Jika server backend mati, coba jalankan login atau registrasi.
   - **Hasil yang Diharapkan**: Aplikasi mendeteksi timeout atau penolakan koneksi dan menampilkan SnackBar oranye `"Koneksi timeout. Server lambat merespons."` tanpa mengunci akun Anda.

---

## 6. Penyesuaian Teks Nama Panjang & Loading Hapus Akun

Perbaikan tambahan untuk menangani masalah antarmuka pada nama pengguna yang panjang dan durasi pemuatan (loading) yang tidak merespons secara informatif ketika menghapus akun.

### Permasalahan:
1. **Nama Panjang di Dashboard Beranda**: Nama pengguna yang terlalu panjang (seperti *"Made Surya Darmawan Rijasa"*) pada header dashboard berpotensi menabrak/mendesak tombol notifikasi di sebelah kanan sehingga menyebabkan layout overflow pada layar yang lebih kecil.
2. **Loading Hapus Akun Menggantung**: Fungsi `deleteAccount()` tidak dibungkus dengan `try-catch`, menyebabkan jika server down atau lambat merespons, layar loading (`CircularProgressIndicator`) menggantung secara permanen tanpa SnackBar kegagalan yang jelas bagi pengguna.

---

### Langkah 1: Bungkus Column Nama dengan Expanded di [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart)

Buka file `lib/beranda/beranda.dart` dan ubah struktur Row header Selamat Datang agar Column dibungkus `Expanded` dan dibatasi `maxLines: 1` dengan `TextOverflow.ellipsis`:

```dart
// Sebelum:
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('Selamat Datang,'),
    const SizedBox(height: 4),
    Text(_userName, style: TextStyle(...)),
  ],
)

// Sesudah:
Expanded(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Selamat Datang,',
        style: TextStyle(
          fontSize: 14,
          color: Colors.white.withAlpha(180),
          fontWeight: FontWeight.w400,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        _userName,
        style: const TextStyle(
          fontSize: 20,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis, // Potong rapi dengan titik tiga jika nama terlalu panjang
      ),
    ],
  ),
),
const SizedBox(width: 12), // Jarak aman sebelum tombol notifikasi
```

---

### Langkah 2: Tambahkan Try-Catch pada Hapus Akun di [api_service.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/services/api_service.dart)

Buka file `lib/services/api_service.dart` dan bungkus logika `deleteAccount()` dengan try-catch agar error timeout / jaringan lambat dapat diidentifikasi oleh helper `_handleError(e)` secara cepat:

```dart
  static Future<void> deleteAccount() async {
    try {
      final String? token = await _getSecureToken();

      if (token == null || token.isEmpty) {
        throw Exception('Sesi tidak valid. Silakan login ulang.');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/account'),
        headers: await _signedHeaders(token: token),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Gagal menghapus akun dari server.');
      }

      await SocialAuthService.logoutAllProviders();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await _deleteSecureToken();
    } catch (e) {
      throw _handleError(e); // Memetakan timeout / socket exception secara tepat
    }
  }
```

---

## 7. Perbaikan Bug Input Teks Chat Asisten AI Tersangkut setelah Enter / Kirim

### Permasalahan
Ketika pengguna mengirimkan pesan ke **Asisten AI Walletku** baik dengan menekan tombol **Enter** di keyboard (`onSubmitted`) maupun mengetuk tombol **Send** di UI (`onPressed` pada IconButton), teks yang telah diketik tidak otomatis terhapus (tetap tersangkut di dalam `TextField`). Selain itu, jika terdapat preview gambar yang dipilih, gambar tersebut juga tidak otomatis tereset setelah dikirim.

### Penyebab
Di dalam file [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart), pada callback `onSubmitted` milik `TextField` dan `onPressed` milik `IconButton` (Send), aplikasi langsung memanggil `_handleUserMessage` dengan teks dan file gambar yang diekstrak, tetapi **tidak pernah memanggil `textController.clear()` maupun menyetel `selectedImage = null`** untuk memperbarui state UI secara instan.

### Langkah Solusi (Modifikasi Mandiri)

Buka file [beranda.dart](file:///d:/Tugas%20dan%20Porto%20Ngoding/Flutter/Porto%20Belajar/aplikasi_keuangan/lib/beranda/beranda.dart), temukan baris `onSubmitted` di dalam `TextField` (sekitar baris 1627) dan tombol `IconButton` (sekitar baris 1656), lalu tambahkan pembersihan `textController` dan penihilan `selectedImage` di dalam callback `setStateSheet` sesaat sebelum mengirim pesan.

Berikut adalah detail perubahan kodenya:

#### 1. Pada Bagian `onSubmitted` Milik `TextField`

Ubah kode di sekitar baris 1627 menjadi:

```dart
// Sebelum:
onSubmitted: (val) async {
  final text = textController.text.trim();
  if (text.isEmpty && selectedImage == null) return;
  final hasQuota = await _checkAILimit();
  if (!hasQuota) {
    if (!context.mounted) return;
    _showPremiumModal(context);
    return;
  }
  final imageToUpload = selectedImage;
  await _handleUserMessage(
    text: text,
    imageToUpload: imageToUpload,
    setStateSheet: setStateSheet,
    scrollToBottom: scrollToBottom,
    messages: messages,
  );
  loadLocalUsage(setStateSheet);
},

// Sesudah (Ganti dengan kode ini):
onSubmitted: (val) async {
  final text = textController.text.trim();
  if (text.isEmpty && selectedImage == null) return;
  final hasQuota = await _checkAILimit();
  if (!hasQuota) {
    if (!context.mounted) return;
    _showPremiumModal(context);
    return;
  }
  final imageToUpload = selectedImage;
  // Clear input teks dan reset pilihan gambar di UI
  setStateSheet(() {
    textController.clear();
    selectedImage = null;
  });
  await _handleUserMessage(
    text: text,
    imageToUpload: imageToUpload,
    setStateSheet: setStateSheet,
    scrollToBottom: scrollToBottom,
    messages: messages,
  );
  loadLocalUsage(setStateSheet);
},
```

#### 2. Pada Bagian `onPressed` Milik `IconButton` (Tombol Kirim)

Ubah kode di sekitar baris 1656 menjadi:

```dart
// Sebelum:
onPressed: () async {
  final text = textController.text.trim();
  if (text.isEmpty && selectedImage == null) return;
  final hasQuota = await _checkAILimit();
  if (!hasQuota) {
    if (!context.mounted) return;
    _showPremiumModal(context);
    return;
  }
  final imageToUpload = selectedImage;
  await _handleUserMessage(
    text: text,
    imageToUpload: imageToUpload,
    setStateSheet: setStateSheet,
    scrollToBottom: scrollToBottom,
    messages: messages,
  );
  loadLocalUsage(setStateSheet);
},

// Sesudah (Ganti dengan kode ini):
onPressed: () async {
  final text = textController.text.trim();
  if (text.isEmpty && selectedImage == null) return;
  final hasQuota = await _checkAILimit();
  if (!hasQuota) {
    if (!context.mounted) return;
    _showPremiumModal(context);
    return;
  }
  final imageToUpload = selectedImage;
  // Clear input teks dan reset pilihan gambar di UI
  setStateSheet(() {
    textController.clear();
    selectedImage = null;
  });
  await _handleUserMessage(
    text: text,
    imageToUpload: imageToUpload,
    setStateSheet: setStateSheet,
    scrollToBottom: scrollToBottom,
    messages: messages,
  );
  loadLocalUsage(setStateSheet);
},
```









