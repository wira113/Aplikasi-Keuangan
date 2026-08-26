import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class ParsedMBankingTransaction {
  final String title;
  final String body;
  final String bankName;
  final double amount;
  final String type; // 'pengeluaran' or 'pemasukan'
  final String category;
  final DateTime timestamp;

  ParsedMBankingTransaction({
    required this.title,
    required this.body,
    required this.bankName,
    required this.amount,
    required this.type,
    required this.category,
    required this.timestamp,
  });
}

class NotificationParserService {
  // Key SharedPreferences untuk toggle auto-catat m-Banking
  static const String keyAutoRecordMBanking = 'notif_auto_record_mbanking';

  /// Mendapatkan status toggle auto-catat m-Banking
  static Future<bool> isAutoRecordEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyAutoRecordMBanking) ?? true;
  }

  /// Mengubah status toggle auto-catat m-Banking
  static Future<void> setAutoRecordEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyAutoRecordMBanking, enabled);
  }

  /// Parser Utama: Mendeteksi & mengekstrak data transaksi dari judul & isi notifikasi m-Banking/E-Wallet
  static ParsedMBankingTransaction? parseNotificationText(String title, String body) {
    final String combined = '$title $body'.toLowerCase();

    // 1. Identifikasi Nama Bank / E-Wallet
    String bankName = 'm-Banking';
    if (combined.contains('bca') || combined.contains('mybca') || combined.contains('m-bca')) {
      bankName = 'BCA';
    } else if (combined.contains('mandiri') || combined.contains('livin')) {
      bankName = 'Mandiri';
    } else if (combined.contains('brimo') || combined.contains('bri')) {
      bankName = 'BRI';
    } else if (combined.contains('bni')) {
      bankName = 'BNI';
    } else if (combined.contains('gopay') || combined.contains('gojek')) {
      bankName = 'GoPay';
    } else if (combined.contains('ovo')) {
      bankName = 'OVO';
    } else if (combined.contains('dana')) {
      bankName = 'DANA';
    } else if (combined.contains('shopeepay') || combined.contains('shopee')) {
      bankName = 'ShopeePay';
    }

    // 2. Identifikasi Tipe Transaksi (Pemasukan vs Pengeluaran)
    String type = 'pengeluaran'; // Default
    if (combined.contains('masuk') ||
        combined.contains('diterima') ||
        combined.contains('pemasukan') ||
        combined.contains('top up dari') ||
        combined.contains('kredit')) {
      type = 'pemasukan';
    }

    // 3. Ekstraksi Nominal Uang menggunakan RegEx
    double amount = 0;
    // Match "Rp 150.000", "Rp150000", "Rp 150,000", "150.000"
    final RegExp rpRegex = RegExp(r'(?:rp\.?|idr)\s*([\d.,]+)', caseSensitive: false);
    final match = rpRegex.firstMatch(combined);

    if (match != null) {
      String cleanStr = match.group(1)!;
      // Normalisasi format Indonesia (150.000 -> 150000)
      if (cleanStr.contains('.')) {
        cleanStr = cleanStr.replaceAll('.', '').replaceAll(',', '.');
      } else if (cleanStr.contains(',')) {
        cleanStr = cleanStr.replaceAll(',', '');
      }
      amount = double.tryParse(cleanStr) ?? 0;
    }

    if (amount <= 0) {
      // RegEx cadangan tanpa 'Rp' (misal: "Transfer 50.000 ke...")
      final RegExp numRegex = RegExp(r'\b(\d{1,3}(?:\.\d{3})+)\b');
      final numMatch = numRegex.firstMatch(combined);
      if (numMatch != null) {
        String cleanStr = numMatch.group(1)!.replaceAll('.', '');
        amount = double.tryParse(cleanStr) ?? 0;
      }
    }

    // Jika tidak ada nominal uang terdeteksi, abaikan (bukan notifikasi transaksi)
    if (amount <= 0) {
      return null;
    }

    // 4. Kategori Transaksi
    String category = 'm-Banking';
    if (combined.contains('transfer')) {
      category = 'Transfer';
    } else if (combined.contains('qris') || combined.contains('bayar') || combined.contains('pembayaran')) {
      category = 'Belanja';
    } else if (combined.contains('makanan') || combined.contains('gofood') || combined.contains('shopeefood')) {
      category = 'Makanan & Minuman';
    }

    return ParsedMBankingTransaction(
      title: title,
      body: body,
      bankName: bankName,
      amount: amount,
      type: type,
      category: category,
      timestamp: DateTime.now(),
    );
  }

  /// Proses otomatis mencatat transaksi dari notifikasi yang masuk
  static Future<bool> processAndRecordNotification(
    BuildContext context, {
    required String title,
    required String body,
    bool showSnackBarNotice = true,
  }) async {
    final bool isEnabled = await isAutoRecordEnabled();
    if (!isEnabled) return false;

    final ParsedMBankingTransaction? parsed = parseNotificationText(title, body);
    if (parsed == null || parsed.amount <= 0) {
      return false; // Bukan notifikasi transaksi uang
    }

    try {
      // Simpan transaksi ke backend API & penyimpanan lokal
      final String note = 'Auto-Record (${parsed.bankName}): ${parsed.title}';
      
      await ApiService.createTransaction(
        type: parsed.type,
        amount: parsed.amount,
        category: parsed.category,
        description: note,
        date: DateTime.now().toIso8601String().split('T')[0],
      );

      // Tampilkan notifikasi lokal di status bar HP
      final String formattedAmount = 'Rp ${parsed.amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
      
      if (showSnackBarNotice && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📲 Auto-Record ${parsed.bankName} Berhasil!',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                      ),
                      Text(
                        '${parsed.type == "pengeluaran" ? "-" : "+"}$formattedAmount (${parsed.category})',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: parsed.type == 'pengeluaran' ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }

      return true;
    } catch (e) {
      debugPrint('Gagal auto-record transaksi notifikasi: $e');
      return false;
    }
  }
}