import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../services/social_auth_service.dart';
import '../beranda/beranda.dart';
import '../responsive_helper.dart';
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
      debugPrint('[RegisterUI] Memulai _handleGoogleSignUp...');
      final googleData = await SocialAuthService.loginWithGoogle();
      
      if (googleData == null) {
        debugPrint('[RegisterUI] googleData NULL (Pengguna batal pilih akun).');
        setState(() => _isLoading = false);
        return;
      }

      final idToken = googleData['idToken']!;
      final googleName = googleData['name'] ?? '';
      final googleEmail = googleData['email'] ?? '';

      debugPrint('[RegisterUI] Mengirim idToken mode register ke backend...');
      final result = await ApiService.loginGoogleBackend(idToken, mode: 'register');
      debugPrint('[RegisterUI] Respons Backend: $result');
      
      // Jika status adalah need_password, arahkan ke halaman RegisterGooglePage
      if (result['status'] == 'need_password') {
        setState(() => _isLoading = false);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RegisterGooglePage(
                idToken: idToken,
                email: result['email'] ?? googleEmail,
                initialName: result['name'] ?? googleName,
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
    } catch (e, stackTrace) {
      debugPrint('[RegisterUI] 💥 Exception pada _handleGoogleSignUp: $e');
      debugPrint('[RegisterUI] StackTrace:\n$stackTrace');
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
              final hPadding = ResponsiveHelper.horizontalPadding(context);
              final btnHeight = ResponsiveHelper.buttonHeight(context);
              final logoWidth = ResponsiveHelper.isTablet(context) ? 240.0 : ResponsiveHelper.isLargePhone(context) ? 220.0 : 200.0;
              final titleFont = ResponsiveHelper.scaledFont(context, 22);
              final bodyFont = ResponsiveHelper.scaledFont(context, 14);
              final btnFont = ResponsiveHelper.scaledFont(context, 15);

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
                                width: logoWidth,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Mulai kelola keuanganmu sekarang!',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.scaledFont(context, 13),
                                  color: const Color(0xCCFFFFFF),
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
                            padding: EdgeInsets.fromLTRB(0, 30, 0, 20),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: ResponsiveHelper.contentMaxWidth(context),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: hPadding),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Daftar Akun Baru',
                                        style: TextStyle(
                                          fontSize: titleFont,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        'Silakan pilih metode pendaftaran Anda di bawah:',
                                        style: TextStyle(
                                          fontSize: bodyFont,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      SizedBox(
                                        width: double.infinity,
                                        height: btnHeight,
                                        child: OutlinedButton.icon(
                                          onPressed: _isLoading ? null : _handleGoogleSignUp,
                                          icon: Image.network(
                                            'https://developers.google.com/identity/images/g-logo.png',
                                            height: 20,
                                            errorBuilder: (context, error, stackTrace) => const Icon(
                                              Icons.account_circle,
                                              size: 20,
                                              color: Color(0xFFEA4335),
                                            ),
                                          ),
                                          label: Text(
                                            'Daftar dengan Google',
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: btnFont,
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
                                        height: btnHeight,
                                        child: OutlinedButton.icon(
                                          onPressed: _isLoading ? null : _handleFacebookSignUp,
                                          icon: const Icon(
                                            Icons.facebook,
                                            color: Color(0xFF1877F2),
                                            size: 24,
                                          ),
                                          label: Text(
                                            'Daftar dengan Facebook',
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: btnFont,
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
                                        height: btnHeight,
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
                                          label: Text(
                                            'Buat Akun Baru',
                                            style: TextStyle(
                                              fontSize: btnFont,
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
