import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import '../Login/login.dart';
import '../services/api_service.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../responsive_helper.dart';
import '../language(l10n)/app_localizations.dart';
import 'account.dart'; // Import halaman Akun Saya
import 'limit_anggaran.dart'; // Import halaman Limit Anggaran
import 'notifikasi_settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _userName = 'User';
  String _userEmail = 'user@wallet.com';
  String _userRole = 'user'; // Status role akun (free/premium)

  // State untuk avatar dinamis
  String _avatarType = 'default';
  int _avatarIndex = 0;
  String _avatarPath = '';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    
    String? savedName = prefs.getString('user_name');
    if (savedName == null || savedName.isEmpty) {
      savedName = prefs.getString('registered_name');
    }
    
    String? savedEmail = prefs.getString('user_email');
    if (savedEmail == null || savedEmail.isEmpty) {
      savedEmail = prefs.getString('registered_email');
    }

    String savedRole = prefs.getString('user_role') ?? 'user';
    
    // Logika downgrade otomatis jika masa Premium habis (1 bulan)
    if (savedRole == 'premium') {
      final String? expiryStr = prefs.getString('premium_expiry');
      if (expiryStr != null) {
        final DateTime expiryDate = DateTime.parse(expiryStr);
        if (DateTime.now().isAfter(expiryDate)) {
          savedRole = 'user';
          await prefs.setString('user_role', 'user');
          await prefs.remove('premium_expiry');
        }
      }
    }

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
      _userRole = savedRole;
      _avatarType = savedAvatarType ?? 'default';
      _avatarIndex = savedAvatarIndex ?? 0;
      _avatarPath = savedAvatarPath ?? '';
    });
  }

  void _showLanguageBottomSheet(BuildContext context, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final currentLangCode = languageNotifier.value.languageCode;
        final Color textColor = isDarkMode ? Colors.white : const Color(0xFF021B37);

        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.language_outlined, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                      const SizedBox(width: 8),
                      Text(
                        'Pilih Bahasa / Language',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: textColor),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Text('🇮🇩', style: TextStyle(fontSize: 24)),
                title: Text('Bahasa Indonesia', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                trailing: currentLangCode == 'id'
                    ? const Icon(Icons.check_circle, color: Color(0xFF2ECC71))
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  languageNotifier.value = const Locale('id');
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('app_language', 'id');
                },
              ),
              Divider(color: isDarkMode ? Colors.white12 : Colors.black12),
              ListTile(
                leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
                title: Text('English (Bahasa Inggris)', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                trailing: currentLangCode == 'en'
                    ? const Icon(Icons.check_circle, color: Color(0xFF2ECC71))
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  languageNotifier.value = const Locale('en');
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('app_language', 'en');
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final l10n = AppLocalizations.of(context);

    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        // Warna responsif tema
        final Color currentBgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
        final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
        final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
        final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);

        return Scaffold(
          backgroundColor: currentBgColor,
          body: Column(
            children: [
              // Header Profil
              Container(
                padding: EdgeInsets.only(
                  top: statusBarHeight + 24,
                  bottom: 30,
                  left: ResponsiveHelper.horizontalPadding(context),
                  right: ResponsiveHelper.horizontalPadding(context),
                ),
                decoration: BoxDecoration(
                  color: headerColor,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ResponsiveHelper.contentMaxWidth(context),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _showAvatarPickerModal,
                          child: Stack(
                            children: [
                              _buildAvatarWidget(
                                ResponsiveHelper.isTablet(context) ? 80.0 : 72.0,
                                ResponsiveHelper.isTablet(context) ? 48.0 : 42.0,
                                false,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2ECC71),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userName,
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.scaledFont(context, 18),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _userEmail,
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.scaledFont(context, 13),
                                  color: Colors.white.withAlpha(200),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  // Badge Status Akun
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _userRole == 'premium'
                                          ? const Color(0xFFF1C40F).withAlpha(40)
                                          : Colors.white24,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _userRole == 'premium'
                                            ? const Color(0xFFF1C40F)
                                            : Colors.white30,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          (_userRole == 'premium' || _userRole == 'admin') ? Icons.star : Icons.person_outline,
                                          color: (_userRole == 'premium' || _userRole == 'admin') ? const Color(0xFFF1C40F) : Colors.white,
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          (_userRole == 'premium' || _userRole == 'admin') ? 'PREMIUM MEMBER' : 'FREE ACCOUNT',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: (_userRole == 'premium' || _userRole == 'admin') ? const Color(0xFFF1C40F) : Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  
                                  // Tombol Aksi Simulasi Upgrade/Downgrade
                                  GestureDetector(
                                    onTap: () async {
                                      if (_userRole == 'premium' || _userRole == 'admin') {
                                        // Manual downgrade untuk keperluan testing
                                        final prefs = await SharedPreferences.getInstance();
                                        await prefs.setString('user_role', 'user');
                                        await prefs.remove('premium_expiry');
                                        await ApiService.updateUserRole('user');
                                        setState(() {
                                          _userRole = 'user';
                                        });
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Status akun dikembalikan ke: Free (Demo)'),
                                              backgroundColor: Color(0xFFE25822),
                                            ),
                                          );
                                        }
                                      } else {
                                        _showPremiumPricelistModal(context);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(30),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        (_userRole == 'premium' || _userRole == 'admin') ? 'Downgrade' : 'Upgrade',
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Menu Informasi Profil
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: ResponsiveHelper.contentMaxWidth(context),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.horizontalPadding(context),
                        ),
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
                                title: l10n?.myAccountTitle ?? 'Akun Saya',
                                subtitle: l10n?.myAccountSubtitle ?? 'Informasi data pribadi terdaftar',
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AkunSayaPage(),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadUserName();
                                  }
                                },
                                isDarkMode: isDarkMode,
                              ),
                              Divider(height: 1, color: dividerColor, indent: 56),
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
                              Divider(height: 1, color: dividerColor, indent: 56),
                              _buildProfileMenuItem(
                                icon: Icons.notifications_none_outlined,
                                title: l10n?.notificationTitle ?? 'Notifikasi',
                                subtitle: l10n?.notificationSubtitle ?? 'Pengaturan info dan pemberitahuan',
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
                              Divider(height: 1, color: dividerColor, indent: 56),
                              ValueListenableBuilder<Locale>(
                                valueListenable: languageNotifier,
                                builder: (context, currentLocale, child) {
                                  final String langSubtitle = currentLocale.languageCode == 'en'
                                      ? 'English (Bahasa Inggris)'
                                      : 'Bahasa Indonesia';

                                  return _buildProfileMenuItem(
                                    icon: Icons.language_outlined,
                                    title: l10n?.selectLanguageTitle ?? 'Pilih Bahasa',
                                    subtitle: langSubtitle,
                                    onTap: () => _showLanguageBottomSheet(context, isDarkMode),
                                    isDarkMode: isDarkMode,
                                  );
                                },
                              ),
                              Divider(height: 1, color: dividerColor, indent: 56),
                              _buildProfileMenuItem(
                                icon: Icons.dark_mode_outlined,
                                title: l10n?.appearanceTitle ?? 'Tampilan',
                                subtitle: isDarkMode ? (l10n?.darkMode ?? 'Mode Gelap') : (l10n?.lightMode ?? 'Mode Terang'),
                                trailing: IgnorePointer(
                                  child: Switch(
                                    value: isDarkMode,
                                    activeThumbColor: const Color(0xFF2ECC71),
                                    activeTrackColor: const Color(0xFF3498DB).withAlpha(100),
                                    onChanged: (_) {},
                                  ),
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
                                title: l10n?.securityStatusTitle ?? 'Status Keamanan',
                                subtitle: 'Perlindungan akun aktif',
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2ECC71).withAlpha(30),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    l10n?.securitySafe ?? 'Aman',
                                    style: const TextStyle(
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
                        const SizedBox(height: 12),

                        // Tombol Keluar Akun (Logout)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              // Panggil API logout backend (berjalan asinkron secara lokal)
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
                            icon: const Icon(
                              Icons.logout,
                              color: Color(0xFFE74C3C),
                              size: 20,
                            ),
                            label: Text(
                              l10n?.logoutTitle ?? 'Keluar Akun',
                              style: const TextStyle(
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
                        const SizedBox(height: 12),

                            // Tombol Hapus Akun
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: TextButton.icon(
                                onPressed: () {
                                  _showDeleteAccountDialog(context, isDarkMode);
                                },
                                icon: const Icon(
                                  Icons.delete_forever,
                                  color: Color(0xFFE74C3C),
                                  size: 20,
                                ),
                                label: const Text(
                                  'Hapus Akun',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFE74C3C),
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFE74C3C),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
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

  // Modal Konfirmasi Hapus Akun dengan Validasi Teks
  void _showDeleteAccountDialog(BuildContext context, bool isDarkMode) {
    final TextEditingController confirmController = TextEditingController();
    bool isConfirmEnabled = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFE74C3C),
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Hapus Akun',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tindakan ini permanen. Semua data akun dan informasi transaksi Anda akan dihapus sepenuhnya.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                      ),
                      children: const [
                        TextSpan(text: 'Ketik '),
                        TextSpan(
                          text: '"HAPUS"',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE74C3C),
                          ),
                        ),
                        TextSpan(text: ' untuk mengonfirmasi:'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: confirmController,
                    onChanged: (value) {
                      setDialogState(() {
                        isConfirmEnabled = value.trim() == 'HAPUS';
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Ketik HAPUS',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.white38 : Colors.grey.shade400,
                      ),
                      filled: true,
                      fillColor: isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDarkMode ? Colors.white24 : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    'Batal',
                    style: TextStyle(
                      color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isConfirmEnabled
                      ? () async {
                          Navigator.pop(dialogContext); // Tutup dialog konfirmasi

                          // Tampilkan loading saat menunggu backend
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE74C3C),
                              ),
                            ),
                          );

                          try {
                            // Hapus akun dari database backend dulu, baru clear lokal
                            await ApiService.deleteAccount();

                            if (!context.mounted) return;
                            Navigator.pop(context); // Tutup loading

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Akun Anda telah berhasil dihapus secara permanen.'),
                                backgroundColor: Color(0xFFE74C3C),
                                duration: Duration(seconds: 2),
                              ),
                            );

                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginPage()),
                              (route) => false,
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            Navigator.pop(context); // Tutup loading

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Gagal menghapus akun: ${e.toString().replaceAll("Exception: ", "")}',
                                ),
                                backgroundColor: const Color(0xFFE74C3C),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        }
                      : null, // Tombol mati jika input bukan 'HAPUS'
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE74C3C),
                    disabledBackgroundColor: isDarkMode ? Colors.white12 : Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Hapus Permanen',
                    style: TextStyle(
                      color: isConfirmEnabled ? Colors.white : Colors.grey.shade500,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Modal untuk memilih Avatar / Foto Profil dengan validasi Maksimal 5 MB
  void _showAvatarPickerModal() {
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
                        final bool isSelected =
                            _avatarType == 'preset' && _avatarIndex == idx;

                        return GestureDetector(
                          onTap: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setString('profile_avatar_type', 'preset');
                            await prefs.setInt('profile_avatar_index', idx);
                            setState(() {
                              _avatarType = 'preset';
                              _avatarIndex = idx;
                            });
                            setModalState(() {});
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: preset.backgroundColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2ECC71)
                                    : Colors.transparent,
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
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImageFromGallery();
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Pilih dari Galeri HP (Maks 5 MB)'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDarkMode ? Colors.white : const Color(0xFF03254C),
                        side: BorderSide(color: isDarkMode ? Colors.white38 : const Color(0xFF03254C)),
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

  // Pick Image dari galeri dengan validasi maksimal 5 MB
  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final File file = File(image.path);
      final int fileSizeInBytes = await file.length();
      final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB > 5.0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ukuran file terlalu besar (${fileSizeInMB.toStringAsFixed(1)} MB)! Maksimal 5 MB.',
            ),
            backgroundColor: const Color(0xFFE74C3C),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_avatar_type', 'file');
      await prefs.setString('profile_image_path', image.path);

      setState(() {
        _avatarType = 'file';
        _avatarPath = image.path;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui!'),
          backgroundColor: Color(0xFF2ECC71),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar dari galeri: $e'),
          backgroundColor: const Color(0xFFE74C3C),
        ),
      );
    }
  }

  // Helper widget untuk render avatar secara dinamis
  Widget _buildAvatarWidget(double size, double iconSize, bool hasBorder) {
    if (_avatarType == 'preset' &&
        _avatarIndex >= 0 &&
        _avatarIndex < presetAvatars.length) {
      final preset = presetAvatars[_avatarIndex];
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: preset.backgroundColor,
          shape: BoxShape.circle,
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
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: Image.file(
            File(_avatarPath),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildDefaultPersonIcon(size, iconSize, hasBorder),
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
      decoration: const BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: iconSize,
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

  void _showPremiumPricelistModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1C40F).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, color: Color(0xFFF1C40F), size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'M-Walletku Premium',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kelola keuangan lebih pintar dengan AI tanpa batas!',
                style: TextStyle(fontSize: 13, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF03254C), Color(0xFF0A3D78)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF03254C).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                ),
                child: const Column(
                  children: [
                    Text(
                      'Rp 36.000',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '/ Bulan',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 15x per hari'),
              const SizedBox(height: 12),
              _buildFeatureItem(Icons.document_scanner_outlined, 'Fitur eksklusif pindai Struk Otomatis'),
              const SizedBox(height: 12),
              _buildFeatureItem(Icons.analytics_outlined, 'Tidak ada iklan & Laporan lanjutan'),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final String rawUrl = ApiService.baseUrl.replaceAll('/api', '');
                    final Uri whatsappUrl = Uri.parse('$rawUrl/premium/whatsapp');
                    
                    // Base64 Obfuscated link: 'https://wa.me/6281230796613?text=Halo%20Admin%20M-Walletku%2C%20saya%20tertarik%20untuk%20mengaktifkan%20status%20akun%20Premium.'
                    final String obfuscatedUrl = utf8.decode(base64.decode(
                      'aHR0cHM6Ly93YS5tZS82MjgxMjMwNzk2NjEzP3RleHQ9SGFsbyUyMEFkbWluJTIwTS1XYWxsZXRrdSUyQyUyMHNheWElMjB0ZXJ0YXJpayUyMHVudHVrJTIwbWVuZ2FrdGlma2FuJTIwc3RhdHVzJTIwYWt1biUyMFByZW1pdW0u'
                    ));
                    final Uri fallbackWaUrl = Uri.parse(obfuscatedUrl);

                    try {
                      if (await canLaunchUrl(whatsappUrl)) {
                        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
                      } else {
                        await launchUrl(fallbackWaUrl, mode: LaunchMode.externalApplication);
                      }
                    } catch (e) {
                      try {
                        await launchUrl(fallbackWaUrl, mode: LaunchMode.externalApplication);
                      } catch (err) {
                        if (context.mounted) {
                          // Obfuscated phone number '6281230796613'
                          final String obfuscatedPhone = utf8.decode(base64.decode('NjI4MTIzMDc5NjYxMw=='));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Tidak dapat membuka WhatsApp. Silakan hubungi admin di $obfuscatedPhone')),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1C40F),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: Color(0xFF03254C), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Aktifkan Premium Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03254C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Nanti Saja', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF03254C), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
          ),
        ),
      ],
    );
  }
}
