import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../beranda/beranda.dart';
import '../services/api_service.dart';
import '../services/social_auth_service.dart';
import '../responsive_helper.dart';
import '../language(l10n)/app_localizations.dart';
import 'redirect_to_register.dart';
import 'forgot_password_page.dart';
import 'register_google.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  // [SECURITY] Rate Limiting — Brute Force Protection
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  static const int _maxAttempts = 5;
  static const int _lockoutMinutes = 5;

  // [SEC-04 FIX] Simpan email Remember Me di SecureStorage (terenkripsi), bukan SharedPreferences
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // [SECURITY] Progressive Delay
  int _delaySeconds = 0;
  Timer? _delayTimer;
  bool _showForgotHint = false;
  String? _loginErrorMsg;

  // ── Animasi Entrance ──
  late AnimationController _entranceController;
  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;
  late Animation<double> _panelFade;
  late Animation<Offset> _panelSlide;

  // ── Animasi Shake (error) ──
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  int _getProgressiveDelay(int attempts) {
    switch (attempts) {
      case 1: return 3;
      case 2: return 10;
      case 3: return 30;
      case 4: return 60;
      default: return 0;
    }
  }

  void _startProgressiveDelay(int seconds) {
    _delayTimer?.cancel();
    setState(() => _delaySeconds = seconds);
    _delayTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() {
        if (_delaySeconds > 0) {
          _delaySeconds--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Entrance animation
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _logoSlide = Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );
    _panelFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );
    _panelSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.2, 1.0, curve: Curves.easeOut)),
    );

    // Shake animation (untuk error)
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

    // Jalankan entrance saat halaman pertama kali muncul
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entranceController.forward();
      _loadLoginSecurityState(); // [F5 FIX] Restore state brute-force dari storage
      _loadSavedEmail(); // [UX FIX] Restore email jika Remember Me aktif
    });
  }

  // [SEC-04 FIX] Muat email tersimpan dari SecureStorage (terenkripsi)
  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final bool remember = prefs.getBool('remember_me') ?? false;
    // Baca dari SecureStorage, bukan SharedPreferences biasa
    final String? savedEmail = await _secureStorage.read(key: 'remember_me_email');
    if (remember && savedEmail != null && savedEmail.isNotEmpty && mounted) {
      setState(() {
        _rememberMe = true;
        _emailController.text = savedEmail;
      });
    }
  }

  // [F5 FIX] Muat state brute-force dari SharedPreferences
  Future<void> _loadLoginSecurityState() async {
    final prefs = await SharedPreferences.getInstance();
    final int saved = prefs.getInt('login_failed_attempts') ?? 0;
    final int lockoutTs = prefs.getInt('login_lockout_until') ?? 0;
    final DateTime? lockout = lockoutTs > 0
        ? DateTime.fromMillisecondsSinceEpoch(lockoutTs)
        : null;
    if (!mounted) return;
    setState(() {
      _failedAttempts = saved;
      _lockoutUntil = (lockout != null && lockout.isAfter(DateTime.now()))
          ? lockout
          : null;
    });
    // Jika masih dalam masa lockout, mulai countdown
    if (_lockoutUntil != null) {
      final secs = _lockoutUntil!.difference(DateTime.now()).inSeconds;
      if (secs > 0) _startProgressiveDelay(secs);
    }
  }

  // [F5 FIX] Simpan state brute-force ke SharedPreferences
  Future<void> _saveLoginSecurityState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('login_failed_attempts', _failedAttempts);
    await prefs.setInt(
      'login_lockout_until',
      _lockoutUntil?.millisecondsSinceEpoch ?? 0,
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _entranceController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!)) {
      final remaining = _lockoutUntil!.difference(DateTime.now()).inSeconds;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Akun sementara dikunci. Coba lagi dalam $remaining detik.'),
            backgroundColor: const Color(0xFFE74C3C),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    if (_delaySeconds > 0) {
      _shakeController.forward(from: 0.0);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tunggu $_delaySeconds detik sebelum mencoba lagi.'),
            backgroundColor: const Color(0xFFE67E22),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final String inputEmail = _emailController.text.trim();
      final String inputPassword = _passwordController.text;

      try {
        final result = await ApiService.login(inputEmail, inputPassword);
        final user = result['user'];
        final String role = (user != null ? user['role'] : 'user') ?? 'user';

        _delayTimer?.cancel();
        setState(() {
          _failedAttempts = 0;
          _lockoutUntil = null;
          _delaySeconds = 0;
          _showForgotHint = false;
          _loginErrorMsg = null;
        });
        // [F5 FIX] Reset state di storage setelah login sukses
        _saveLoginSecurityState();

        // [SEC-04 FIX] Simpan email ke SecureStorage (terenkripsi), flag remember_me tetap di SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        if (_rememberMe) {
          await _secureStorage.write(key: 'remember_me_email', value: inputEmail);
          await prefs.setBool('remember_me', true);
        } else {
          await _secureStorage.delete(key: 'remember_me_email');
          await prefs.setBool('remember_me', false);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(role == 'admin'
                  ? 'Login Admin berhasil! Selamat datang.'
                  : 'Login berhasil! Selamat datang kembali.'),
              backgroundColor: const Color(0xFF2ECC71),
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BerandaPage()),
          );
        }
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
            _saveLoginSecurityState(); // [F5 FIX] Persist lockout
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
            _saveLoginSecurityState(); // [F5 FIX] Persist failed attempts
          }
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    String? googleName;
    String? googleEmail;
    String? idToken;
    try {
      debugPrint('[LoginUI] Memulai _handleGoogleSignIn...');
      final googleData = await SocialAuthService.loginWithGoogle();

      if (googleData == null) {
        debugPrint('[LoginUI] googleData NULL (Pengguna batal pilih akun). Membatalkan alur.');
        return;
      }

      idToken = googleData['idToken']!;
      googleName = googleData['name'] ?? '';
      googleEmail = googleData['email'] ?? '';

      debugPrint('[LoginUI] Mengirim idToken ke ApiService.loginGoogleBackend...');
      final result = await ApiService.loginGoogleBackend(idToken);
      debugPrint('[LoginUI] Respons Backend: $result');

      // Cek jika backend mengembalikan status need_password (perlu pendaftaran/pembuatan password)
      if (result['status'] == 'need_password') {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RegisterGooglePage(
                idToken: idToken!,
                email: googleEmail ?? '',
                initialName: googleName ?? '',
              ),
            ),
          );
        }
        return;
      }

      final user = result['user'];
      final String role = (user != null ? user['role'] : 'user') ?? 'user';

      if (mounted) {
        if (role == 'admin') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login Google berhasil!'), backgroundColor: Color(0xFF2ECC71)),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()));
      }
    } catch (e, stackTrace) {
      debugPrint('[LoginUI] 💥 Exception tertangkap pada _handleGoogleSignIn: $e');
      debugPrint('[LoginUI] StackTrace:\n$stackTrace');

      final errorMsg = e.toString().toLowerCase();
      // HANYA alihkan ke Registrasi jika backend secara eksplisit menyatakan akun belum terdaftar
      if (errorMsg.contains('belum terdaftar') ||
          errorMsg.contains('tidak terdaftar') ||
          errorMsg.contains('akun anda belum terdaftar')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akun Google belum terdaftar. Silakan daftar terlebih dahulu.'),
              backgroundColor: Color(0xFFE67E22),
              duration: Duration(seconds: 2),
            ),
          );
          await Future.delayed(const Duration(milliseconds: 1200));
          if (mounted && idToken != null) {
            // Langsung buka RegisterGooglePage: nama & email sudah terisi otomatis!
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RegisterGooglePage(
                  idToken: idToken!,
                  email: googleEmail ?? '',
                  initialName: googleName ?? '',
                ),
              ),
            );
          } else if (mounted) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RedirectToRegisterPage()));
          }
        }
      } else if (errorMsg.contains('timeout') || errorMsg.contains('timeoutexception') ||
                 errorMsg.contains('future not completed') || errorMsg.contains('connection')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Server lambat merespons. Periksa koneksi internet dan coba lagi.'),
              backgroundColor: Color(0xFFE67E22),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          final rawError = e.toString().replaceAll('Exception: ', '');
          final isServerError = rawError.contains('/var/www') ||
              rawError.contains('storage/framework') ||
              rawError.contains('Failed to open stream');

          final displayError = isServerError
              ? 'Terjadi kendala pada server. Silakan coba beberapa saat lagi.'
              : rawError;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login Google gagal: $displayError'),
              backgroundColor: const Color(0xFFE74C3C),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);
    try {
      final fbToken = await SocialAuthService.loginWithFacebook();
      if (fbToken == null) { setState(() => _isLoading = false); return; }

      final result = await ApiService.loginFacebookBackend(fbToken);

      // Cek jika backend mengembalikan status need_password
      if (result['status'] == 'need_password') {
        if (mounted) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const RedirectToRegisterPage()));
        }
        return;
      }

      final user = result['user'];
      final String role = (user != null ? user['role'] : 'user') ?? 'user';

      if (mounted) {
        if (role == 'admin') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login Facebook berhasil!'), backgroundColor: Color(0xFF2ECC71)),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BerandaPage()));
      }
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('not found') || errorMsg.contains('belum terdaftar') ||
          errorMsg.contains('tidak ditemukan') || errorMsg.contains('register') || errorMsg.contains('404') ||
          errorMsg.contains('unauthenticated') || errorMsg.contains('user not found') ||
          errorMsg.contains('account not found') || errorMsg.contains('no account') ||
          errorMsg.contains('deleted') || errorMsg.contains('hapus') || errorMsg.contains('dihapus')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akun Facebook belum terdaftar. Silakan daftar terlebih dahulu.'),
              backgroundColor: Color(0xFFE67E22),
              duration: Duration(seconds: 2),
            ),
          );
          await Future.delayed(const Duration(milliseconds: 1800));
          if (mounted) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RedirectToRegisterPage()));
          }
        }
      } else if (errorMsg.contains('timeout') || errorMsg.contains('timeoutexception') ||
                 errorMsg.contains('future not completed') || errorMsg.contains('connection')) {
        // Timeout / koneksi lambat → tampilkan pesan khusus
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Server lambat merespons. Periksa koneksi internet dan coba lagi.'),
              backgroundColor: Color(0xFFE67E22),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login Facebook gagal. Silakan coba lagi.'),
              backgroundColor: const Color(0xFFE74C3C),
            ),
          );
        }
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
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final hPadding = ResponsiveHelper.horizontalPadding(context);
              final logoWidth = ResponsiveHelper.isTablet(context)
                  ? 280.0
                  : ResponsiveHelper.isLargePhone(context) ? 260.0 : 230.0;
              final titleFont = ResponsiveHelper.scaledFont(context, 22);
              final btnHeight = ResponsiveHelper.buttonHeight(context);
              final btnFont = ResponsiveHelper.scaledFont(context, 16);
              final l10n = AppLocalizations.of(context);

              return Column(
                children: [
                  // ── LOGO ATAS: fade + slide dari atas ──
                  SlideTransition(
                    position: _logoSlide,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: SizedBox(
                        height: constraints.maxHeight * 0.30,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/Logo/m_walletku_logo.png',
                                width: logoWidth,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Kelola keuanganmu dengan mudah',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.scaledFont(context, 13),
                                  color: const Color(0xCCFFFFFF),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── PANEL BAWAH: fade + slide dari bawah ──
                  Expanded(
                    child: SlideTransition(
                      position: _panelSlide,
                      child: FadeTransition(
                        opacity: _panelFade,
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                          ),
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: ResponsiveHelper.contentMaxWidth(context),
                                  minHeight: constraints.maxHeight * 0.70,
                                ),
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(hPadding, 28, hPadding, 24),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n?.loginButton ?? 'Masuk',
                                          style: TextStyle(
                                            fontSize: titleFont,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n?.welcomeMessage ?? 'Selamat datang kembali!',
                                          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                                        ),
                                        const SizedBox(height: 22),

                                        // ── Input Email ──
                                        _buildLabel('EMAIL'),
                                        const SizedBox(height: 7),
                                        TextFormField(
                                          controller: _emailController,
                                          style: const TextStyle(color: Colors.black87, fontSize: 14),
                                          keyboardType: TextInputType.emailAddress,
                                          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                                          validator: (value) {
                                            if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
                                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) return 'Masukkan email yang valid';
                                            return null;
                                          },
                                          decoration: _buildInputDecoration('nama@email.com'),
                                        ),
                                        const SizedBox(height: 18),

                                        // ── Input Password ──
                                        _buildLabel('PASSWORD'),
                                        const SizedBox(height: 7),

                                        // Shake wrapper untuk password field
                                        AnimatedBuilder(
                                          animation: _shakeAnimation,
                                          builder: (_, child) => Transform.translate(
                                            offset: Offset(_shakeAnimation.value, 0),
                                            child: child,
                                          ),
                                          child: TextFormField(
                                            controller: _passwordController,
                                            style: const TextStyle(color: Colors.black87, fontSize: 14),
                                            obscureText: _isObscure,
                                            validator: (value) {
                                              if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
                                              return null;
                                            },
                                            decoration: _buildInputDecoration('Masukkan password').copyWith(
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  _isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                                  color: Colors.grey.shade500,
                                                  size: 20,
                                                ),
                                                onPressed: () => setState(() => _isObscure = !_isObscure),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // ── Error message dengan AnimatedSwitcher ──
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 250),
                                          transitionBuilder: (child, animation) => SizeTransition(
                                            sizeFactor: animation,
                                            child: FadeTransition(opacity: animation, child: child),
                                          ),
                                          child: _loginErrorMsg != null
                                              ? Padding(
                                                  key: ValueKey(_loginErrorMsg),
                                                  padding: const EdgeInsets.only(top: 8, left: 2),
                                                  child: Row(
                                                    children: [
                                                      const Icon(Icons.error_outline, color: Color(0xFFE74C3C), size: 14),
                                                      const SizedBox(width: 5),
                                                      Expanded(
                                                        child: Text(
                                                          _loginErrorMsg!,
                                                          style: const TextStyle(fontSize: 12, color: Color(0xFFE74C3C)),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : const SizedBox.shrink(key: ValueKey('no-error')),
                                        ),

                                        // ── Ingat Saya & Lupa Password ──
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            InkWell(
                                              borderRadius: BorderRadius.circular(6),
                                              onTap: () => setState(() => _rememberMe = !_rememberMe),
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: Checkbox(
                                                        value: _rememberMe,
                                                        activeColor: const Color(0xFF03254C),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(4),
                                                        ),
                                                        side: BorderSide(color: Colors.grey.shade400, width: 1.2),
                                                        onChanged: (val) {
                                                          setState(() => _rememberMe = val ?? false);
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'Ingat Saya',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey.shade700,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.push(context,
                                                  MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
                                              },
                                              style: TextButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              ),
                                              child: const Text(
                                                'Lupa Password?',
                                                style: TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),

                                        // ── Hint lupa password ── (smooth expand/collapse)
                                        AnimatedSize(
                                          duration: const Duration(milliseconds: 280),
                                          curve: Curves.easeInOut,
                                          child: _showForgotHint
                                              ? Container(
                                                  margin: const EdgeInsets.only(bottom: 12),
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFFFF8E1),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: const Color(0xFFFFCA2C), width: 0.8),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      const Icon(Icons.lightbulb_outline, color: Color(0xFF856404), size: 16),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          'Lupa password? Gunakan fitur reset password.',
                                                          style: TextStyle(fontSize: 12, color: Colors.brown.shade700),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                        ),

                                        // ── Tombol Masuk ──
                                        SizedBox(
                                          width: double.infinity,
                                          height: btnHeight,
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            child: ElevatedButton(
                                              onPressed: (_isLoading || _delaySeconds > 0) ? null : _handleLogin,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: _delaySeconds > 0
                                                    ? Colors.grey.shade400
                                                    : const Color(0xFF03254C),
                                                disabledBackgroundColor: _delaySeconds > 0
                                                    ? Colors.grey.shade400
                                                    : const Color(0xFF03254C).withAlpha(180),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                elevation: 0,
                                              ),
                                              child: AnimatedSwitcher(
                                                duration: const Duration(milliseconds: 200),
                                                child: _isLoading
                                                    ? const SizedBox(
                                                        key: ValueKey('loading'),
                                                        width: 22,
                                                        height: 22,
                                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                                      )
                                                    : _delaySeconds > 0
                                                        ? Row(
                                                            key: const ValueKey('delay'),
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              const Icon(Icons.lock_clock, color: Colors.white70, size: 16),
                                                              const SizedBox(width: 6),
                                                              Text(
                                                                'Tunggu ${_delaySeconds}s...',
                                                                style: TextStyle(
                                                                  fontSize: btnFont - 1,
                                                                  fontWeight: FontWeight.bold,
                                                                  color: Colors.white70,
                                                                ),
                                                              ),
                                                            ],
                                                          )
                                                        : Text(
                                                            key: const ValueKey('masuk'),
                                                            l10n?.loginButton ?? 'Masuk',
                                                            style: TextStyle(
                                                              fontSize: btnFont,
                                                              fontWeight: FontWeight.bold,
                                                              color: Colors.white,
                                                              letterSpacing: 0.5,
                                                            ),
                                                          ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 22),

                                        // ── Divider Bergaya ──
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Container(
                                                height: 1,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [Colors.transparent, Colors.grey.shade300],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 12),
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                borderRadius: BorderRadius.circular(20),
                                                border: Border.all(color: Colors.grey.shade200),
                                              ),
                                              child: Text(
                                                'atau masuk dengan',
                                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                            Expanded(
                                              child: Container(
                                                height: 1,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [Colors.grey.shade300, Colors.transparent],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 18),

                                        // ── Tombol Sosial ──
                                        Row(
                                          children: [
                                            Expanded(child: _buildSocialButton(
                                              onPressed: _isLoading ? null : _handleGoogleSignIn,
                                              icon: Image.network(
                                                'https://developers.google.com/identity/images/g-logo.png',
                                                height: 18,
                                                errorBuilder: (context, error, stackTrace) => const Icon(
                                                  Icons.account_circle,
                                                  size: 18,
                                                  color: Color(0xFFEA4335),
                                                ),
                                              ),
                                              label: 'Google',
                                            )),
                                            const SizedBox(width: 14),
                                            Expanded(child: _buildSocialButton(
                                              onPressed: _isLoading ? null : _handleFacebookSignIn,
                                              icon: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 22),
                                              label: 'Facebook',
                                            )),
                                          ],
                                        ),
                                        const SizedBox(height: 26),

                                        // ── Link Daftar ──
                                        Center(
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Belum punya akun? ',
                                                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                                              ),
                                              GestureDetector(
                                                onTap: () => Navigator.push(context,
                                                  MaterialPageRoute(builder: (_) => const RedirectToRegisterPage())),
                                                child: const Text(
                                                  'Daftar Sekarang',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFFD35400),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 18),

                                        // ── Copyright ──
                                        Center(
                                          child: Text(
                                            '© 2026 M-Walletku',
                                            style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ── Widget Helpers ──

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.black45,
        letterSpacing: 0.5,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
      ),
    );
  }

  Widget _buildSocialButton({
    required VoidCallback? onPressed,
    required Widget icon,
    required String label,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.grey.shade200),
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
