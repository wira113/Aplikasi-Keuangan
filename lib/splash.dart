import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Login/login.dart';
import 'beranda/beranda.dart';
import 'terms_and_privacy_consent_page.dart';

class SplashScreen extends StatefulWidget {
  final bool isLoggedIn;
  final String userRole;

  const SplashScreen({
    super.key,
    required this.isLoggedIn,
    required this.userRole,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Inisialisasi animasi logo fade & scale
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    // Delay 2 detik sebelum navigasi
    Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final bool hasAcceptedTerms = prefs.getBool('has_accepted_terms_v1') ?? false;

      if (!mounted) return;

      Widget targetPage;
      if (!hasAcceptedTerms) {
        targetPage = TermsAndPrivacyConsentPage(
          isLoggedIn: widget.isLoggedIn,
          userRole: widget.userRole,
        );
      } else {
        targetPage = widget.isLoggedIn && widget.userRole != 'admin'
            ? const BerandaPage()
            : const LoginPage();
      }

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => targetPage,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache logo agar langsung di-load GPU tanpa lag/kedip
    precacheImage(const AssetImage('assets/Logo/m_walletku_logo.png'), context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03254C),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // Logo Utama dengan Animasi Smooth
            ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Image.asset(
                  'assets/Logo/m_walletku_logo.png',
                  width: 220,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Subtitle
            FadeTransition(
              opacity: _fadeAnimation,
              child: const Text(
                'Kelola keuanganmu dengan mudah',
                style: TextStyle(
                  color: Color(0xCCFFFFFF),
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const Spacer(),
            // Indikator Loading di Bawah
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}