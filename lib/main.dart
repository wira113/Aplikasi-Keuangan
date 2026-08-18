 import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'language(l10n)/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // Tambahkan ini
import 'package:firebase_core/firebase_core.dart'; // Tambahkan ini
import 'package:firebase_messaging/firebase_messaging.dart'; // Tambahkan ini
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'Login/login.dart';
import 'splash.dart';

import 'services/api_service.dart';
import 'services/notification_service.dart'; // Tambahkan ini

// Callback penanganan notifikasi ketika aplikasi berada di background/ditutup
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Menerima notifikasi background: ${message.messageId}");
  
  final notification = message.notification;
  if (notification != null) {
    await NotificationService.addNotification(
      title: notification.title ?? '',
      message: notification.body ?? '',
      category: message.data['type'] ?? 'system',
    );
  }
}

// Global plugin instance untuk notifikasi HP (system status bar)
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Global notifier untuk status Dark Mode agar dapat diakses dari halaman manapun
final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(false);
// Global notifier untuk bahasa aplikasi agar dapat diakses secara dinamis
final ValueNotifier<Locale> languageNotifier = ValueNotifier<Locale>(const Locale('id'));

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // === GLOBAL ERROR HANDLER FOR LOG VIEWER ===
  // 1. Tangkap error pada UI / Framework Flutter
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    ApiService.sendFlutterLog(
      level: 'error',
      message: details.exceptionAsString(),
      stackTrace: details.stack?.toString(),
    );
  };

  // 2. Tangkap error Asynchronous / Future / Uncaught Exception
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    ApiService.sendFlutterLog(
      level: 'error',
      message: error.toString(),
      stackTrace: stack.toString(),
    );
    return true;
  };

  // Inisialisasi Firebase
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Tampilkan banner notifikasi pop-up saat aplikasi di foreground
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  } catch (e) {
    debugPrint("Gagal menginisialisasi Firebase: $e");
  }
  
  // Konfigurasi Android untuk flutter_local_notifications
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/launcher_icon');

  // Konfigurasi iOS untuk flutter_local_notifications
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  try {
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Buat Notification Channel dengan High Importance agar notifikasi slide dari atas HP (Heads-up)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Pemberitahuan M-Walletku',
      description: 'Saluran notifikasi promo, tips finansial, dan pembaruan sistem M-Walletku',
      importance: Importance.max,
      playSound: true,
    );

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(channel);
  } catch (e) {
    debugPrint("Gagal menginisialisasi notifikasi: $e");
  }

  final prefs = await SharedPreferences.getInstance();

  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final String userRole = prefs.getString('user_role') ?? 'user';
  final bool isDarkMode = prefs.getBool('isDarkMode') ?? false;

  // === 1. COLD START VALIDATION ===
  // Cek validasi session timeout & token keberadaan saat aplikasi dibuka dari keadaan mati total
  if (isLoggedIn) {
    // [SECURITY FIX] Pastikan token sensitif di Secure Storage benar-benar ada (mencegah desinkronisasi saat reinstall)
    final String? authToken = await ApiService.getToken();
    final int? lastActiveMs = prefs.getInt('last_active_time');
    
    // Batas waktu tidak aktif: 7 hari (10080 menit)
    const int sessionTimeoutMinutes = 10080;
    bool isExpired = false;
    if (lastActiveMs != null) {
      final DateTime lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
      final DateTime now = DateTime.now();
      isExpired = now.difference(lastActive).inMinutes >= sessionTimeoutMinutes;
    }

    if (authToken == null || authToken.isEmpty || isExpired) {
      // Sesi berakhir / token hilang (misal setelah reinstall), lakukan cleanup lokal
      await prefs.remove('isLoggedIn');
      await prefs.remove('last_active_time');
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_role');
      await prefs.remove('budget_limit');
      await prefs.remove('budget_limit_global');
      await ApiService.clearSecureToken();
      isLoggedIn = false;
    } else {
      // [VERIFIKASI BACKEND] Cek ke server apakah token masih valid & akun masih ada
      // → Mencegah auto-login jika akun sudah dihapus dari database
      // → Jika offline/timeout: tetap auto-login (offline-friendly)
      final bool isValid = await ApiService.verifySession();
      if (isValid) {
        await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);
      } else {
        // Akun tidak valid di backend (dihapus / token expired) → paksa logout
        await prefs.clear();
        await ApiService.clearSecureToken();
        isLoggedIn = false;
      }
    }
  }

  // Set nilai awal notifier berdasarkan preferensi yang tersimpan
  isDarkModeNotifier.value = isDarkMode;
  final String savedLang = prefs.getString('app_language') ?? 'id';
  languageNotifier.value = Locale(savedLang);

  // Lepaskan Native Splash Screen tepat sebelum Flutter UI di-render
  FlutterNativeSplash.remove();

  runApp(MyApp(isLoggedIn: isLoggedIn, userRole: userRole));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  final String userRole;
  const MyApp({super.key, required this.isLoggedIn, required this.userRole});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // GlobalKey Navigator digunakan untuk meredirect halaman secara paksa dari callback lifecycle
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Daftarkan observer untuk mendeteksi perubahan status lifecycle aplikasi
    WidgetsBinding.instance.addObserver(this);

    // Inisialisasi FCM & minta izin notifikasi SETELAH UI logo sudah muncul di layar
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      NotificationService.initFCM(context, _navigatorKey);

      final androidPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    });
  }

  @override
  void dispose() {
    // Hapus observer saat widget dihancurkan untuk mencegah memory leak
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // Aplikasi masuk ke background atau ditutup sementara
      _saveLastActiveTime();
    } else if (state == AppLifecycleState.resumed) {
      // Aplikasi dibuka kembali ke foreground
      _checkSessionTimeout();
    }
  }

  // Menyimpan waktu terakhir aplikasi aktif/berada di foreground
  Future<void> _saveLastActiveTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('isLoggedIn') ?? false) {
      await prefs.setInt('last_active_time', DateTime.now().millisecondsSinceEpoch);
    }
  }

  // Pengecekan durasi ketidakaktifan saat aplikasi di-resume
  Future<void> _checkSessionTimeout() async {
    final prefs = await SharedPreferences.getInstance();
    final bool loggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (loggedIn) {
      final int? lastActiveMs = prefs.getInt('last_active_time');
      if (lastActiveMs != null) {
        final DateTime lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
        final DateTime now = DateTime.now();
        final difference = now.difference(lastActive);

        // Batas waktu tidak aktif: 7 hari (10080 menit)
        const int sessionTimeoutMinutes = 10080;

        if (difference.inMinutes >= sessionTimeoutMinutes) {
          // 1. Bersihkan session lokal secara permanen dengan menghapus session keys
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
          // [SECURITY FIX] Hapus token dari Secure Storage
          await ApiService.clearSecureToken();

          // 2. Redirect paksa ke halaman login & hapus tumpukan navigasi sebelumnya
          _navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );

          // 3. Tampilkan pesan SnackBar pemberitahuan
          final BuildContext? currentContext = _navigatorKey.currentContext;
          if (currentContext != null && currentContext.mounted) {
            ScaffoldMessenger.of(currentContext).showSnackBar(
              const SnackBar(
                content: Text('Sesi Anda berakhir karena tidak aktif. Silakan login kembali.'),
                backgroundColor: Color(0xFFE74C3C),
                duration: Duration(seconds: 4),
              ),
            );
          }
        } else {
          // Jika sesi masih berlaku, perbarui waktu aktif terakhir ke waktu sekarang
          await prefs.setInt('last_active_time', now.millisecondsSinceEpoch);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: languageNotifier,
      builder: (context, currentLocale, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: isDarkModeNotifier,
          builder: (context, isDarkMode, child) {
            return MaterialApp(
              navigatorKey: _navigatorKey, // Daftarkan global navigator key
              title: 'M-Walletku',
              debugShowCheckedModeBanner: false,
              locale: currentLocale,
              themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

          // --- KONFIGURASI MULTI-BAHASA (AUTOMATIC DEVICE LOCALE FALLBACK) ---
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id'), // Bahasa Indonesia
            Locale('en'), // Bahasa Inggris
          ],
          // --- END KONFIGURASI MULTI-BAHASA ---
          
          // Tema Terang Clean
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F9FC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          
          // Tema Gelap Premium
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1528),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03254C),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          
          home: SplashScreen(
            isLoggedIn: widget.isLoggedIn,
            userRole: widget.userRole,
          ),
        );
          },
        );
      },
    );
  }
}
