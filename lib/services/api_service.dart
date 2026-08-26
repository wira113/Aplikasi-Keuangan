import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as aes_pkg;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'social_auth_service.dart';

class ApiService {
  // IP 10.0.2.2 digunakan oleh Android Emulator untuk mengakses localhost PC host.
  // Jika Anda menggunakan iOS Simulator, Anda dapat menggantinya ke 'http://localhost:8000/api'.
  // Menggunakan HTTPS dengan SSL Let's Encrypt (Magic DNS sslip.io)
  static const String baseUrl = 'https://103-247-8-88.sslip.io/api';

  /// Mengirimkan log error Flutter secara otomatis ke Web Log Viewer Backend
  static Future<void> sendFlutterLog({
    required String level,
    required String message,
    String? stackTrace,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/flutter-logs');
      await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'level': level,
          'message': message,
          'stack_trace': stackTrace ?? '',
          'platform': Platform.operatingSystem,
          'app_version': '0.0.1 Beta',
          'device_info': {
            'os': Platform.operatingSystem,
            'version': Platform.operatingSystemVersion,
          },
        }),
      );
    } catch (e) {
      debugPrint('Gagal mengirim log error ke backend: $e');
    }
  }

  // [SECURITY] HMAC secret harus disuplai via --dart-define=HMAC_SECRET=...
  // flutter run --dart-define=HMAC_SECRET=M_walletku_Secret_HMAC_Key_2026!
  // flutter build apk --dart-define=HMAC_SECRET=<secret>
  // TIDAK boleh ada defaultValue agar secret tidak terekspos di source code.
  static const String _hmacSecret = String.fromEnvironment('HMAC_SECRET');

  // [SECURITY FIX #3] Gunakan FlutterSecureStorage untuk token sensitif.
  // Android: data disimpan di Android Keystore (terenkripsi AES-256)
  // iOS: data disimpan di iOS Keychain
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ─── [F2] AES-256 Encryption Helper untuk data finansial lokal ────────────
  static const String _txEncKeyName = 'tx_aes_key';

  /// Ambil atau buat AES key 32-byte dari SecureStorage
  static Future<aes_pkg.Key> _getTxEncKey() async {
    String? stored = await _secureStorage.read(key: _txEncKeyName);
    if (stored == null || stored.length != 44) {
      // Generate key random baru (32 byte → base64 = 44 char)
      final newKey = aes_pkg.Key.fromSecureRandom(32);
      stored = base64Encode(newKey.bytes);
      await _secureStorage.write(key: _txEncKeyName, value: stored);
    }
    return aes_pkg.Key.fromBase64(stored);
  }

  /// Enkripsi plaintext JSON → base64 ciphertext (AES-256 CBC + IV random)
  static Future<String> encryptTransactions(String plainJson) async {
    final key = await _getTxEncKey();
    final iv = aes_pkg.IV.fromSecureRandom(16);
    final encrypter = aes_pkg.Encrypter(aes_pkg.AES(key, mode: aes_pkg.AESMode.cbc));
    final encrypted = encrypter.encrypt(plainJson, iv: iv);
    // Format: base64(iv) + ':' + base64(ciphertext)
    return '${base64Encode(iv.bytes)}:${encrypted.base64}';
  }

  /// Dekripsi base64 ciphertext → plaintext JSON
  static Future<String?> decryptTransactions(String stored) async {
    try {
      final parts = stored.split(':');
      if (parts.length != 2) return null;
      final key = await _getTxEncKey();
      final iv = aes_pkg.IV.fromBase64(parts[0]);
      final encrypter = aes_pkg.Encrypter(aes_pkg.AES(key, mode: aes_pkg.AESMode.cbc));
      return encrypter.decrypt64(parts[1], iv: iv);
    } catch (_) {
      return null;
    }
  }

  /// Baca dan dekripsi data transaksi lokal (transparan fallback ke plain JSON jika belum terenkripsi)
  static Future<List<dynamic>?> getLocalTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? stored = prefs.getString('transactions_json');
    if (stored == null || stored.isEmpty) return null;

    try {
      final decrypted = await decryptTransactions(stored);
      if (decrypted != null) {
        return jsonDecode(decrypted) as List<dynamic>;
      }
      return jsonDecode(stored) as List<dynamic>;
    } catch (_) {
      try {
        return jsonDecode(stored) as List<dynamic>;
      } catch (e) {
        debugPrint('Gagal parse local transactions: $e');
        return null;
      }
    }
  }

  /// Enkripsi dan simpan data transaksi ke SharedPreferences
  static Future<void> saveLocalTransactions(List<dynamic> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list);
    final encrypted = await encryptTransactions(jsonStr);
    await prefs.setString('transactions_json', encrypted);
  }

  // Helper: Baca token dari Secure Storage
  static Future<String?> _getSecureToken() async {
    try {
      return await _secureStorage.read(key: 'auth_token');
    } catch (e) {
      debugPrint('Error reading secure token: $e. Resetting secure storage.');
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
      return null;
    }
  }

  // Helper: Simpan token ke Secure Storage
  static Future<void> _saveSecureToken(String token) async {
    try {
      await _secureStorage.write(key: 'auth_token', value: token);
    } catch (e) {
      debugPrint(
        'Error writing secure token: $e. Resetting secure storage and retrying.',
      );
      try {
        await _secureStorage.deleteAll();
        await _secureStorage.write(key: 'auth_token', value: token);
      } catch (_) {}
    }
  }

  // Helper: Hapus token dari Secure Storage
  static Future<void> _deleteSecureToken() async {
    try {
      await _secureStorage.delete(key: 'auth_token');
    } catch (e) {
      debugPrint('Error deleting secure token: $e. Resetting secure storage.');
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
    }
  }

  static Future<Map<String, String>> _signedHeaders({
    String? body,
    String? token,
  }) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': '69420',
    };

    // Ambil token: prioritaskan parameter, lalu dari SecureStorage
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    } else {
      final savedToken = await _getSecureToken();
      if (savedToken != null && savedToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $savedToken';
      }
    }

    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final String content = body ?? '';

    // Hitung signature HMAC-SHA256
    // Jika secret kosong (tidak dikonfigurasi via --dart-define), skip signature
    if (_hmacSecret.isNotEmpty) {
      final key = utf8.encode(_hmacSecret);
      final bytes = utf8.encode(timestamp + content);
      final hmacSha256 = Hmac(sha256, key);
      final digest = hmacSha256.convert(bytes);
      headers['X-Timestamp'] = timestamp;
      headers['X-Signature'] = digest.toString();
    } else {
      // [SEC-01 FIX] HMAC_SECRET wajib dikonfigurasi saat build release.
      // assert() akan throw di debug mode jika secret belum diset.
      assert(
        false,
        'FATAL: HMAC_SECRET belum dikonfigurasi! '
        'Build dengan: flutter run --dart-define=HMAC_SECRET=<secret>',
      );
      debugPrint('[ApiService] ⚠️ WARNING: HMAC_SECRET tidak diset. Request dikirim TANPA signature!');
    }

    return headers;
  }

  // Helper untuk memformat error koneksi / timeout agar lebih ramah bagi pengguna
  static Exception _handleError(dynamic e) {
    debugPrint('[ApiService] Detail Error: $e');
    final String message = e.toString().replaceAll('Exception: ', '');

    if (e is SocketException ||
        message.contains('SocketException') ||
        message.contains('Network is unreachable') ||
        message.contains('Connection refused') ||
        message.contains('Failed host lookup')) {
      return const HttpException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } else if (e is TimeoutException ||
        message.contains('TimeoutException') ||
        message.contains('future not completed')) {
      return const HttpException('Koneksi timeout. Server lambat merespons.');
    }

    return Exception(message);
  }

  /// [SEC-02 FIX] Decode JSON dari HTTP response secara aman.
  /// Melempar Exception yang jelas jika server mengembalikan non-JSON
  /// (misal halaman HTML error 404/500, atau redirect).
  static dynamic _safeJsonDecode(http.Response response) {
    final String contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json')) {
      throw Exception(
        'Server tidak merespons dengan benar (status ${response.statusCode}). '
        'Periksa koneksi ke server.',
      );
    }
    return jsonDecode(response.body);
  }

  // --- REGISTRASI AKUN BARU ---
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final String requestBody = jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 15));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 201) {
        return data;
      } else {
        String errorMessage = 'Registrasi gagal. Silakan coba kembali.';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  // --- LOGIN USER ---
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final String requestBody = jsonEncode({
        'email': email,
        'password': password,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 15));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        // [SECURITY FIX #3] Token disimpan ke Secure Storage — bukan SharedPreferences
        await _saveSecureToken(data['token'] ?? '');

        // Status login & timestamp tetap di SharedPreferences (bukan data sensitif)
        await prefs.setBool('isLoggedIn', true);
        await prefs.setInt(
          'last_active_time',
          DateTime.now().millisecondsSinceEpoch,
        );

        // Simpan data user profile (non-sensitif)
        final user = data['user'];
        if (user != null) {
          await prefs.setInt('user_id', user['id'] ?? 0);
          await prefs.setString('user_name', user['name'] ?? '');
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setString('user_role', user['role'] ?? 'user');
          await prefs.setDouble(
            'budget_limit',
            double.tryParse(user['budget_limit']?.toString() ?? '0.0') ?? 0.0,
          );
        }

        return data;
      } else {
        String errorMessage = 'Email atau password salah!';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  // --- LOGOUT USER ---
  static Future<void> logout() async {
    try {
      // Pembersihan sesi sosial provider (Google & Facebook)
      await SocialAuthService.logoutAllProviders();

      // Ambil token dari Secure Storage sebelum dihapus
      final String? token = await _getSecureToken();

      // 1. Bersihkan data session lokal secara INSTAN
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('isLoggedIn');
      await prefs.remove('last_active_time');
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_role');
      await prefs.remove('budget_limit');
      await prefs.remove('budget_limit_global');
      await prefs.remove('transactions_json');
      await prefs.remove('budget_pemasukan');
      await prefs.remove('ai_chat_history');
      await prefs.remove('saving_targets_json'); // [BUG FIX] Cegah kebocoran data tabungan ke user lain

      // [SECURITY FIX #3] Hapus token dari Secure Storage
      await _deleteSecureToken();

      // 2. Kirim request ke backend di background secara non-blocking (fire-and-forget)
      if (token != null && token.isNotEmpty) {
        http
            .post(
              Uri.parse('$baseUrl/logout'),
              headers: await _signedHeaders(token: token),
            )
            .timeout(const Duration(seconds: 5))
            .catchError((_) => http.Response('', 500));
      }
    } catch (_) {
      // Abaikan jika ada error
    }
  }

  // Expose deleteSecureToken untuk digunakan oleh main.dart saat session expire
  static Future<void> clearSecureToken() async {
    await _deleteSecureToken();
  }

  // Expose token retrieval untuk digunakan oleh service lain
  static Future<String?> getToken() async {
    return await _getSecureToken();
  }

  // --- MENGAMBIL DATA HEADER AI DINAMIS ---
  static Future<Map<String, dynamic>?> getAiHeader() async {
    try {
      final String? token = await _getSecureToken();
      if (token == null || token.isEmpty) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/ai/header'),
            headers: await _signedHeaders(token: token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = _safeJsonDecode(response);
        if (data is Map && data['data'] != null) {
          return data['data'] as Map<String, dynamic>;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // Verifikasi token ke backend — return true jika akun masih ada & valid
  // Digunakan saat cold start untuk mencegah auto-login akun yang sudah dihapus
  static Future<bool> verifySession() async {
    final String? token = await _getSecureToken();
    if (token == null || token.isEmpty) return false;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/profile'),
            headers: await _signedHeaders(token: token),
          )
          .timeout(const Duration(seconds: 5));

      // 200 = akun valid, lanjutkan auto-login
      // 401/403 = token tidak valid / akun dihapus → logout paksa
      return response.statusCode == 200;
    } catch (_) {
      // Timeout atau no internet → anggap session masih valid (offline mode)
      return true;
    }
  }

  // --- HAPUS AKUN USER ---
  static Future<void> deleteAccount() async {
    try {
      final String? token = await _getSecureToken();

      if (token == null || token.isEmpty) {
        throw Exception('Sesi tidak valid. Silakan login ulang.');
      }

      // [STEP 1] Kirim request DELETE ke backend DULU
      // Harus berhasil sebelum data lokal dibersihkan
      final response = await http
          .delete(
            Uri.parse('$baseUrl/account'),
            headers: await _signedHeaders(
              token: token,
            ), // Pakai HMAC signed headers
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        final data = _safeJsonDecode(response);
        throw Exception(data['message'] ?? 'Gagal menghapus akun dari server.');
      }

      // [STEP 2] Backend berhasil hapus → baru clear semua data lokal
      await SocialAuthService.logoutAllProviders();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await _deleteSecureToken();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // --- REQUEST RESET PASSWORD (SEND OTP) ---
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final String requestBody = jsonEncode({'email': email});

      final response = await http
          .post(
            Uri.parse('$baseUrl/forgot-password'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data;
      } else {
        String errorMessage = 'Gagal memproses permintaan.';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- VERIFY OTP & RESET PASSWORD ---
  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final String requestBody = jsonEncode({
        'email': email,
        'otp': otp,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/reset-password'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data;
      } else {
        String errorMessage = 'Reset password gagal.';
        if (data is Map) {
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            errorMessage = errors.values.map((e) => e.toString()).join('\n');
          } else if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- GET OTP LOGS FOR ADMIN ---
  static Future<List<dynamic>> getOtpLogs() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/admin/otp-logs'),
            headers: await _signedHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data as List<dynamic>;
      } else {
        String errorMessage = 'Gagal mengambil log OTP.';
        if (data is Map && data['message'] != null) {
          errorMessage = data['message'].toString();
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- LOGIN SOSIAL VIA GOOGLE ---
  static Future<Map<String, dynamic>> loginGoogleBackend(
    String idToken, {
    String mode = 'login',
    String? name,
    String? password,
    String? passwordConfirmation,
  }) async {
    try {
      final Map<String, dynamic> bodyPayload = {
        'id_token': idToken,
        'mode': mode,
      };

      if (name != null) {
        bodyPayload['name'] = name;
      }
      if (password != null) {
        bodyPayload['password'] = password;
      }
      if (passwordConfirmation != null) {
        bodyPayload['password_confirmation'] = passwordConfirmation;
      }

      final String requestBody = jsonEncode(bodyPayload);

      final response = await http
          .post(
            Uri.parse('$baseUrl/login-google'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 8));

      // [SEC-02 FIX] Gunakan _safeJsonDecode — guard HTML response sudah terintegrasi
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        _safeJsonDecode(response) as Map,
      );

      if (response.statusCode == 200) {
        // Jika backend meminta pembuatan password, langsung kembalikan data tanpa menyimpan sesi login
        if (data['status'] == 'need_password') {
          return data;
        }
        await _saveLoginSession(data);
        return data;
      } else {
        throw Exception(
          data['message'] ?? 'Gagal memverifikasi akun Google dengan Server.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- LOGIN SOSIAL VIA FACEBOOK ---
  static Future<Map<String, dynamic>> loginFacebookBackend(
    String fbAccessToken, {
    String mode = 'login',
  }) async {
    try {
      final String requestBody = jsonEncode({
        'access_token': fbAccessToken,
        'mode': mode,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/login-facebook'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        // [BUG-04 FIX] Jangan simpan sesi jika user masih perlu membuat password (registrasi belum selesai)
        if (data['status'] != 'need_password') {
          await _saveLoginSession(data);
        }
        return data;
      } else {
        throw Exception(
          data['message'] ?? 'Gagal memverifikasi akun Facebook dengan Server.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // Helper Private Baru: Menghindari duplikasi penyimpanan session
  static Future<void> _saveLoginSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    // Hapus cache transaksi & limit anggaran lama secara total agar tidak bocor ke akun baru
    await prefs.remove('transactions_json');
    await prefs.remove('budget_pemasukan');
    await prefs.remove('budget_limit');
    await prefs.remove('budget_limit_global');

    // Simpan token Laravel Sanctum hasil verifikasi ke Secure Storage
    await _saveSecureToken(data['token'] ?? '');

    // Simpan data state login
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt(
      'last_active_time',
      DateTime.now().millisecondsSinceEpoch,
    );

    // Simpan data user profile
    final user = data['user'];
    if (user != null) {
      await prefs.setInt('user_id', user['id'] ?? 0);
      await prefs.setString('user_name', user['name'] ?? '');
      await prefs.setString('user_email', user['email'] ?? '');
      await prefs.setString('user_role', user['role'] ?? 'user');
      await prefs.setDouble(
        'budget_limit',
        double.tryParse(user['budget_limit']?.toString() ?? '0.0') ?? 0.0,
      );
    }
  }

  // --- AMBIL TRANSAKSI DARI DATABASE LARAVEL ---
  static Future<List<dynamic>> fetchTransactions() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/transactions'),
            headers: await _signedHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        // Laravel paginate mengembalikan list di dalam key 'data'
        return data['data'] ?? [];
      } else {
        throw Exception(
          data['message'] ?? 'Gagal mengambil transaksi dari database.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- AMBIL BLOG DARI DATABASE LARAVEL ---
  static Future<List<dynamic>> fetchBlogs() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/blogs'), headers: await _signedHeaders())
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data['data'] ?? [];
      } else {
        throw Exception(
          data['message'] ?? 'Gagal mengambil blog dari database.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- AMBIL DETAIL BLOG DARI DATABASE LARAVEL DENGAN SIGNATURE HMAC ---
  static Future<Map<String, dynamic>> fetchBlogDetail(
    String encryptedSlug,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/blogs/detail?slug=${Uri.encodeComponent(encryptedSlug)}',
            ),
            headers: await _signedHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(data['data'] as Map);
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil detail blog.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- SINKRONISASI TOKEN FCM DENGAN SIGNATURE HMAC ---
  static Future<bool> syncFcmTokenToServer(String fcmToken) async {
    try {
      final token = await _getSecureToken();
      if (token == null || token.isEmpty) {
        debugPrint("FCM Sync dibatalkan: User belum terautentikasi.");
        return false;
      }
      final String requestBody = jsonEncode({'fcm_token': fcmToken});
      final response = await http
          .post(
            Uri.parse('$baseUrl/profile/fcm-token'),
            headers: await _signedHeaders(body: requestBody, token: token),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        debugPrint(
          "FCM Sync HTTP Error ${response.statusCode}: ${response.body}",
        );
      }
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal sinkronisasi FCM token ke Laravel: $e");
      return false;
    }
  }

  // --- SIMPAN TRANSAKSI BARU KE LARAVEL ---
  static Future<Map<String, dynamic>> createTransaction({
    required String type,
    required double amount,
    required String category,
    required String? description,
    required String date,
    File? imageFile,
    // Receipt scan fields (optional)
    String? merchantName,
    String? receiptJson,
    String? receiptScanSource,
    String? receiptConfidence,
  }) async {
    try {
      if (imageFile != null) {
        final uri = Uri.parse('$baseUrl/transactions');
        final request = http.MultipartRequest('POST', uri);

        final token = await _getSecureToken();
        final signedHeaders = await _signedHeaders(token: token);
        request.headers.addAll(signedHeaders);

        request.fields['type'] = type;
        request.fields['amount'] = amount.toString();
        request.fields['category'] = category;
        request.fields['description'] = description ?? '';
        request.fields['date'] = date;
        if (merchantName != null) {
          request.fields['merchant_name'] = merchantName;
        }
        if (receiptJson != null) {
          request.fields['receipt_json'] = receiptJson;
        }
        if (receiptScanSource != null) {
          request.fields['receipt_scan_source'] = receiptScanSource;
        }
        if (receiptConfidence != null) {
          request.fields['receipt_confidence'] = receiptConfidence;
        }

        request.files.add(
          await http.MultipartFile.fromPath('receipt_image', imageFile.path),
        );

        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
        );
        final response = await http.Response.fromStream(streamedResponse);
        final data = _safeJsonDecode(response);

        if (response.statusCode == 201 || response.statusCode == 200) {
          return data;
        } else {
          throw Exception(
            data['message'] ?? 'Gagal menyimpan transaksi beserta foto.',
          );
        }
      }

      // Jika ada receipt fields tapi tidak ada imageFile, tetap kirim via multipart
      if (receiptJson != null || merchantName != null) {
        final uri = Uri.parse('$baseUrl/transactions');
        final request = http.MultipartRequest('POST', uri);
        final token = await _getSecureToken();
        final signedHeaders = await _signedHeaders(token: token);
        request.headers.addAll(signedHeaders);

        request.fields['type'] = type;
        request.fields['amount'] = amount.toString();
        request.fields['category'] = category;
        request.fields['description'] = description ?? '';
        request.fields['date'] = date;
        if (merchantName != null) {
          request.fields['merchant_name'] = merchantName;
        }
        if (receiptJson != null) {
          request.fields['receipt_json'] = receiptJson;
        }
        if (receiptScanSource != null) {
          request.fields['receipt_scan_source'] = receiptScanSource;
        }
        if (receiptConfidence != null) {
          request.fields['receipt_confidence'] = receiptConfidence;
        }
        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
        );
        final response = await http.Response.fromStream(streamedResponse);
        final data = _safeJsonDecode(response);
        if (response.statusCode == 201 || response.statusCode == 200) {
          return data;
        }
        throw Exception(data['message'] ?? 'Gagal menyimpan transaksi.');
      }

      final String requestBody = jsonEncode({
        'type': type,
        'amount': amount,
        'category': category,
        'description': description,
        'date': date,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/transactions'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal menyimpan transaksi.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- SINKRONISASI DAN SIMPAN KE LOCAL CACHE (SharedPreferences) ---
  static Future<void> syncTransactionsWithLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // [OFFLINE SYNC FIX] Proses antrean hapus transaksi yang tertunda saat offline
      final List<String> pendingDeletes =
          prefs.getStringList('pending_delete_ids') ?? [];
      if (pendingDeletes.isNotEmpty) {
        final List<String> remainingDeletes = [];
        for (final idStr in pendingDeletes) {
          final int? id = int.tryParse(idStr);
          if (id != null) {
            try {
              await deleteTransaction(id);
            } catch (_) {
              remainingDeletes.add(idStr);
            }
          }
        }
        await prefs.setStringList('pending_delete_ids', remainingDeletes);
      }

      final List<dynamic> apiData = await fetchTransactions();
      final List<String> currentPending =
          prefs.getStringList('pending_delete_ids') ?? [];

      if (apiData.isNotEmpty) {
        // Filter transaksi yang sedang berada di antrean hapus agar tidak muncul kembali
        final filteredApiData = apiData.where((item) {
          final itemId = item['id']?.toString();
          return itemId == null || !currentPending.contains(itemId);
        }).toList();

        // Konversi data dari API Laravel ke struktur model TransactionItem lokal
        final List<Map<String, dynamic>> convertedList = filteredApiData.map((item) {
          final double amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
          final String type = item['type'] ?? 'expense';
          final bool isExpense = type == 'expense';
          final String dbCategory = item['category'] ?? 'Lain-lain';
          final String description =
              item['description'] ?? 'Tidak ada deskripsi';
          final String dateStr =
              item['date'] ?? DateTime.now().toIso8601String();
          final DateTime parsedDate =
              DateTime.tryParse(dateStr) ?? DateTime.now();

          // Pisahkan category label dan title yang disimpan dengan separator "|"
          String categoryLabel = dbCategory;
          String title = dbCategory;
          if (dbCategory.contains('|')) {
            final parts = dbCategory.split('|');
            categoryLabel = parts[0];
            title = parts[1];
          }

          // Tentukan ikon & warna secara dinamis berdasarkan nama kategori
          IconData iconData = Icons.receipt;
          Color iconColor = const Color(0xFFE74C3C);
          final catLower = categoryLabel.toLowerCase();

          if (isExpense) {
            if (catLower.contains('makan') ||
                catLower.contains('nasi') ||
                catLower.contains('restoran') ||
                catLower.contains('food')) {
              iconData = Icons.restaurant;
              iconColor = const Color(0xFFE74C3C);
            } else if (catLower.contains('listrik') ||
                catLower.contains('token') ||
                catLower.contains('bolt')) {
              iconData = Icons.bolt;
              iconColor = const Color(0xFFF1C40F);
            } else if (catLower.contains('air') || catLower.contains('water')) {
              iconData = Icons.water_drop;
              iconColor = const Color(0xFF3498DB);
            } else if (catLower.contains('belanja') ||
                catLower.contains('shopping') ||
                catLower.contains('baju') ||
                catLower.contains('po') ||
                catLower.contains('pre order') ||
                catLower.contains('preorder')) {
              iconData = Icons.shopping_bag;
              iconColor = const Color(0xFF9B59B6);
            } else if (catLower.contains('mobil') ||
                catLower.contains('motor') ||
                catLower.contains('bensin') ||
                catLower.contains('transport')) {
              iconData = Icons.directions_car;
              iconColor = const Color(0xFF3498DB);
            } else if (catLower.contains('hp') ||
                catLower.contains('handphone') ||
                catLower.contains('phone') ||
                catLower.contains('pulsa')) {
              iconData = Icons.phone_android;
              iconColor = const Color(0xFF1ABC9C);
            } else {
              iconData = Icons.receipt;
              iconColor = const Color(0xFFE74C3C);
            }
          } else {
            iconData = Icons.arrow_downward;
            iconColor = const Color(0xFF2ECC71);
          }

          // Format nominal rupiah
          final formattedAmount =
              '${isExpense ? "-" : "+"}Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';

          // Format jam & tanggal
          final hour = parsedDate.hour.toString().padLeft(2, '0');
          final minute = parsedDate.minute.toString().padLeft(2, '0');
          final timeStr = '$hour.$minute';

          const names = [
            'Januari',
            'Februari',
            'Maret',
            'April',
            'Mei',
            'Juni',
            'Juli',
            'Agustus',
            'September',
            'Oktober',
            'November',
            'Desember',
          ];
          final formattedDate =
              '${parsedDate.day} ${names[parsedDate.month - 1]} ${parsedDate.year}';

          // Tentukan grup tanggal
          final now = DateTime.now();
          String dateGroup = formattedDate;
          if (parsedDate.year == now.year && parsedDate.month == now.month) {
            if (parsedDate.day == now.day) {
              dateGroup = 'Hari Ini';
            } else if (parsedDate.day ==
                now.subtract(const Duration(days: 1)).day) {
              dateGroup = 'Kemarin';
            }
          }

          // Ambil paymentMethod jika tersimpan atau fallback ke Transfer/Cash berdasarkan deskripsi
          String paymentMethod = item['payment_method'] ?? 'Transfer';
          if (description.toLowerCase().contains('cash') ||
              description.toLowerCase().contains('tunai')) {
            paymentMethod = 'Cash';
          }

          return {
            'id': item['id'],
            'iconCodePoint': iconData.codePoint,
            'iconFontFamily': iconData.fontFamily ?? 'MaterialIcons',
            'iconColorValue': iconColor.toARGB32(),
            'bgColorValue': iconColor.withAlpha(20).toARGB32(),
            'title': title,
            'time': timeStr,
            'amount': formattedAmount,
            'isExpense': isExpense,
            'dateGroup': dateGroup,
            'numericAmount': amount,
            'description': description,
            'paymentMethod': paymentMethod,
            'date': formattedDate,
            'imagePath': item['receipt_image_url'],
            // Receipt fields dari AI scan
            'merchantName': item['merchant_name'],
            'receiptImageUrl': item['receipt_image_url'],
            'receiptJson': item['receipt_json'] != null
                ? jsonEncode(item['receipt_json'])
                : null,
            'receiptScanSource': item['receipt_scan_source'],
            'receiptConfidence': item['receipt_confidence'],
          };
        }).toList();

        // [F2 FIX] Enkripsi data finansial sebelum simpan ke SharedPreferences
        final encrypted = await encryptTransactions(jsonEncode(convertedList));
        await prefs.setString('transactions_json', encrypted);
      }
    } catch (e) {
      // offline mode fallback
      debugPrint("Offline mode fallback: $e");
    }
  }

  // --- UPDATE TRANSACTION ON BACKEND ---
  static Future<Map<String, dynamic>> updateTransaction({
    required int id,
    required String type,
    required double amount,
    required String category,
    required String? description,
  }) async {
    try {
      final String requestBody = jsonEncode({
        'type': type,
        'amount': amount,
        'category': category,
        'description': description,
      });

      final response = await http
          .put(
            Uri.parse('$baseUrl/transactions/$id'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 5));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(
          data['message'] ?? 'Gagal memperbarui transaksi di database.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- DELETE TRANSACTION FROM BACKEND ---
  static Future<void> deleteTransaction(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/transactions/$id'),
            headers: await _signedHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        final data = _safeJsonDecode(response);
        throw Exception(
          data['message'] ?? 'Gagal menghapus transaksi dari database.',
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- CHAT WITH AI ---
  static Future<String> chatWithAI(
    String message,
    List<Map<String, dynamic>> history, {
    String? imageBase64,
  }) async {
    try {
      final Map<String, dynamic> bodyMap = {
        'message': message,
        // [F6 FIX] Batasi history ke 20 pesan terakhir agar payload tidak membengkak
        'history': history
            .skip(history.length > 20 ? history.length - 20 : 0)
            .map((msg) => {'sender': msg['sender'], 'text': msg['text']})
            .toList(),
      };

      if (imageBase64 != null) {
        bodyMap['image_base64'] = imageBase64;
      }

      final String requestBody = jsonEncode(bodyMap);

      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/chat'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 60));

      final data = _safeJsonDecode(response);

      if (response.statusCode == 200) {
        return data['reply'] ?? '';
      } else {
        throw Exception(data['message'] ?? 'Gagal memproses pesan AI.');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // --- PARSE TRANSACTION WITH AI ---
  static Future<Map<String, dynamic>?> parseTransactionWithAI(
    String text, {
    String? imageBase64,
  }) async {
    try {
      final String safeText = text.trim().isEmpty && imageBase64 != null
          ? 'Tolong ekstrak data transaksi dari bukti/struk ini (nominal, nama toko/transaksi, kategori, jenis pemasukan/pengeluaran).'
          : text;

      final Map<String, dynamic> bodyMap = {'text': safeText};

      if (imageBase64 != null) {
        bodyMap['image_base64'] = imageBase64;
      }

      final String requestBody = jsonEncode(bodyMap);

      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/parse'),
            headers: await _signedHeaders(body: requestBody),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = _safeJsonDecode(response);
        if (data != null && data['data'] != null && data['data'] is Map) {
          return Map<String, dynamic>.from(data['data'] as Map);
        }
        return null;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("parseTransactionWithAI error: $e");
      return null;
    }
  }

  // --- SCAN RECEIPT WITH AI ---
  static Future<Map<String, dynamic>> scanReceipt(
    String imageBase64, {
    int retries = 2,
  }) async {
    Exception? lastError;
    for (int attempt = 0; attempt <= retries; attempt++) {
      try {
        final String requestBody = jsonEncode({'image_base64': imageBase64});

        final response = await http
            .post(
              Uri.parse('$baseUrl/ai/scan-receipt'),
              headers: await _signedHeaders(body: requestBody),
              body: requestBody,
            )
            .timeout(const Duration(seconds: 90));

        final data = _safeJsonDecode(response);

        if (response.statusCode == 200 && data['data'] != null) {
          return Map<String, dynamic>.from(data['data'] as Map);
        } else {
          lastError = Exception(
            data['message'] ?? 'Gagal menganalisis struk. Coba lagi.',
          );
          if (response.statusCode < 500) break; // 4xx tidak perlu retry
        }
      } on Exception catch (e) {
        lastError = Exception(e.toString().replaceAll('Exception: ', ''));
        if (attempt < retries) {
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
        }
      }
    }
    throw lastError!;
  }

  // ─── AI CHAT HISTORY API (PERMANEN DATABASE BACKEND) ───

  static Future<List<Map<String, dynamic>>> getAiChatHistories() async {
    try {
      final token = await _getSecureToken();
      if (token == null) return [];
      final response = await http
          .get(
            Uri.parse('$baseUrl/ai/chat-histories'),
            headers: await _signedHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = _safeJsonDecode(response);
        if (data['status'] == 'success' && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
    } catch (e) {
      debugPrint("Gagal mengambil riwayat chat AI dari server: $e");
    }
    return [];
  }

  static Future<bool> saveAiChatHistory(
    String sessionId,
    String title,
    List<dynamic> messages,
  ) async {
    try {
      final token = await _getSecureToken();
      if (token == null) return false;

      final String requestBody = jsonEncode({
        'session_id': sessionId,
        'title': title,
        'messages': messages,
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/chat-histories/save'),
            headers: await _signedHeaders(body: requestBody, token: token),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal menyimpan riwayat chat AI ke server: $e");
      return false;
    }
  }

  static Future<bool> deleteAiChatHistory(String sessionId) async {
    try {
      final token = await _getSecureToken();
      if (token == null) return false;
      final response = await http
          .delete(
            Uri.parse('$baseUrl/ai/chat-histories/$sessionId'),
            headers: await _signedHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal menghapus riwayat chat AI dari server: $e");
      return false;
    }
  }

  static Future<bool> updateUserRole(String role) async {
    // [SEC-03 FIX] Whitelist role yang diizinkan dari sisi client
    const List<String> allowedRoles = ['user', 'premium'];
    if (!allowedRoles.contains(role)) {
      debugPrint('[ApiService] ⚠️ updateUserRole: role tidak valid atau berbahaya: $role');
      return false;
    }

    try {
      final token = await _getSecureToken();
      if (token == null) return false;

      final String requestBody = jsonEncode({'role': role});

      final response = await http
          .post(
            Uri.parse('$baseUrl/profile/role'),
            headers: await _signedHeaders(body: requestBody, token: token),
            body: requestBody,
          )
          .timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Gagal memperbarui role akun ke server: $e");
      return false;
    }
  }

  // --- AI Quota Management ---
  static Future<int> getAIQuota() async {
    final token = await _getSecureToken();
    if (token == null) return 100;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/user/ai-quota'),
            headers: await _signedHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['percentage'] ?? 100;
      }
    } catch (e) {
      debugPrint("Gagal mengambil kuota AI dari server: $e");
    }
    return 100;
  }

}

