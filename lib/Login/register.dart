import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../responsive_helper.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isObscureConfirm = true;
  bool _isLoading = false;

  // Controller input teks
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Aksi pendaftaran akun baru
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

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(
          0xFF03254C,
        ), // Latar belakang biru navy bagian atas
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
                                width: ResponsiveHelper.isTablet(context)
                                    ? 240.0
                                    : ResponsiveHelper.isLargePhone(context)
                                    ? 220.0
                                    : 200.0,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Mulai kelola keuanganmu sekarang!',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.scaledFont(
                                    context,
                                    13,
                                  ),
                                  color: const Color(0xCCFFFFFF),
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
                            padding: EdgeInsets.fromLTRB(0, 30, 0, 20),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: ResponsiveHelper.contentMaxWidth(
                                    context,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        ResponsiveHelper.horizontalPadding(
                                          context,
                                        ),
                                  ),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Daftar Akun Baru',
                                          style: TextStyle(
                                            fontSize:
                                                ResponsiveHelper.scaledFont(
                                                  context,
                                                  22,
                                                ),
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 24),

                                        const Text(
                                          'NAMA LENGKAP',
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
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                          keyboardType: TextInputType.text,
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Nama tidak boleh kosong';
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                            hintText:
                                                'Masukkan nama lengkap Anda',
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
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade200,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: const BorderSide(
                                                color: Color(0xFF03254C),
                                                width: 1.5,
                                              ),
                                            ),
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
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.deny(
                                              RegExp(r'\s'),
                                            ), // Mencegah input spasi
                                          ],
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Email tidak boleh kosong';
                                            }
                                            final emailRegex = RegExp(
                                              r'^[^@]+@[^@]+\.[^@]+$',
                                            );
                                            if (!emailRegex.hasMatch(
                                              value.trim(),
                                            )) {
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
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 16,
                                                ),
                                            filled: true,
                                            fillColor: Colors.grey.shade50,
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade200,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                          obscureText: _isObscure,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Password tidak boleh kosong';
                                            }
                                            if (value.length < 8) {
                                              return 'Password minimal 8 karakter';
                                            }
                                            if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
                                              return 'Harus ada minimal 1 huruf kapital';
                                            }
                                            if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) {
                                              return 'Harus ada minimal 1 angka';
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                            hintText: 'Masukkan password',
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
                                                    ? Icons
                                                          .visibility_off_outlined
                                                    : Icons.visibility_outlined,
                                                color: Colors.grey.shade600,
                                                size: 20,
                                              ),
                                              onPressed: () => setState(
                                                () => _isObscure = !_isObscure,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade200,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                          controller:
                                              _confirmPasswordController,
                                          style: const TextStyle(
                                            color: Colors.black87,
                                          ),
                                          obscureText: _isObscureConfirm,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Konfirmasi password tidak boleh kosong';
                                            }
                                            if (value !=
                                                _passwordController.text) {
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
                                                    ? Icons
                                                          .visibility_off_outlined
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
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade200,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: const BorderSide(
                                                color: Color(0xFF03254C),
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 30),

                                        // Tombol Daftar
                                        SizedBox(
                                          width: double.infinity,
                                          height: 52,
                                          child: ElevatedButton(
                                            onPressed: _isLoading
                                                ? null
                                                : _handleRegister,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFFD35400,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child:
                                                        CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                  )
                                                : const Text(
                                                    'Daftar Sekarang',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white,
                                                      letterSpacing: 0.5,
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
