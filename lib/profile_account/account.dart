import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../responsive_helper.dart';
import '../services/api_service.dart';
import '../Login/login.dart';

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
  PresetAvatar(
    index: 0,
    icon: Icons.face,
    backgroundColor: Color(0xFFE8F8F5),
    foregroundColor: Color(0xFF16A085),
  ),
  PresetAvatar(
    index: 1,
    icon: Icons.face_retouching_natural,
    backgroundColor: Color(0xFFEBF5FB),
    foregroundColor: Color(0xFF2980B9),
  ),
  PresetAvatar(
    index: 2,
    icon: Icons.sentiment_very_satisfied,
    backgroundColor: Color(0xFFFEF9E7),
    foregroundColor: Color(0xFFF1C40F),
  ),
  PresetAvatar(
    index: 3,
    icon: Icons.pets,
    backgroundColor: Color(0xFFFDF2E9),
    foregroundColor: Color(0xFFD35400),
  ),
  PresetAvatar(
    index: 4,
    icon: Icons.sports_esports,
    backgroundColor: Color(0xFFF5EEF8),
    foregroundColor: Color(0xFF8E44AD),
  ),
  PresetAvatar(
    index: 5,
    icon: Icons.brush,
    backgroundColor: Color(0xFFFDEDEC),
    foregroundColor: Color(0xFFC0392B),
  ),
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
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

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

  // Detail Info Akun Tambahan
  String _userRole = 'user';
  String _createdAtStr = '';
  String _lastLoginAtStr = '';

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
      _nameController.text = prefs.getString('user_name') ?? prefs.getString('registered_name') ?? 'User';
      _emailController.text =
          prefs.getString('user_email') ?? prefs.getString('registered_email') ?? 'user@wallet.com';
      _savedPassword = prefs.getString('registered_password') ?? 'user123';

      _avatarType = prefs.getString('profile_avatar_type') ?? 'default';
      _avatarIndex = prefs.getInt('profile_avatar_index') ?? 0;
      _avatarPath = prefs.getString('profile_image_path') ?? '';

      _userRole = prefs.getString('user_role') ?? 'user';
      _createdAtStr = prefs.getString('user_created_at') ?? 'Hari ini';
      _lastLoginAtStr = prefs.getString('user_last_login_at') ?? 'Baru saja';
    });
  }

  // --- HAPUS AKUN ---
  Future<void> _deleteAccount() async {
    // Dialog konfirmasi pertama
    final bool? firstConfirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFE74C3C), size: 26),
            SizedBox(width: 10),
            Text('Hapus Akun', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Semua data Anda (transaksi, profil, dll) akan dihapus permanen dan TIDAK BISA dikembalikan.\n\nApakah Anda yakin ingin menghapus akun ini?',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE74C3C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Ya, Lanjutkan'),
          ),
        ],
      ),
    );

    if (firstConfirm != true || !mounted) return;

    // Dialog konfirmasi kedua — ketik 'HAPUS'
    final TextEditingController confirmController = TextEditingController();
    final bool? finalConfirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Konfirmasi Terakhir',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE74C3C)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ketik HAPUS untuk melanjutkan:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmController,
                onChanged: (_) => setDialogState(() {}),
                decoration: InputDecoration(
                  hintText: 'HAPUS',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: confirmController.text == 'HAPUS'
                  ? () => Navigator.pop(ctx, true)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE74C3C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Hapus Permanen'),
            ),
          ],
        ),
      ),
    );
    confirmController.dispose();

    if (finalConfirm != true || !mounted) return;

    // Proses hapus akun
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: Color(0xFFE74C3C)),
        ),
      );

      await ApiService.deleteAccount();

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // Tutup loading
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun berhasil dihapus.'),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // Tutup loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFE74C3C),
          ),
        );
      }
    }
  }

  // Proses Simpan Data
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    // Verifikasi password saat ini harus cocok dengan database/SP
    if (_currentPasswordController.text != _savedPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Password saat ini salah! Perubahan tidak dapat disimpan.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFE74C3C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 4,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // Simpan Nama dan Email
    await prefs.setString('registered_name', _nameController.text.trim());
    await prefs.setString('registered_email', _emailController.text.trim());
    await prefs.setString('user_name', _nameController.text.trim());
    await prefs.setString('user_email', _emailController.text.trim());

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
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Profil berhasil diperbarui!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF2ECC71),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 4,
          duration: const Duration(seconds: 3),
        ),
      );
      Navigator.pop(
        context,
        true,
      ); // Kirim 'true' agar halaman Profil me-refresh data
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
                        final bool isSelected =
                            _avatarType == 'preset' && _avatarIndex == idx;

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
        content: Text(
          'Catatan: Silakan pasang plugin `image_picker` di pubspec.yaml terlebih dahulu untuk memilih file gambar dari galeri.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  // Builder Widget Avatar Tampilan
  Widget _buildAvatarView() {
    if (_avatarType == 'preset' &&
        _avatarIndex >= 0 &&
        _avatarIndex < presetAvatars.length) {
      final preset = presetAvatars[_avatarIndex];
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: preset.backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(preset.icon, color: preset.foregroundColor, size: 56),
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
      child: Icon(Icons.person, color: Colors.grey.shade500, size: 56),
    );
  }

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

                    // === EMAIL ===
                    _buildFieldLabel('EMAIL', labelColor),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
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

                    // === CARD INFORMASI KEANGGOTAAN & AKTIVITAS ===
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: fieldColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDarkMode ? const Color(0xFF1E3A5F) : Colors.grey.shade300,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Role Akun:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: labelColor,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _userRole == 'admin'
                                      ? Colors.purple.withValues(alpha: 0.15)
                                      : (_userRole == 'premium'
                                          ? Colors.amber.withValues(alpha: 0.15)
                                          : Colors.blue.withValues(alpha: 0.15)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _userRole.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _userRole == 'admin'
                                        ? Colors.purple
                                        : (_userRole == 'premium' ? Colors.amber.shade800 : Colors.blue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text('Tanggal Daftar: ', style: TextStyle(fontSize: 12, color: labelColor)),
                              Text(
                                _createdAtStr.isEmpty ? 'Hari ini' : _createdAtStr,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text('Login Terbaru: ', style: TextStyle(fontSize: 12, color: labelColor)),
                              Text(
                                _lastLoginAtStr.isEmpty ? 'Baru saja' : _lastLoginAtStr,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Masukkan password saat ini untuk memverifikasi';
                        }
                        return null;
                      },
                      decoration:
                          _buildInputDecoration(
                            'Masukkan password Anda saat ini',
                            fieldColor,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureCurrent
                                    ? Icons.visibility_off
                                    : Icons.visibility,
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
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
                      validator: (value) {
                        if (value != null && value.isNotEmpty && value.length < 6) {
                          return 'Password baru minimal 6 karakter';
                        }
                        return null;
                      },
                      decoration:
                          _buildInputDecoration(
                            'Ketik password baru jika ingin mengubah',
                            fieldColor,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureNew
                                    ? Icons.visibility_off
                                    : Icons.visibility,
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
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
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
                      decoration:
                          _buildInputDecoration(
                            'Konfirmasi password baru',
                            fieldColor,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility,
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
                        child: Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Tombol Simpan Perubahan ──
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
                        child: Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Zona Berbahaya: Hapus Akun ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE74C3C).withAlpha(80)),
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFE74C3C).withAlpha(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Color(0xFFE74C3C), size: 18),
                              SizedBox(width: 6),
                              Text(
                                'Zona Berbahaya',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE74C3C),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Menghapus akun akan menghapus semua data secara permanen dan tidak bisa dikembalikan.',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: _deleteAccount,
                              icon: const Icon(Icons.delete_forever_rounded, size: 18, color: Color(0xFFE74C3C)),
                              label: const Text(
                                'Hapus Akun Saya',
                                style: TextStyle(
                                  color: Color(0xFFE74C3C),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFE74C3C)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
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
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      filled: true,
      fillColor: fillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.withAlpha(40)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF03254C), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
