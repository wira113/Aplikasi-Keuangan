import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class SocialAuthService {
  // Web Client ID dari google-services.json (client_type: 3)
  static const String _webClientId =
      '301312367062-etgbtbjo0mrboqiiqejc2nd2qr22t57d.apps.googleusercontent.com';

  // [FIX] Inisialisasi GoogleSignIn wajib menyertakan serverClientId untuk Android idToken
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: _webClientId,
    scopes: ['email', 'profile'],
  );

  // --- LOGIN DENGAN GOOGLE ---
  // Mengembalikan Map berisi 'idToken', 'name', 'email'
  // atau null jika pengguna membatalkan
  static Future<Map<String, String>?> loginWithGoogle() async {
    try {
      debugPrint('[GoogleAuth] 1. Memulai proses Google Sign-In...');

      // 1. Selalu hapus cache sesi sebelumnya agar pemilih akun selalu muncul
      await _googleSignIn.signOut();
      debugPrint('[GoogleAuth] 2. Cache sesi sebelumnya berhasil dibersihkan.');

      // 2. Trigger proses login Google
      debugPrint('[GoogleAuth] 3. Menampilkan dialog pemilih akun Google...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint('[GoogleAuth] ⚠️ Pengguna membatalkan dialog login Google (googleUser == null).');
        return null;
      }

      debugPrint('[GoogleAuth] 4. Akun dipilih: ${googleUser.email} (${googleUser.displayName})');

      // 3. Ambil token otorisasi
      debugPrint('[GoogleAuth] 5. Mengambil GoogleSignInAuthentication...');
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      debugPrint('[GoogleAuth] 6. accessToken: ${googleAuth.accessToken != null ? "TERSEDIA" : "KOSONG"}');
      debugPrint('[GoogleAuth] 7. idToken: ${googleAuth.idToken != null ? "TERSEDIA (${googleAuth.idToken!.substring(0, 15)}...)" : "KOSONG (NULL)"}');

      if (googleAuth.idToken == null || googleAuth.idToken!.isEmpty) {
        throw Exception(
            'Google Sign-In berhasil tetapi idToken bernilai NULL. Pastikan serverClientId terkonfigurasi dengan benar.');
      }

      // Kembalikan data lengkap: token + info profil
      return {
        'idToken': googleAuth.idToken!,
        'name': googleUser.displayName ?? '',
        'email': googleUser.email,
      };
    } catch (e, stackTrace) {
      debugPrint('[GoogleAuth] 💥 ERROR pada loginWithGoogle: $e');
      debugPrint('[GoogleAuth] StackTrace:\n$stackTrace');
      throw Exception('Gagal melakukan login Google: $e');
    }
  }

  // --- LOGIN DENGAN FACEBOOK ---
  static Future<String?> loginWithFacebook() async {
    try {
      debugPrint('[FacebookAuth] Memulai login Facebook...');
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success) {
        final AccessToken? accessToken = result.accessToken;
        debugPrint('[FacebookAuth] Login sukses. Token: ${accessToken?.token}');
        return accessToken?.token;
      } else if (result.status == LoginStatus.cancelled) {
        debugPrint('[FacebookAuth] Login dibatalkan pengguna.');
        return null;
      } else {
        throw Exception(result.message);
      }
    } catch (e, stackTrace) {
      debugPrint('[FacebookAuth] 💥 ERROR: $e\n$stackTrace');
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
