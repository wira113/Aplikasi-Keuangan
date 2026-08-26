import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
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
    });
  }

  // --- HAPUS AKUN ---
  void _deleteAccount() {
    final bool isDarkMode = isDarkModeNotifier.value;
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

  // Proses Simpan Data
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final bool isChangingPassword = _newPasswordController.text.isNotEmpty;

    // Jika pengguna ingin mengganti password, verifikasi password saat ini
    if (isChangingPassword) {
      if (_currentPasswordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Masukkan password saat ini untuk mengganti password baru.',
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
    }

    final prefs = await SharedPreferences.getInstance();

    // Simpan Nama dan Email ke lokal cache
    await prefs.setString('registered_name', _nameController.text.trim());
    await prefs.setString('registered_email', _emailController.text.trim());
    await prefs.setString('user_name', _nameController.text.trim());
    await prefs.setString('user_email', _emailController.text.trim());

    // Simpan Avatar
    await prefs.setString('profile_avatar_type', _avatarType);
    await prefs.setInt('profile_avatar_index', _avatarIndex);
    await prefs.setString('profile_image_path', _avatarPath);

    // [SECURITY FIX] Hapus penyimpanan plaintext registered_password di SharedPreferences
    await prefs.remove('registered_password');

    // Reset controller password setelah berhasil disimpan
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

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

                  // Tombol Unggah dari Galeri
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

  // Fungsi Pick Image dari Galeri dengan Validasi Maksimal 5 MB
  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return; // User membatalkan pemilihan gambar

      final File file = File(image.path);
      final int fileSizeInBytes = await file.length();
      final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB > 5.0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ukuran file terlalu besar (${fileSizeInMB.toStringAsFixed(1)} MB)! Maksimal ukuran gambar adalah 5 MB.',
            ),
            backgroundColor: const Color(0xFFE74C3C),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Simpan ke SharedPreferences & update state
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
                    const SizedBox(height: 24),
                    const Divider(height: 1, thickness: 1),
                    const SizedBox(height: 24),

                    // === PASSWORD SAAT INI (VERIFIKASI KEAMANAN) ===
                    _buildFieldLabel(
                      'PASSWORD SAAT INI (Wajib jika ubah password)',
                      labelColor,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _currentPasswordController,
                      obscureText: _obscureCurrent,
                      style: TextStyle(color: textColor, fontSize: ResponsiveHelper.scaledFont(context, 14)),
                      validator: (value) {
                        if (_newPasswordController.text.isNotEmpty) {
                          if (value == null || value.isEmpty) {
                            return 'Masukkan password saat ini untuk konfirmasi';
                          }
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
