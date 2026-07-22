// lib/services/notification_service.dart

import 'dart:convert';
import 'package:flutter/material.dart'; // Tambahkan ini (menggantikan foundation.dart)
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Tambahkan ini
import 'package:http/http.dart' as http; // Tambahkan ini
import '../main.dart'; // Untuk mengakses flutterLocalNotificationsPlugin
import '../profile_account/blog_detail.dart'; // Tambahkan ini
import 'api_service.dart'; // Tambahkan ini


class AppNotification {
  final String id;
  final String title;
  final String message;
  final String category; // 'budget', 'system', 'tips'
  final DateTime timestamp;
  bool isRead;
  final String? encryptedSlug;
  final String? thumbnail;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.timestamp,
    this.isRead = false,
    this.encryptedSlug,
    this.thumbnail,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'category': category,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
        'encryptedSlug': encryptedSlug,
        'thumbnail': thumbnail,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        category: json['category'] ?? 'system',
        timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
        isRead: json['isRead'] ?? false,
        encryptedSlug: json['encryptedSlug'],
        thumbnail: json['thumbnail'],
      );
}

class NotificationService {
  static const String _storageKey = 'local_notifications_json';
  static const String _settingsKeyPrefix = 'notif_setting_';

  // 1. Ambil semua notifikasi tersimpan (dinamis berdasarkan kalkulasi transaksi riil pengguna)
  static Future<List<AppNotification>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString(_storageKey);
    
    // Ambil limit anggaran riil pengguna & data transaksi riil
    final double limit = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 500000.0;
    final String? txJson = prefs.getString('transactions_json');
    List<Map<String, dynamic>> allTx = [];
    if (txJson != null && txJson.isNotEmpty) {
      try {
        final List raw = jsonDecode(txJson) as List;
        allTx = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {}
    }

    // Jika database notifikasi kosong, buat notifikasi awal yang disesuaikan secara dinamis dengan data transaksi riil pengguna
    if (jsonStr == null || jsonStr.isEmpty) {
      final now = DateTime.now();
      
      // A. Hitung total pengeluaran riil bulan ini
      final double totalExpenseMonth = allTx
          .where((e) => e['isExpense'] == true)
          .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

      final double remainingBudget = limit - totalExpenseMonth;
      final double usagePercent = limit > 0 ? (totalExpenseMonth / limit) * 100 : 0.0;

      // B. Cek status keaktifan mencatat hari ini
      final bool hasTxToday = allTx.any((e) {
        final dateStr = (e['date'] as String? ?? '').trim();
        return dateStr == 'Hari Ini';
      });

      // C. Analisis perbandingan pengeluaran minggu ini vs minggu lalu secara dinamis
      double expenseThisWeek = 0;
      double expenseLastWeek = 0;
      for (int i = 0; i < allTx.length; i++) {
        final t = allTx[i];
        if (t['isExpense'] == true) {
          final amt = (t['numericAmount'] as num?)?.toDouble() ?? 0;
          if (i < 5) {
            expenseThisWeek += amt;
          } else if (i < 10) {
            expenseLastWeek += amt;
          }
        }
      }
      
      double savingPercent = 0;
      String trendMessage = "";
      if (expenseLastWeek > 0) {
        if (expenseThisWeek < expenseLastWeek) {
          savingPercent = ((expenseLastWeek - expenseThisWeek) / expenseLastWeek) * 100;
          trendMessage = 'Hebat! Pengeluaran mingguanmu turun ${savingPercent.toStringAsFixed(0)}% dibanding minggu lalu (Rp ${expenseThisWeek.toStringAsFixed(0)} vs Rp ${expenseLastWeek.toStringAsFixed(0)}). Pertahankan gaya hidup frugalmu! 🍃';
        } else {
          savingPercent = ((expenseThisWeek - expenseLastWeek) / expenseLastWeek) * 100;
          trendMessage = 'Pengeluaran mingguanmu naik ${savingPercent.toStringAsFixed(0)}% dibanding minggu lalu. Yuk, kurangi jajan non-primer!';
        }
      } else {
        trendMessage = 'Bagus! Kamu telah mulai mencatat pengeluaran sebesar Rp ${expenseThisWeek.toStringAsFixed(0)} minggu ini. Tetap konsisten ya!';
      }

      final List<AppNotification> mockNotifs = [
        AppNotification(
          id: 'mock_1',
          title: usagePercent >= 100 
              ? 'Anggaran Bulanan Terlampaui!' 
              : usagePercent >= 80 
                  ? 'Anggaran Hampir Penuh (80%++)' 
                  : 'Laporan Pemakaian Anggaran',
          message: usagePercent >= 100
              ? 'Pengeluaran bulananmu sebesar Rp ${totalExpenseMonth.toStringAsFixed(0)} telah MELEBIHI limit anggaran Rp ${limit.toStringAsFixed(0)}.'
              : 'Kamu telah menggunakan ${usagePercent.toStringAsFixed(0)}% anggaran bulanan. Sisa anggaran belanja aman kamu: Rp ${remainingBudget.toStringAsFixed(0)}.',
          category: 'budget',
          timestamp: now.subtract(const Duration(minutes: 5)),
          isRead: false,
        ),
        AppNotification(
          id: 'mock_2',
          title: 'Analisis Belanja Mingguan',
          message: trendMessage,
          category: 'tips',
          timestamp: now.subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        AppNotification(
          id: 'mock_3',
          title: 'Catat Pengeluaran Hari Ini',
          message: hasTxToday 
              ? 'Terima kasih telah disiplin mencatat keuangan hari ini! Laporan Anda kini diperbarui secara real-time.'
              : 'Kamu belum mencatat transaksi keuangan hari ini. Yuk luangkan waktu 1 menit untuk mencatat transaksi agar tidak lupa!',
          category: 'system',
          timestamp: now.subtract(const Duration(hours: 6)),
          isRead: hasTxToday,
        ),
        AppNotification(
          id: 'mock_4',
          title: 'Tips Finansial: Rule 50/30/20',
          message: 'Bagi pendapatanmu: 50% untuk kebutuhan pokok, 30% untuk keinginan, dan 20% untuk tabungan/investasi agar merdeka finansial.',
          category: 'tips',
          timestamp: now.subtract(const Duration(days: 1)),
          isRead: true,
        ),
        AppNotification(
          id: 'mock_5',
          title: 'Keamanan Sesi Akun',
          message: 'Autentikasi biometrik dan sandi pengaman enkripsi AES-256 melindungi data transaksi lokal kamu secara aman.',
          category: 'system',
          timestamp: now.subtract(const Duration(days: 3)),
          isRead: true,
        ),
      ];

      final String mockJson = jsonEncode(mockNotifs.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, mockJson);
      jsonStr = mockJson;
    }

    try {
      final List raw = jsonDecode(jsonStr) as List;
      final list = raw.map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e))).toList();

      // --- INTEGRASI FETCH BLOG DARI API SERVER ---
      List<AppNotification> serverBlogs = [];
      try {
        final blogList = await ApiService.fetchBlogs();
        final Set<String> readBlogIds = (prefs.getStringList('read_blog_ids') ?? []).toSet();
        final Set<String> deletedBlogIds = (prefs.getStringList('deleted_blog_ids') ?? []).toSet();

        for (var blog in blogList) {
          final String blogId = 'blog_${blog['id']}';
          if (deletedBlogIds.contains(blogId)) {
            continue;
          }

          final String categoryVal = blog['category'] ?? 'tips';

          // Map backend category to frontend notification category
          // 'tips' -> 'tips' (Tips Frugal / Tips Finansial)
          // 'promo' -> 'tips'
          // 'update' -> 'system' (Aktivitas)
          String mappedCategory = 'tips';
          if (categoryVal == 'update') {
            mappedCategory = 'system';
          }

          final String? encryptedSlug = blog['encrypted_slug']?.toString();

          // Extract a clean snippet text from HTML content
          String contentRaw = blog['content'] ?? '';
          String cleanMessage = contentRaw.replaceAll(RegExp(r'<[^>]*>'), '').trim();
          if (cleanMessage.length > 120) {
            cleanMessage = '${cleanMessage.substring(0, 120)}...';
          }

          serverBlogs.add(AppNotification(
            id: blogId,
            title: blog['title'] ?? '',
            message: cleanMessage,
            category: mappedCategory,
            timestamp: DateTime.tryParse(blog['published_at'] ?? '') ?? DateTime.now(),
            isRead: readBlogIds.contains(blogId),
            encryptedSlug: encryptedSlug,
            thumbnail: blog['thumbnail']?.toString(),
          ));
        }
      } catch (e) {
        debugPrint("Gagal mengambil blog dari API: $e");
      }

      // Gabungkan local notifications dengan server-fetched blogs
      final allNotifications = [...list, ...serverBlogs];
      
      // Ambil preferensi pengaturan notifikasi aktif/tidak
      final bool showBudget = prefs.getBool('${_settingsKeyPrefix}budget') ?? true;
      final bool showSystem = prefs.getBool('${_settingsKeyPrefix}system') ?? true;
      final bool showTips = prefs.getBool('${_settingsKeyPrefix}tips') ?? true;

      // UX Filtering: Sembunyikan notifikasi dari daftar jika fiturnya dinonaktifkan di Tab Pengaturan
      final filteredList = allNotifications.where((notif) {
        if (notif.category == 'budget') return showBudget;
        if (notif.category == 'system') return showSystem;
        if (notif.category == 'tips') return showTips;
        return true;
      }).toList();

      // Urutkan berdasarkan waktu terbaru
      filteredList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return filteredList;
    } catch (e) {
      return [];
    }
  }

  // 2. Tambah notifikasi baru ke riwayat
  static Future<void> addNotification({
    required String title,
    required String message,
    required String category,
    String? thumbnail,
  }) async {
    // Cek apakah pengaturan untuk kategori ini aktif
    final isEnabled = await getSetting(category);
    if (!isEnabled) return;

    final notifications = await getNotifications();
    final newNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      category: category,
      timestamp: DateTime.now(),
      thumbnail: thumbnail,
    );

    notifications.add(newNotif);

    final prefs = await SharedPreferences.getInstance();
    final String updatedJson = jsonEncode(notifications.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, updatedJson);

    // --- TRIGGER NOTIFIKASI DI LACI STATUS BAR HP ---
    try {
      final int notifId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'high_importance_channel',
        'Pemberitahuan M-Walletku',
        channelDescription: 'Saluran notifikasi promo, tips finansial, dan pembaruan sistem M-Walletku',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      await flutterLocalNotificationsPlugin.show(
        notifId,
        title,
        message,
        platformDetails,
      );
    } catch (e) {
      debugPrint("Gagal menampilkan notifikasi sistem HP: $e");
    }
  }

  // 3. Tandai satu notifikasi sebagai telah dibaca
  static Future<void> markAsRead(String id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id.startsWith('blog_')) {
      final List<String> readBlogIds = prefs.getStringList('read_blog_ids') ?? [];
      if (!readBlogIds.contains(id)) {
        readBlogIds.add(id);
        await prefs.setStringList('read_blog_ids', readBlogIds);
      }
      return;
    }

    final notifications = await getNotifications();
    final localNotifications = notifications.where((n) => !n.id.startsWith('blog_')).toList();
    for (var notif in localNotifications) {
      if (notif.id == id) {
        notif.isRead = true;
        break;
      }
    }
    await prefs.setString(_storageKey, jsonEncode(localNotifications.map((e) => e.toJson()).toList()));
  }

  // 4. Tandai semua notifikasi sebagai telah dibaca
  static Future<void> markAllAsRead() async {
    final prefs = await SharedPreferences.getInstance();
    final notifications = await getNotifications();

    final List<String> readBlogIds = prefs.getStringList('read_blog_ids') ?? [];
    for (var notif in notifications) {
      if (notif.id.startsWith('blog_') && !readBlogIds.contains(notif.id)) {
        readBlogIds.add(notif.id);
      }
    }
    await prefs.setStringList('read_blog_ids', readBlogIds);

    final localNotifications = notifications.where((n) => !n.id.startsWith('blog_')).toList();
    for (var notif in localNotifications) {
      notif.isRead = true;
    }
    await prefs.setString(_storageKey, jsonEncode(localNotifications.map((e) => e.toJson()).toList()));
  }

  // 5. Hapus satu notifikasi
  static Future<void> deleteNotification(String id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id.startsWith('blog_')) {
      final List<String> deletedBlogIds = prefs.getStringList('deleted_blog_ids') ?? [];
      if (!deletedBlogIds.contains(id)) {
        deletedBlogIds.add(id);
        await prefs.setStringList('deleted_blog_ids', deletedBlogIds);
      }
      return;
    }

    final notifications = await getNotifications();
    final localNotifications = notifications.where((n) => !n.id.startsWith('blog_')).toList();
    localNotifications.removeWhere((element) => element.id == id);
    await prefs.setString(_storageKey, jsonEncode(localNotifications.map((e) => e.toJson()).toList()));
  }

  // 6. Bersihkan seluruh riwayat notifikasi
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    await prefs.remove('read_blog_ids');
    
    // Simulasikan penghapusan server blogs dengan memasukkannya ke deleted_blog_ids
    try {
      final blogList = await ApiService.fetchBlogs();
      final List<String> deletedBlogIds = prefs.getStringList('deleted_blog_ids') ?? [];
      for (var blog in blogList) {
        final blogId = 'blog_${blog['id']}';
        if (!deletedBlogIds.contains(blogId)) {
          deletedBlogIds.add(blogId);
        }
      }
      await prefs.setStringList('deleted_blog_ids', deletedBlogIds);
    } catch (_) {}
  }

  // 7. Ambil jumlah notifikasi belum dibaca (Unread Count)
  static Future<int> getUnreadCount() async {
    final notifications = await getNotifications();
    return notifications.where((element) => !element.isRead).length;
  }

  // 8. Pengaturan Switch Notifikasi
  static Future<bool> getSetting(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_settingsKeyPrefix$category') ?? true;
  }

  static Future<void> setSetting(String category, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_settingsKeyPrefix$category', value);
  }

  // 9. Sistem Deteksi & Pemicu Notifikasi Anggaran (Dijalankan pas tambah transaksi)
  static Future<void> checkBudgetLimitAndNotify(double expenseAmount) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Ambil limit anggaran user
    final double limit = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 0.0;
    if (limit <= 0) return;

    // Load data transaksi bulan ini untuk hitung total pengeluaran berjalan
    final String? jsonStr = prefs.getString('transactions_json');
    if (jsonStr == null || jsonStr.isEmpty) return;

    try {
      final List raw = jsonDecode(jsonStr) as List;
      final List<Map<String, dynamic>> all =
          raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();

      final double totalExpenseMonth = all
          .where((e) => e['isExpense'] == true)
          .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

      final double percentageBefore = (totalExpenseMonth - expenseAmount) / limit;
      final double percentageAfter = totalExpenseMonth / limit;

      // Kasus 1: Melebihi 100% Limit Anggaran
      if (percentageAfter >= 1.0 && percentageBefore < 1.0) {
        await addNotification(
          title: 'Anggaran Terlampaui!',
          message: 'Total pengeluaranmu bulan ini telah melebihi limit anggaran Rp ${limit.toStringAsFixed(0)}. Waktunya berhemat!',
          category: 'budget',
        );
      }
      // Kasus 2: Mendekati 80% Limit Anggaran
      else if (percentageAfter >= 0.8 && percentageBefore < 0.8) {
        await addNotification(
          title: 'Anggaran Hampir Penuh (80%)',
          message: 'Pengeluaran bulananmu sudah mencapai 80% dari total limit Rp ${limit.toStringAsFixed(0)}.',
          category: 'budget',
        );
      }
    } catch (_) {}
  }

  // === FIREBASE CLOUD MESSAGING (FCM) INTEGRASI ===

  static Future<void> initFCM(BuildContext context, GlobalKey<NavigatorState> navigatorKey) async {
    final messaging = FirebaseMessaging.instance;

    // 1. Request notifications permissions
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('FCM: Pengguna menyetujui izin notifikasi.');
      
      // 2. Dapatkan token FCM
      String? token = await messaging.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _sendTokenToServer(token);
      }

      // Refresh token listener
      messaging.onTokenRefresh.listen((newToken) async {
        await _sendTokenToServer(newToken);
      });
    }

    // 3. Foreground message listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      if (notification != null) {
        String category = message.data['category'] ?? message.data['type'] ?? 'system';
        if (category == 'blog') {
          category = 'tips';
        }
        addNotification(
          title: notification.title ?? '',
          message: notification.body ?? '',
          category: category,
        );
      }
    });

    // 4. Background message tap listener
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message.data, navigatorKey);
    });

    // 5. Terminated state message tap listener (Cold Start)
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage.data, navigatorKey);
    }
  }

  static Future<void> syncFcmToken() async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        debugPrint('FCM Sync Token: $token');
        await _sendTokenToServer(token);
      }
    } catch (e) {
      debugPrint("FCM Sync Token Error: $e");
    }
  }

  static Future<void> _sendTokenToServer(String token) async {
    try {
      final success = await ApiService.syncFcmTokenToServer(token);
      if (success) {
        debugPrint("FCM Token successfully synced to server.");
      }
    } catch (e) {
      debugPrint("FCM Error: Gagal memperbarui FCM Token ke server: $e");
    }
  }

  static void _handleNotificationTap(Map<String, dynamic> data, GlobalKey<NavigatorState> navigatorKey) {
    if (data['type'] == 'blog' && data['encrypted_slug'] != null) {
      final encryptedSlug = data['encrypted_slug'].toString();
      final title = data['title'] ?? 'Blog Baru';
      final body = data['body'] ?? 'Baca artikel terbaru sekarang!';
      final thumbnail = data['thumbnail']?.toString();

      // Simpan ke in-app notification list
      addNotification(
        title: title,
        message: body,
        category: 'tips',
        thumbnail: thumbnail,
      );

      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => BlogDetailPage(encryptedSlug: encryptedSlug),
        ),
      );
    }
  }
}
