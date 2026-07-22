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
      // 1. Selalu hapus cache sesi sebelumnya agar pemilih akun selalu muncul
      await _googleSignIn.signOut();

      // 2. Trigger proses login Google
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
        return accessToken?.token;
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
