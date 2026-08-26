import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'Login/login.dart';
import 'beranda/beranda.dart';

class TermsAndPrivacyConsentPage extends StatefulWidget {
  final bool isLoggedIn;
  final String userRole;

  const TermsAndPrivacyConsentPage({
    super.key,
    required this.isLoggedIn,
    required this.userRole,
  });

  @override
  State<TermsAndPrivacyConsentPage> createState() => _TermsAndPrivacyConsentPageState();
}

class _TermsAndPrivacyConsentPageState extends State<TermsAndPrivacyConsentPage> {
  bool _isAccepted = false;
  int _selectedTab = 0; // 0: Syarat & Ketentuan, 1: Kebijakan Privasi

  void _exitApp() {
    if (Platform.isAndroid) {
      SystemNavigator.pop();
    } else {
      exit(0);
    }
  }

  Future<void> _acceptTermsAndProceed() async {
    if (!_isAccepted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_accepted_terms_v1', true);

    if (!mounted) return;

    Widget targetPage = widget.isLoggedIn && widget.userRole != 'admin'
        ? const BerandaPage()
        : const LoginPage();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = isDarkModeNotifier.value;
    final Color bgColor = isDark ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardBg = isDark ? const Color(0xFF13223C) : Colors.white;
    final Color titleColor = isDark ? Colors.white : const Color(0xFF03254C);
    final Color subtitleColor = isDark ? Colors.white70 : Colors.black87;
    final Color accentColor = isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C);
    final Color borderColor = isDark ? Colors.white.withAlpha(25) : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 60 : 15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accentColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.gavel_rounded,
                        color: accentColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang di M-Walletku',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Harap baca dan setujui ketentuan layanan & kebijakan privasi kami sebelum menggunakan aplikasi.',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.grey.shade600,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab Switcher (Syarat & Ketentuan vs Kebijakan Privasi)
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 0 ? accentColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Syarat & Ketentuan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 0
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.grey.shade700),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 1 ? accentColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Kebijakan Privasi',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 1
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.grey.shade700),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Scrollable Legal Content Area
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: RawScrollbar(
                    thumbColor: accentColor.withAlpha(120),
                    radius: const Radius.circular(8),
                    thickness: 4,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _selectedTab == 0
                            ? _buildTermsContent(isDark, titleColor, subtitleColor)
                            : _buildPrivacyContent(isDark, titleColor, subtitleColor),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Checkbox Persetujuan
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isAccepted
                        ? const Color(0xFF2ECC71)
                        : (isDark ? Colors.white.withAlpha(30) : Colors.grey.shade300),
                    width: _isAccepted ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isAccepted,
                      activeColor: const Color(0xFF2ECC71),
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _isAccepted = val ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isAccepted = !_isAccepted;
                          });
                        },
                        child: Text(
                          'Saya telah membaca dan menyetujui Syarat & Ketentuan serta Kebijakan Privasi M-Walletku.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: titleColor,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Action Buttons (Tolak vs Ya, Saya Mengerti)
              Row(
                children: [
                  // Button Tolak (Keluar dari aplikasi)
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _exitApp,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE74C3C),
                          side: const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tolak',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE74C3C),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Button Ya, Saya Mengerti & Setuju
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isAccepted ? _acceptTermsAndProceed : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          disabledBackgroundColor: isDark ? Colors.white12 : Colors.grey.shade300,
                          elevation: _isAccepted ? 2 : 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Ya, Saya Mengerti',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _isAccepted ? Colors.white : Colors.grey.shade500,
                          ),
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
    );
  }

  Widget _buildTermsContent(bool isDark, Color titleColor, Color subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('1. Ketentuan Penggunaan Layanan', titleColor),
        _buildSectionBody(
          'M-Walletku adalah aplikasi manajemen keuangan pribadi yang disediakan untuk membantu Anda mencatat transaksi, mengelola anggaran harian, dan merencanakan keuangan. Dengan mengakses aplikasi ini, Anda setuju untuk menggunakannya secara bijak dan tidak menyalahgunakan layanan untuk tindakan ilegal.',
          subtitleColor,
        ),
        _buildSectionTitle('2. Akun & Keamanan Pengguna', titleColor),
        _buildSectionBody(
          'Anda bertanggung jawab atas kerahasiaan informasi akun dan kata sandi Anda. M-Walletku tidak bertanggung jawab atas kerugian yang disebabkan oleh kelalaian pengguna dalam menjaga akses akun.',
          subtitleColor,
        ),
        _buildSectionTitle('3. Penggunaan Fitur Kecerdasan Buatan (AI)', titleColor),
        _buildSectionBody(
          'Aplikasi dilengkapi fitur AI (Tanya AI & Scan Struk Belanja) untuk memberikan analisis finansial otomatis. Rekomendasi keuangan dari AI bersifat informatif dan bukan merupakan nasihat investasi atau hukum resmi.',
          subtitleColor,
        ),
        _buildSectionTitle('4. Pembatasan Tanggung Jawab', titleColor),
        _buildSectionBody(
          'Kami berkomitmen memberikan layanan terbaik dan minim kendala. Namun, M-Walletku tidak menjamin bahwa layanan bebas dari kelambatan akibat gangguan jaringan internet eksternal.',
          subtitleColor,
        ),
        _buildSectionTitle('5. Perubahan Ketentuan', titleColor),
        _buildSectionBody(
          'Ketentuan ini dapat diperbarui sewaktu-waktu sesuai pengembangan fitur aplikasi. Perubahan signifikan akan diinfokan secara transparan melalui aplikasi.',
          subtitleColor,
        ),
      ],
    );
  }

  Widget _buildPrivacyContent(bool isDark, Color titleColor, Color subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('1. Perlindungan & Kerahasiaan Data', titleColor),
        _buildSectionBody(
          'Privasi dan keamanan data finansial Anda adalah prioritas utama M-Walletku. Data pribadi Anda dienkripsi dan tidak akan pernah dijual atau dibagikan kepada pihak pengiklan mana pun.',
          subtitleColor,
        ),
        _buildSectionTitle('2. Data yang Kami Kumpulkan', titleColor),
        _buildSectionBody(
          '• Data Profil: Nama, alamat email, dan foto profil.\n'
          '• Data Transaksi: Catatan pemasukan, pengeluaran, kategori, nominal, dan target tabungan.\n'
          '• Struk & Gambar: Foto struk yang Anda unggah hanya digunakan untuk ekstraksi OCR otomatis.',
          subtitleColor,
        ),
        _buildSectionTitle('3. Keamanan Enkripsi (HTTPS/TLS)', titleColor),
        _buildSectionBody(
          'Seluruh komunikasi data antara aplikasi mobile dan server backend dilindungi dengan enkripsi standar HTTPS/TLS serta token otentikasi aman (Sanctum/Secure Storage).',
          subtitleColor,
        ),
        _buildSectionTitle('4. Kendali Penuh & Penghapusan Akun', titleColor),
        _buildSectionBody(
          'Anda memiliki hak penuh atas data Anda. Anda dapat memperbarui profil atau menghapus akun beserta seluruh data transaksi Anda secara permanen kapan saja melalui menu "Akun Saya > Hapus Akun".',
          subtitleColor,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSectionBody(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          height: 1.45,
        ),
      ),
    );
  }
}