import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const String _version = '0.0.1 Beta';
  static const String _buildNumber = '1';

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ─── MODAL PENAMPIL KEBIJAKAN PRIVASI ───
  void _showPrivacyPolicyModal(BuildContext context, bool isDark) {
    final bgColor = isDark ? const Color(0xFF13223C) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF03254C);
    final subtitleColor = isDark ? Colors.white70 : Colors.black87;
    final headerPillColor = isDark ? const Color(0xFF1F355A) : const Color(0xFFF0F5FF);
    final accentColor = isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                // Handle Bar
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Header Modal
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: headerPillColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.privacy_tip_outlined, color: accentColor, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kebijakan Privasi',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            Text(
                              'M-Walletku • Terakhir Diperbarui: 2026',
                              style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        icon: Icon(Icons.close, color: textColor),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                // Isi Konten
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      _buildLegalSection(
                        '1. Pendahuluan',
                        'M-Walletku menghargai dan berkomitmen penuh untuk melindungi privasi data pribadi dan catatan finansial Anda. Kebijakan ini menjelaskan bagaimana data Anda dikumpulkan, digunakan, dan dijaga keamanannya.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '2. Data yang Dikumpulkan',
                        '• Informasi Akun: Nama, alamat email, dan foto profil saat Anda mendaftar atau login (termasuk via Google Login).\n'
                        '• Data Transaksi: Catatan pemasukan, pengeluaran, kategori, nominal, tanggal, target tabungan, dan limit anggaran.\n'
                        '• Gambar Struk Belanja: Gambar yang Anda unggah ke Asisten AI untuk analisis harga atau pencatatan struk otomatis (hanya diproses secara langsung dan tidak disebarluaskan).',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '3. Penggunaan Informasi',
                        'Data yang dikumpulkan hanya digunakan untuk:\n'
                        '• Menyajikan laporan, rekap bulanan, dan statistik keuangan Anda.\n'
                        '• Memberikan rekomendasi dan insight keuangan berbasis AI yang dipersonalisasi.\n'
                        '• Mengamankan akun dari percobaan brute-force atau akses tidak sah.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '4. Keamanan dan Enkripsi Data',
                        'Kami menerapkan protokol enkripsi standar industri dan komunikasi aman HTTPS/TLS untuk melindungi data Anda. Data finansial Anda adalah milik pribadi Anda dan kami tidak pernah menjual atau membagikan data kepada pihak pengiklan mana pun.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '5. Hak Pengguna & Penghapusan Akun',
                        'Anda memiliki kendali penuh atas data Anda. Anda dapat memperbarui profil atau menghapus akun beserta seluruh riwayat transaksi secara permanen kapan saja melalui menu "Akun Saya > Hapus Akun".',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '6. Kontak Pengembang',
                        'Jika Anda memiliki pertanyaan seputar privasi atau pengelolaan data pada aplikasi M-Walletku, silakan hubungi tim kami.',
                        isDark, textColor, subtitleColor,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Saya Mengerti', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── MODAL PENAMPIL SYARAT & KETENTUAN ───
  void _showTermsModal(BuildContext context, bool isDark) {
    final bgColor = isDark ? const Color(0xFF13223C) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF03254C);
    final subtitleColor = isDark ? Colors.white70 : Colors.black87;
    final headerPillColor = isDark ? const Color(0xFF1F355A) : const Color(0xFFF0F5FF);
    final accentColor = isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                // Handle Bar
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Header Modal
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: headerPillColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.description_outlined, color: accentColor, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Syarat & Ketentuan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            Text(
                              'M-Walletku • Ketentuan Penggunaan',
                              style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        icon: Icon(Icons.close, color: textColor),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                // Isi Konten
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      _buildLegalSection(
                        '1. Penerimaan Ketentuan',
                        'Dengan mengunduh, memasang, atau menggunakan aplikasi M-Walletku, Anda menyetujui untuk terikat dengan seluruh Syarat dan Ketentuan yang berlaku.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '2. Fungsi & Layanan Aplikasi',
                        'M-Walletku adalah platform pencatatan dan manajemen keuangan pribadi mandiri. Aplikasi ini berfungsi sebagai alat bantu kalkulasi dan visualisasi arus kas, dan bukan merupakan lembaga perbankan atau penyedia layanan keuangan resmi.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '3. Batasan Tanggung Jawab Fitur AI',
                        '• Fitur Asisten AI ("Boleh Beli Nggak?", saran alokasi, analisa anggaran) memberikan rekomendasi analitis murni berdasarkan input data yang Anda berikan.\n'
                        '• Saran dari AI tidak dapat dianggap sebagai nasihat investasi atau hukum resmi. Segala keputusan pembelian dan keuangan tetap menjadi tanggung jawab mutlak pengguna.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '4. Keamanan Kata Sandi & Akun',
                        'Pengguna wajib menjaga kerahasiaan kata sandi serta PIN keamanan akun masing-masing. Segala aktivitas yang terjadi di bawah akun Anda menjadi tanggung jawab Anda sendiri.',
                        isDark, textColor, subtitleColor,
                      ),
                      _buildLegalSection(
                        '5. Pembaruan dan Modifikasi',
                        'Pengembang berhak melakukan pembaruan fitur, pemeliharaan sistem, atau penyesuaian layanan sewaktu-waktu untuk meningkatkan performa dan pengalaman pengguna.',
                        isDark, textColor, subtitleColor,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Saya Menyetujui', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLegalSection(String title, String content, bool isDark, Color titleColor, Color contentColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.55,
              color: contentColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDark, _) {
        final bg = isDark ? const Color(0xFF091524) : const Color(0xFFF2F5FB);
        final cardBg = isDark ? const Color(0xFF13223C) : Colors.white;
        final titleColor = isDark ? Colors.white : const Color(0xFF03254C);
        final subtitleColor = isDark ? Colors.white60 : Colors.grey.shade600;
        final divider = isDark ? const Color(0xFF1F355A) : const Color(0xFFE8EDF5);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: isDark ? const Color(0xFF091524) : Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: isDark ? Colors.white : const Color(0xFF03254C), size: 20),
              tooltip: 'Kembali',
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Tentang Aplikasi',
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Logo Kotak Resmi M-Walletku (App Icon Launcher)
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF03254C).withAlpha(isDark ? 80 : 35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/Logo/m_walletku_blue.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'M-Walletku',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola keuanganmu dengan mudah & cerdas',
                  style: TextStyle(fontSize: 13, color: subtitleColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF03254C).withAlpha(isDark ? 40 : 15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF03254C).withAlpha(isDark ? 60 : 30),
                    ),
                  ),
                  child: Text(
                    'Versi $_version (Build $_buildNumber)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Kartu Terpadu: Developer, Terakhir Diperbarui, Kebijakan Privasi, Syarat & Ketentuan, Beri Rating
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: divider),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        Icons.person_outline_rounded,
                        'Pengembang / Developer',
                        'Anonymous',
                        isDark, titleColor, subtitleColor,
                      ),
                      Divider(height: 1, color: divider, indent: 56),
                      _buildInfoRow(
                        Icons.calendar_today_rounded,
                        'Terakhir Diperbarui',
                        '2026',
                        isDark, titleColor, subtitleColor,
                      ),
                      Divider(height: 1, color: divider, indent: 56),
                      _buildLinkRow(
                        Icons.privacy_tip_outlined,
                        'Kebijakan Privasi',
                        'Baca perlindungan data & privasi Anda',
                        isDark, titleColor, subtitleColor,
                        onTap: () => _showPrivacyPolicyModal(context, isDark),
                      ),
                      Divider(height: 1, color: divider, indent: 56),
                      _buildLinkRow(
                        Icons.description_outlined,
                        'Syarat & Ketentuan',
                        'Ketentuan penggunaan layanan aplikasi',
                        isDark, titleColor, subtitleColor,
                        onTap: () => _showTermsModal(context, isDark),
                      ),
                      Divider(height: 1, color: divider, indent: 56),
                      _buildLinkRow(
                        Icons.star_outline_rounded,
                        'Beri Rating Aplikasi',
                        'Dukung kami dengan ulasan terbaik di toko aplikasi',
                        isDark, titleColor, subtitleColor,
                        onTap: () => _launchUrl('https://play.google.com/store'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                Text(
                  '© 2026 M-Walletku. All rights reserved.',
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Dibuat dengan dedikasi untuk membantu finansialmu 🚀',
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      bool isDark, Color titleColor, Color subtitleColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F355A) : const Color(0xFFF0F5FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                size: 18,
                color: isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 11, color: subtitleColor)),
                Text(value,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: titleColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkRow(IconData icon, String label, String subtitle,
      bool isDark, Color titleColor, Color subtitleColor,
      {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1F355A) : const Color(0xFFF0F5FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  size: 18,
                  color: isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: titleColor)),
                  Text(subtitle,
                      style: TextStyle(fontSize: 11, color: subtitleColor)),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: subtitleColor, size: 18),
          ],
        ),
      ),
    );
  }
}
