import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Transaksi/transaksi.dart';
import 'package:image_picker/image_picker.dart';
import '../profile_account/profile.dart'; // Import path baru
import '../main.dart'; // Import isDarkModeNotifier
import '../services/icon_helper.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart'; // Tambahkan ini
import '../profile_account/notifikasi_page.dart'; // Tambahkan ini
import '../responsive_helper.dart';
import 'package:url_launcher/url_launcher.dart'; // Tambahkan ini
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../services/currency_formatter.dart';


class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _currentIndex = 0;
  bool _isInitialLoading = true; // Loading state saat pertama kali load data
  String _userName = 'User';
  String _userRole = 'user'; // Status role akun (free/premium)
  int _unreadCount = 0; // Tambahkan ini
  final GlobalKey<TransaksiPageState> _transaksiKey = GlobalKey<TransaksiPageState>();
  final List<Map<String, dynamic>> _aiChatMessages = [];
  String _currentAiSessionId = '';

  // ─── Filter bulan & tahun dinamis ──────────────────────────────
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  final List<String> _indoMonthsFull = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  final List<String> _indoMonthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  // Helper untuk mengecek apakah transaksi berada di bulan & tahun terpilih
  bool _isTransactionInMonthAndYear(Map<String, dynamic> t, int selectedMonth, int selectedYear) {
    final String dateStr = (t['date'] as String? ?? '').trim();
    
    // Jika dipilih 0 ("Semua Bulan"), tampilkan semua transaksi di tahun terpilih
    if (selectedMonth == 0) {
      if (dateStr == 'Hari Ini' || dateStr == 'Kemarin') {
        final now = DateTime.now();
        return now.year == selectedYear;
      }
      final DateTime? parsed = DateTime.tryParse(dateStr);
      if (parsed != null) {
        return parsed.year == selectedYear;
      }
      final parts = dateStr.split(' ');
      if (parts.length >= 3) {
        final int? year = int.tryParse(parts.last);
        return year == selectedYear;
      }
      return true; // Fallback jika format tanggal custom
    }

    if (dateStr == 'Hari Ini' || dateStr == 'Kemarin') {
      final now = DateTime.now();
      return now.month == selectedMonth && now.year == selectedYear;
    }
    
    // Cek jika dateStr dalam format ISO DateTime (misal: 2026-07-29T16:56:14)
    final DateTime? parsedIso = DateTime.tryParse(dateStr);
    if (parsedIso != null) {
      return parsedIso.month == selectedMonth && parsedIso.year == selectedYear;
    }

    final parts = dateStr.split(' ');
    if (parts.length >= 3) {
      final String monthStr = parts[parts.length - 2].toLowerCase();
      final int? year = int.tryParse(parts.last);
      
      if (year == selectedYear) {
        // Cek nama bulan full
        final int monthIdxFull = _indoMonthsFull.indexWhere((m) => m.toLowerCase() == monthStr);
        if (monthIdxFull != -1) {
          return (monthIdxFull + 1) == selectedMonth;
        }
        
        // Cek nama bulan singkat
        final int monthIdxShort = _indoMonthsShort.indexWhere((m) => m.toLowerCase() == monthStr);
        if (monthIdxShort != -1) {
          return (monthIdxShort + 1) == selectedMonth;
        }
      }
    }
    return false;
  }

  List<Map<String, dynamic>> _getTransactionsForMonthLabel(
      List<Map<String, dynamic>> allTx, String targetMonthLabel) {
    final cleanLabel = targetMonthLabel.replaceFirst('Total ', '').trim();
    return allTx.where((t) {
      final String dateStr = (t['date'] as String? ?? '').trim();
      final parts = dateStr.split(' ');
      String monthKey;
      String yearStr;

      if (parts.length >= 3) {
        final String monthName = parts[parts.length - 2];
        yearStr = parts.last;
        monthKey = '$monthName $yearStr';
      } else if (dateStr == 'Hari Ini' || dateStr == 'Kemarin') {
        final now = DateTime.now();
        yearStr = now.year.toString();
        monthKey = '${_monthNameFull(now.month)} $yearStr';
      } else {
        monthKey = dateStr;
        yearStr = '';
      }

      return monthKey.toLowerCase() == cleanLabel.toLowerCase();
    }).toList();
  }

  // ─── Data keuangan dinamis dari SharedPreferences ─────────────────
  double _totalPemasukan = 0;
  double _totalPengeluaran = 0;
  double _sisaSaldo = 0;

  // 3 pengeluaran terakhir (dari transaksi tersimpan)
  List<Map<String, dynamic>> _recentExpenses = [];

  // Rekap bulanan: key = label bulan, value = {income, expense, sisa}
  List<Map<String, dynamic>> _monthlyData = [];

  List<double> _savingPoints = [];
  double _averageSavingPercentage = 0;
  double _budgetLimit = 0;
  List<Map<String, dynamic>> _allTransactions = [];

  // ─── STATE FINANCIAL ASSISTANT & TABUNGAN ───
  int _assistantState = 0; // 0: Normal, 1: Awaiting Allocation, 2: Awaiting Confirmation, 3: Awaiting Create Target, 4: Confirm Income/Expense for Image Only
  double _pendingIncomeAmount = 0.0;
  String _pendingIncomeTitle = '';
  List<ParsedAllocation> _pendingAllocations = [];
  String _pendingNewTargetName = '';
  double _pendingNewTargetAmount = 0.0;
  String? _pendingTransactionImagePath;
  String? _pendingTransactionDescription;
  String _pendingTransactionPaymentMethod = 'Cash';

  List<Map<String, dynamic>> _savingsTargets = [];
  final Set<int> _expandedSavingsTargets = {}; // Menyimpan ID target tabungan yang sedang di-expand
  Map<String, dynamic>? _behavioralAlertData; // Data smart alert lonjakan pengeluaran perilaku

  @override
  void initState() {
    super.initState();
    _loadAllData();
    // _loadAIChatHistory(); // Di-comment agar tidak otomatis memuat percakapan lama saat aplikasi dibuka
    NotificationService.syncFcmToken();
  }

  // Load semua data dari SharedPreferences
  Future<void> _loadAllData() async {
    try {
      // Sinkronisasi data transaksi terbaru dari server database
      await ApiService.syncTransactionsWithLocalStorage();

      final prefs = await SharedPreferences.getInstance();

      final String savedRole = prefs.getString('user_role') ?? 'user';

      // Nama user
      String? savedName = prefs.getString('user_name');
      if (savedName == null || savedName.isEmpty) {
        savedName = prefs.getString('registered_name');
      }

      final double savedLimit = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 0.0;

      double monthIncome = 0;
      double monthExpense = 0;
      List<Map<String, dynamic>> recent = [];
      List<Map<String, dynamic>> monthly = [];
      List<double> tempSavingPoints = [];
      double tempAverage = 0;
      List<Map<String, dynamic>> all = [];

      final List<dynamic>? decoded = await ApiService.getLocalTransactions();
      if (decoded != null) {
        try {
          all = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();

          // 1. Hitung pemasukan dan pengeluaran khusus untuk bulan dan tahun terpilih
          monthIncome = all
              .where((e) => e['isExpense'] == false && _isTransactionInMonthAndYear(e, _selectedMonth, _selectedYear))
              .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

          monthExpense = all
              .where((e) => e['isExpense'] == true && _isTransactionInMonthAndYear(e, _selectedMonth, _selectedYear))
              .fold(0.0, (sum, e) => sum + ((e['numericAmount'] as num?)?.toDouble() ?? 0));

          // 2. 3 pengeluaran terakhir di bulan terpilih
          recent = all
              .where((e) => e['isExpense'] == true && _isTransactionInMonthAndYear(e, _selectedMonth, _selectedYear))
              .take(3)
              .toList();

          // 3. Rekap bulanan untuk tahun terpilih (untuk grafik sparkline & list di bawah)
          final Map<String, Map<String, double>> grouped = {};
          for (final t in all) {
            final String dateStr = (t['date'] as String? ?? '').trim();
            final parts = dateStr.split(' ');
            String monthKey;
            String yearStr;

            if (parts.length >= 3) {
              final String monthName = parts[parts.length - 2];
              yearStr = parts.last;
              monthKey = '$monthName $yearStr';
            } else if (dateStr == 'Hari Ini' || dateStr == 'Kemarin') {
              final now = DateTime.now();
              yearStr = now.year.toString();
              monthKey = '${_monthNameFull(now.month)} $yearStr';
            } else {
              monthKey = dateStr;
              yearStr = '';
            }

            // Hanya hitung rekap bulanan untuk transaksi di tahun terpilih (selectedYear)
            if (yearStr == _selectedYear.toString()) {
              grouped.putIfAbsent(monthKey, () => {'income': 0, 'expense': 0});
              if (t['isExpense'] == true) {
                grouped[monthKey]!['expense'] = (grouped[monthKey]!['expense'] ?? 0) +
                    ((t['numericAmount'] as num?)?.toDouble() ?? 0);
              } else {
                grouped[monthKey]!['income'] = (grouped[monthKey]!['income'] ?? 0) +
                    ((t['numericAmount'] as num?)?.toDouble() ?? 0);
              }
            }
          }

          // Ubah ke list
          List<Map<String, dynamic>> monthlyFiltered = grouped.entries.map((e) {
            final inc = e.value['income'] ?? 0;
            final exp = e.value['expense'] ?? 0;
            final sisa = inc - exp;
            return {
              'month': e.key,
              'income': inc,
              'expense': exp,
              'sisa': sisa,
            };
          }).toList();

          // Urutkan berdasarkan bulan (Januari -> Desember)
          monthlyFiltered.sort((a, b) {
            final aMonth = a['month'].toString().split(' ').first.toLowerCase();
            final bMonth = b['month'].toString().split(' ').first.toLowerCase();
            
            final aIdx = _indoMonthsFull.indexWhere((m) => m.toLowerCase() == aMonth);
            final bIdx = _indoMonthsFull.indexWhere((m) => m.toLowerCase() == bMonth);
            
            return aIdx.compareTo(bIdx);
          });

          // Simpan versi kronologis untuk chart
          double totalPct = 0;
          for (final m in monthlyFiltered) {
            final double inc = (m['income'] as num?)?.toDouble() ?? 0.0;
            final double exp = (m['expense'] as num?)?.toDouble() ?? 0.0;
            final double sisa = inc - exp;
            
            double pct = 0.0;
            if (inc > 0) {
              pct = (sisa / inc) * 100;
            } else if (sisa < 0) {
              pct = -100.0;
            }
            tempSavingPoints.add(pct);
            totalPct += pct;
          }

          // Untuk list Rekap Bulanan di bawah: urutkan dari terbaru di atas
          monthly = monthlyFiltered.reversed.toList();
          tempAverage = monthlyFiltered.isNotEmpty ? totalPct / monthlyFiltered.length : 0;

        } catch (_) {}
      }

      final int unread = await NotificationService.getUnreadCount();
      final List<Map<String, dynamic>> targets = await _loadSavingsTargets();

      Map<String, dynamic>? alertData;
      try {
        final headerRes = await ApiService.getAiHeader();
        if (headerRes != null && headerRes['status'] == 'success') {
          alertData = headerRes['data']?['behavioral_alert'] as Map<String, dynamic>?;
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _isInitialLoading = false;
          _userRole = savedRole;
          if (savedName != null && savedName.isNotEmpty) _userName = savedName;
          _totalPemasukan = monthIncome;
          _totalPengeluaran = monthExpense;
          _sisaSaldo = monthIncome - monthExpense;
          _recentExpenses = recent;
          _monthlyData = monthly;
          _savingPoints = tempSavingPoints;
          _allTransactions = all;
          _averageSavingPercentage = tempAverage;
          _budgetLimit = savedLimit;
          _unreadCount = unread;
          _savingsTargets = targets;
          _behavioralAlertData = alertData;
        });
      }
    } catch (_) {
      // [F4 FIX] Pastikan loading state selesai DAN beri info ke user jika gagal
      if (mounted) {
        setState(() => _isInitialLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat data terbaru. Menampilkan data cache lokal.'),
            backgroundColor: Color(0xFFE67E22),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }



  String _monthNameFull(int m) {
    const names = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return names[m - 1];
  }

  // Helper format Rupiah
  String _formatRupiah(double val) {
    if (val >= 1000000) {
      return 'Rp ${(val / 1000000).toStringAsFixed(val % 1000000 == 0 ? 0 : 1)}Jt';
    } else if (val >= 1000) {
      return 'Rp ${(val / 1000).toStringAsFixed(0)}Rb';
    }
    return 'Rp ${val.toStringAsFixed(0)}';
  }

  String _formatRupiahFull(double val) {
    return 'Rp. ${val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  // ignore: unused_element
  Future<void> _loadAIChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? stored = prefs.getString('ai_chat_history');
      if (stored != null && stored.isNotEmpty) {
        // [SECURITY] Dekripsi data chat lokal terenkripsi AES-256 (fallback otomatis jika plain)
        String? decrypted = await ApiService.decryptTransactions(stored);
        final String jsonToDecode = decrypted ?? stored;
        final List<dynamic> decoded = jsonDecode(jsonToDecode);
        setState(() {
          _aiChatMessages.clear();
          _aiChatMessages.addAll(decoded.map((item) {
            final map = Map<String, dynamic>.from(item as Map);
            if (map['image_path'] != null) {
              map['image'] = File(map['image_path'] as String);
            }
            return map;
          }).toList());
        });
      } else {
        setState(() {
          _aiChatMessages.clear();
          _aiChatMessages.add({
            'sender': 'ai',
            'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
          });
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat riwayat chat AI: $e");
    }
  }

  Future<void> _saveAIChatHistory() async {
    try {
      if (_currentAiSessionId.isEmpty) {
        _currentAiSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      }

      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> serializableList = _aiChatMessages.map((msg) {
        final map = {
          'sender': msg['sender'],
          'text': msg['text'],
        };
        if (msg['image'] != null && msg['image'] is File) {
          map['image_path'] = (msg['image'] as File).path;
        } else if (msg['image_path'] != null) {
          map['image_path'] = msg['image_path'];
        }
        return map;
      }).toList();

      // [SECURITY] Enkripsi pesan chat sebelum disimpan ke SharedPreferences (AES-256 Keystore)
      final String jsonStr = jsonEncode(serializableList);
      final String encrypted = await ApiService.encryptTransactions(jsonStr);
      await prefs.setString('ai_chat_history', encrypted);

      // Synchronize with Database Backend (Permanen & Enkripsi Server)
      String title = 'Konsultasi AI';
      for (var msg in _aiChatMessages) {
        if (msg['sender'] == 'user' && msg['text'] != null && (msg['text'] as String).trim().isNotEmpty) {
          title = (msg['text'] as String).trim();
          if (title.length > 35) title = '${title.substring(0, 35)}...';
          break;
        }
      }

      await ApiService.saveAiChatHistory(_currentAiSessionId, title, serializableList);
    } catch (e) {
      debugPrint("Gagal menyimpan riwayat chat AI: $e");
    }
  }

  void _showAiHistoryDrawer(BuildContext context, StateSetter setStateSheet, List<Map<String, dynamic>> messages) async {
    final isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF021B37);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: ApiService.getAiChatHistories(),
          builder: (context, snapshot) {
            List<Map<String, dynamic>> histories = snapshot.data ?? [];
            return StatefulBuilder(
              builder: (context, setDrawerState) {
                return Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.history_rounded, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                              const SizedBox(width: 8),
                              Text(
                                'Riwayat Percakapan AI',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              // OPSI 1: TOMBOL ICON HAPUS SEMUA RIWAYAT
                              if (histories.isNotEmpty)
                                IconButton(
                                  tooltip: 'Hapus Semua Riwayat',
                                  icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 22),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dialogCtx) {
                                        return AlertDialog(
                                          backgroundColor: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          title: Text(
                                            'Hapus Semua Riwayat?',
                                            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          content: Text(
                                            'Apakah Anda yakin ingin menghapus SELURUH riwayat percakapan AI?',
                                            style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87, fontSize: 13),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(dialogCtx),
                                              child: Text('Batal', style: TextStyle(color: isDarkMode ? Colors.white60 : Colors.grey[700])),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFFE74C3C),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              onPressed: () async {
                                                Navigator.pop(dialogCtx);
                                                for (var h in histories) {
                                                  final sId = h['session_id'] ?? '';
                                                  if (sId.isNotEmpty) {
                                                    await ApiService.deleteAiChatHistory(sId);
                                                  }
                                                }
                                                final prefs = await SharedPreferences.getInstance();
                                                await prefs.remove('ai_chat_history');

                                                setDrawerState(() {
                                                  histories.clear();
                                                });
                                                setStateSheet(() {
                                                  messages.clear();
                                                  messages.add({
                                                    'sender': 'ai',
                                                    'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
                                                  });
                                                });
                                                _currentAiSessionId = '';
                                              },
                                              child: const Text('Hapus Semua', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              IconButton(
                                tooltip: 'Tutup',
                                icon: Icon(Icons.close, color: textColor),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: snapshot.connectionState == ConnectionState.waiting
                            ? ListView.builder(
                                itemCount: 5,
                                itemBuilder: (context, index) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36, height: 36,
                                        decoration: BoxDecoration(
                                          color: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade200,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              height: 12,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 10,
                                              width: 120,
                                              decoration: BoxDecoration(
                                                color: isDarkMode ? const Color(0xFF1A2E4A) : Colors.grey.shade100,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : histories.isEmpty
                                ? Center(
                                    child: Text(
                                      'Belum ada riwayat tersimpan di server.',
                                      style: TextStyle(color: isDarkMode ? Colors.white54 : Colors.black45, fontSize: 13),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: histories.length,
                                    separatorBuilder: (ctx, idx) => Divider(color: isDarkMode ? Colors.white12 : Colors.black12),
                                    itemBuilder: (ctx, index) {
                                      final item = histories[index];
                                      final title = item['title'] ?? 'Percakapan AI';
                                      final rawDate = item['created_at'] ?? '';
                                      final sessionId = item['session_id'] ?? '';

                                      String formattedDate = rawDate;
                                      if (rawDate.isNotEmpty) {
                                        try {
                                          final dt = DateTime.parse(rawDate).toLocal();
                                          final monthName = (dt.month >= 1 && dt.month <= 12) ? _indoMonthsFull[dt.month - 1] : '';
                                          formattedDate = "${dt.day} $monthName ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
                                        } catch (_) {}
                                      }

                                      return ListTile(
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        leading: CircleAvatar(
                                          backgroundColor: isDarkMode ? const Color(0xFF1E3A5F) : const Color(0xFFE8F4FC),
                                          child: Icon(Icons.chat_bubble_outline_rounded, size: 18, color: isDarkMode ? Colors.white70 : const Color(0xFF03254C)),
                                        ),
                                        title: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textColor),
                                        ),
                                        subtitle: Text(
                                          formattedDate,
                                          style: TextStyle(fontSize: 11, color: isDarkMode ? Colors.white54 : Colors.black54),
                                        ),
                                        // OPSI 2: TOMBOL ICON HAPUS 1 PER 1
                                        trailing: IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                                          tooltip: 'Hapus Riwayat Ini',
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (dialogCtx) {
                                                return AlertDialog(
                                                  backgroundColor: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                                  title: Text(
                                                    'Hapus Riwayat Chat?',
                                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                                                  ),
                                                  content: Text(
                                                    'Apakah Anda yakin ingin menghapus sesi percakapan "$title" ini?',
                                                    style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87, fontSize: 13),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(dialogCtx),
                                                      child: Text('Batal', style: TextStyle(color: isDarkMode ? Colors.white60 : Colors.grey[700])),
                                                    ),
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: const Color(0xFFE74C3C),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                      ),
                                                      onPressed: () async {
                                                        Navigator.pop(dialogCtx);
                                                        final success = await ApiService.deleteAiChatHistory(sessionId);
                                                        if (success) {
                                                          setDrawerState(() {
                                                            histories.removeAt(index);
                                                          });
                                                          if (_currentAiSessionId == sessionId) {
                                                            setStateSheet(() {
                                                              messages.clear();
                                                              messages.add({
                                                                'sender': 'ai',
                                                                'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
                                                              });
                                                            });
                                                            _currentAiSessionId = '';
                                                          }
                                                        }
                                                      },
                                                      child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                        onTap: () {
                                          Navigator.pop(context);
                                          List<dynamic> sessionMsgs = [];
                                          if (item['messages'] is String) {
                                            try {
                                              sessionMsgs = jsonDecode(item['messages'] as String);
                                            } catch (e) {
                                              debugPrint("Gagal decode messages JSON: $e");
                                            }
                                          } else if (item['messages'] is List) {
                                            sessionMsgs = item['messages'] as List;
                                          }

                                          final List<Map<String, dynamic>> loadedMessages = sessionMsgs.map((m) {
                                            final map = Map<String, dynamic>.from(m as Map);
                                            if (map['image_path'] != null && (map['image_path'] as String).isNotEmpty) {
                                              map['image'] = File(map['image_path'] as String);
                                            }
                                            return map;
                                          }).toList();

                                          if (loadedMessages.isEmpty) {
                                            loadedMessages.add({
                                              'sender': 'ai',
                                              'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
                                            });
                                          }

                                          setState(() {
                                            _currentAiSessionId = sessionId;
                                            _aiChatMessages.clear();
                                            _aiChatMessages.addAll(loadedMessages);
                                          });

                                          setStateSheet(() {});
                                        },
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ─── HELPER DATABASE LOKAL TARGET TABUNGAN ───
  Future<List<Map<String, dynamic>>> _loadSavingsTargets() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString('saving_targets_json');
    if (jsonStr == null || jsonStr.isEmpty) {
      // Inisialisasi target tabungan default (kosong untuk akun baru)
      final List<Map<String, dynamic>> defaultTargets = [];
      await prefs.setString('saving_targets_json', jsonEncode(defaultTargets));
      return defaultTargets;
    }
    try {
      final List decoded = jsonDecode(jsonStr);
      List<Map<String, dynamic>> targets = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      
      // Auto-clean: Hapus tabungan bawaan lama (Laptop & Dana Darurat) jika belum ada dananya
      final int initialLength = targets.length;
      targets.removeWhere((t) =>
        (t['name'] == 'Laptop' || t['name'] == 'Dana Darurat') &&
        ((t['currentAmount'] as num?)?.toDouble() ?? 0.0) == 0.0
      );

      if (targets.length != initialLength) {
        await prefs.setString('saving_targets_json', jsonEncode(targets));
      }

      return targets;
    } catch (e) {
      return [];
    }
  }

  // Pemetaan kode ikon ke IconData untuk target tabungan
  IconData _getSavingIcon(String? iconName) {
    switch (iconName) {
      case 'car':
        return Icons.directions_car_rounded;
      case 'computer':
        return Icons.laptop_mac_rounded;
      case 'motorcycle':
        return Icons.two_wheeler_rounded;
      case 'emergency':
        return Icons.shield_rounded;
      case 'house':
        return Icons.home_rounded;
      case 'travel':
        return Icons.flight_takeoff_rounded;
      case 'savings':
      default:
        return Icons.savings_rounded;
    }
  }

  Future<void> _createNewSavingsTarget(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final targets = await _loadSavingsTargets();
      
      // Mencegah duplikasi nama target dari asisten AI
      final bool exists = targets.any((t) => (t['name'] as String).toLowerCase() == name.toLowerCase());
      if (exists) {
        debugPrint("Target '$name' sudah terdaftar, membatalkan pembuatan duplikat.");
        return;
      }
      
      int maxId = 0;
      for (var t in targets) {
        int id = (t['id'] as num?)?.toInt() ?? 0;
        if (id > maxId) maxId = id;
      }
      
      targets.add({
        "id": maxId + 1,
        "name": name,
        "targetAmount": _pendingNewTargetAmount,
        "currentAmount": 0.0,
        "icon": "savings", // default dari AI
      });
      
      await prefs.setString('saving_targets_json', jsonEncode(targets));
      await _loadAllData();
    } catch (e) {
      debugPrint("Gagal membuat target baru: $e");
    }
  }

  Future<bool> _saveIncomeAndAllocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Tentukan apakah berupa pengeluaran atau pemasukan
      // Pemasukan jika judul mengandung kata kunci pemasukan / tidak mengandung kata belanja
      final bool txIsExpense = _pendingAllocations.isEmpty && 
          (_pendingIncomeTitle.toLowerCase().contains('beli') || 
           _pendingIncomeTitle.toLowerCase().contains('bayar') || 
           _pendingIncomeTitle.toLowerCase().contains('belanja'));
      
      final String desc = _pendingTransactionDescription ?? 'Dicatat otomatis oleh Asisten AI';

      final response = await ApiService.createTransaction(
        type: txIsExpense ? 'expense' : 'income',
        amount: _pendingIncomeAmount,
        category: txIsExpense ? 'Belanja|$_pendingIncomeTitle' : 'Gaji|$_pendingIncomeTitle',
        description: desc,
        date: DateTime.now().toIso8601String(),
      );

      if (response['data'] != null) {
        // Jika sukses sinkron ke server Laravel, simpan ke lokal dan update target tabungan
        if (_pendingAllocations.isNotEmpty) {
          final List<Map<String, dynamic>> targets = await _loadSavingsTargets();
          
          for (var alloc in _pendingAllocations) {
            for (var target in targets) {
              if ((target['name'] as String).toLowerCase() == alloc.targetName.toLowerCase()) {
                final double current = (target['currentAmount'] as num?)?.toDouble() ?? 0.0;
                target['currentAmount'] = current + alloc.amount;
              }
            }
          }
          
          await prefs.setString('saving_targets_json', jsonEncode(targets));
        }

        await _loadAllData();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Gagal menyimpan transaksi AI: $e");
      return false;
    }
  }

  List<ParsedAllocation> _parseAllocations(
    String text,
    double totalIncomeAmount,
    List<Map<String, dynamic>> existingTargets,
  ) {
    final List<ParsedAllocation> allocations = [];
    final String textLower = text.toLowerCase().trim();

    // Deteksi khusus jika ada niat membuat tabungan baru (kata kunci: buat/bikin/tambah/buatkan + tabungan)
    final RegExp createTargetPattern = RegExp(
      r'(?:buatkan|buat|bikin|tambah|tambahkan)(?:\s+saya)?\s+tabungan\s+(?:baru\s+)?(?:namanya\s+|bernama\s+)?(.+?)\s+(?:untuk\s+)?(?:nominal\s+awal|target|sasaran|sebesar|nominal)?\s*(\d+[\d.,\s]*(?:juta|jt|ribu|rb|ratus)?)',
      caseSensitive: false
    );
    final createMatch = createTargetPattern.firstMatch(textLower);
    if (createMatch != null) {
      final String rawTarget = createMatch.group(1)!.trim();
      final String rawAmount = createMatch.group(2)!.trim();
      
      double? amount = _extractAmountFromText(rawAmount);
      if (amount != null && amount > 0) {
        String cleanTargetName = rawTarget
            .replaceAll(RegExp(r'^(untuk|ke|buat|nama|yaitu|dengan)\s+', caseSensitive: false), '')
            .trim();
            
        if (cleanTargetName.isNotEmpty) {
          // Jadikan Title Case agar rapi di UI
          final titleCaseName = cleanTargetName.split(' ').map((word) {
            if (word.isEmpty) return '';
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          }).join(' ');
          
          allocations.add(ParsedAllocation(titleCaseName, amount));
          return allocations;
        }
      }
    }

    // 1. Cek apakah user memilih berdasarkan nomor urut (contoh: "1", "2", "3", "pilih 1", "nomor 2")
    final RegExp indexPattern = RegExp(r'^(?:pilih\s+|nomor\s+|no\.\s*|#)?(\d+)(?:\s+.*)?$');
    final matchIndex = indexPattern.firstMatch(textLower);
    if (matchIndex != null) {
      final int idx = int.parse(matchIndex.group(1)!) - 1;
      if (idx >= 0 && idx < existingTargets.length) {
        final targetName = existingTargets[idx]['name'] as String;
        double targetAmount = totalIncomeAmount;
        final double? parsedAmount = _extractAmountFromText(textLower);
        if (parsedAmount != null && parsedAmount > 0) {
          targetAmount = parsedAmount;
        }
        allocations.add(ParsedAllocation(targetName, targetAmount));
        return allocations;
      }
    }

    // 2. Cek apakah pesan mencocokkan nama tabungan terdaftar (contoh: "Laptop", "Dana Darurat")
    for (int i = 0; i < existingTargets.length; i++) {
      final String targetName = existingTargets[i]['name'] as String;
      final String nameLower = targetName.toLowerCase();
      if (textLower.contains(nameLower)) {
        double targetAmount = totalIncomeAmount;
        if (!textLower.contains('semua') && !textLower.contains('full')) {
          final double? parsedAmount = _extractAmountFromText(textLower);
          if (parsedAmount != null && parsedAmount > 0) {
            targetAmount = parsedAmount;
          }
        }
        allocations.add(ParsedAllocation(targetName, targetAmount));
        return allocations;
      }
    }

    // 3. Fallback parser standar: Misal "2 juta ke Laptop", "100rb untuk Dana Darurat"
    final lines = text.split(RegExp(r'[\n,]'));
    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      var cleanLine = trimmed
          .replaceAll(RegExp(r'^[•\-\*\s]+'), '')
          .replaceAll(RegExp(r'^(?:alokasikan|masukkan|masukan|simpan)\s+', caseSensitive: false), '')
          .replaceAll(RegExp(r'^untuk\s+', caseSensitive: false), '');

      final parts = cleanLine.split(RegExp(r'\s+(?:ke|untuk|di|pada)\s+', caseSensitive: false));
      if (parts.length >= 2) {
        final amountPart = parts[0].trim();
        var targetPart = parts[1].trim();

        final int? numIdx = int.tryParse(targetPart);
        if (numIdx != null && numIdx >= 1 && numIdx <= existingTargets.length) {
          targetPart = existingTargets[numIdx - 1]['name'] as String;
        }

        double finalAmount = _extractAmountFromText(amountPart) ?? totalIncomeAmount;
        allocations.add(ParsedAllocation(targetPart, finalAmount));
      }
    }

    return allocations;
  }

  double? _extractAmountFromText(String text) {
    final amountClean = text.toLowerCase().replaceAll(RegExp(r'[^\d\.\,a-z]'), '');
    double multiplier = 1;
    if (amountClean.contains('juta') || amountClean.contains('jt')) {
      multiplier = 1000000;
    } else if (amountClean.contains('ribu') || amountClean.contains('rb') || amountClean.contains('k')) {
      multiplier = 1000;
    }

    final numericOnly = amountClean.replaceAll(RegExp(r'[a-z\s]+'), '').replaceAll(',', '.');
    final double? numVal = double.tryParse(numericOnly);
    if (numVal != null && numVal > 0) {
      return numVal * multiplier;
    }
    return null;
  }

  String _formatRupiahMentah(double val) {
    return val.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), 
      (m) => '${m[1]}.'
    );
  }

  // ─── Deteksi Intent Konsultasi / Saran Pembelian ─────────────────────
  bool _isConsultationIntent(String text) {
    final t = text.toLowerCase().trim();
    if (t.isEmpty) return false;

    final consultationPhrases = [
      'mau beli', 'pengen beli', 'ingin beli', 'rencana beli', 'berencana beli',
      'boleh beli', 'boleh ngga', 'boleh gak', 'boleh tidak', 'bisa beli',
      'mau po', 'pengen po', 'ingin po', 'rencana po', 'boleh po', 'bisa po',
      'mau pre order', 'pengen pre order', 'mau preorder', 'boleh preorder',
      'gimana menurut', 'menurut anda', 'menurut kamu', 'menurutmu', 'menurut kalian',
      'kira kira', 'kira-kira', 'saran', 'rekomendasi', 'apakah cukup', 'apakah aman',
      'apakah boleh', 'apakah worth', 'worth it', 'layak beli', 'pertimbangan',
      'konsultasi', 'bagusan mana', 'lebih baik', 'analisis', 'analisa', 'evaluasi',
      'minta pendapat', 'pendapatmu', 'pendapat anda'
    ];

    if (consultationPhrases.any((phrase) => t.contains(phrase))) {
      return true;
    }

    if (t.endsWith('?') && (t.contains('beli') || t.contains('harga') || t.contains('gimana') || t.contains('apakah') || t.contains('punya') || t.contains('po') || t.contains('pre order') || t.contains('preorder'))) {
      return true;
    }

    return false;
  }

  Future<void> _handleUserMessage({
    required String text,
    required File? imageToUpload,
    required StateSetter setStateSheet,
    required VoidCallback scrollToBottom,
    required List<Map<String, dynamic>> messages,
  }) async {
    setStateSheet(() {
      messages.add({
        'sender': 'user',
        'text': text,
        'image': imageToUpload,
      });
    });
    scrollToBottom();

    setStateSheet(() {
      messages.add({
        'sender': 'ai',
        'text': '...',
      });
    });
    scrollToBottom();

    try {
      String aiReply = '';
      String? base64Image;
      if (imageToUpload != null) {
        final compressedBytes = await FlutterImageCompress.compressWithFile(
          imageToUpload.absolute.path,
          minWidth: 800,
          minHeight: 800,
          quality: 75,
        );
        final bytes = compressedBytes ?? await imageToUpload.readAsBytes();
        base64Image = base64.encode(bytes);
      }

      final String humanPersonaPrompt =
          "PERAN & GAYA BICARA:\n"
          "Kamu adalah 'Asisten Keuangan M-Walletku' yang santun, profesional, penuh empati, dan suportif layaknya konsultan keuangan pribadi manusia asli.\n"
          "ATURAN WAJIB:\n"
          "1. JANGAN PERNAH gunakan judul kaku seperti '## Summary', '## Key Insights', atau '## Analisis'.\n"
          "2. Gunakan bahasa Indonesia percakapan yang mengalir natural, jelas, bersahabat, dan langsung ke poin utama.\n"
          "3. Berikan saran realistis dan solutif berdasarkan kondisi saldo serta pengeluaran riil pengguna.\n"
          "4. JANGAN gunakan emoji/emoticon apa pun agar teks tetap bersih, elegan, dan profesional.\n\n"
          "[DATA KEUANGAN REAL-TIME PENGGUNA]\n"
          "• Sisa Saldo: Rp${_formatRupiahMentah(_sisaSaldo)}\n"
          "• Pemasukan Bulan Ini: Rp${_formatRupiahMentah(_totalPemasukan)}\n"
          "• Pengeluaran Bulan Ini: Rp${_formatRupiahMentah(_totalPengeluaran)}\n"
          "• Status Keuangan: ${_totalPemasukan > 0 && _totalPengeluaran > _totalPemasukan ? 'Defisit (Pengeluaran > Pemasukan)' : 'Sehat/Aman'}\n\n"
          "Pesan Pengguna: $text";

      if (_assistantState == 0) {
        _pendingTransactionImagePath = imageToUpload?.path;

        // Cek apakah pesan merupakan konsultasi / minta saran keuangan
        final bool isConsultation = _isConsultationIntent(text);

        if (isConsultation) {
          // Rute Konsultasi: Berikan jawaban cerdas berbasis konteks saldo & pengeluaran nyata
          final historyList = messages.take(messages.length - 1).toList();
          final trimmedHistory = historyList.length > 6
              ? historyList.sublist(historyList.length - 6)
              : historyList;

          aiReply = await ApiService.chatWithAI(humanPersonaPrompt, trimmedHistory, imageBase64: base64Image);
        } else {
          final parsedResult = await ApiService.parseTransactionWithAI(text, imageBase64: base64Image);
          
          final double rawAmount = parsedResult != null && parsedResult['amount'] != null
              ? (parsedResult['amount'] as num).toDouble()
              : 0.0;

          final bool isTransactionValid = parsedResult != null &&
              parsedResult.isNotEmpty &&
              parsedResult['isTransaction'] != false &&
              parsedResult['isValid'] != false &&
              rawAmount > 0;

          if (isTransactionValid) {
            final String title = parsedResult['title'] ?? 'Transaksi';
            final double amount = rawAmount;
            
            // Deteksi jenis transaksi secara presisi (PO & Belanja wajib Expense)
            final dynamic isExpenseRaw = parsedResult['isExpense'];
            final dynamic typeRaw = parsedResult['type'];
            final String titleLower = title.toLowerCase();
            final bool isIncomeExplicit = typeRaw == 'income' || 
                typeRaw == 'pemasukan' || 
                isExpenseRaw == false || 
                titleLower.contains('gaji') || 
                titleLower.contains('bonus') || 
                titleLower.contains('terima uang') || 
                titleLower.contains('dapat uang') ||
                titleLower.contains('pemasukan');

            final bool isExpenseKeyword = titleLower.contains('beli') ||
                titleLower.contains('bayar') ||
                titleLower.contains('belanja') ||
                titleLower.contains('po') ||
                titleLower.contains('pre order') ||
                titleLower.contains('preorder') ||
                titleLower.contains('pesan');

            final bool isExpense = isExpenseKeyword || !isIncomeExplicit;
            final String paymentMethod = parsedResult['paymentMethod'] ?? 'Cash';
            _pendingTransactionDescription = parsedResult['description'] as String?;

            // Simpan data sementara ke pending state
            _pendingIncomeAmount = amount;
            _pendingIncomeTitle = title;
            _pendingTransactionPaymentMethod = paymentMethod;

            // JIKA GAMBAR DOANG DIKIRIM (tanpa pesan teks)
            if (text.trim().isEmpty && imageToUpload != null) {
              _assistantState = 4; // Beralih ke State 4 untuk konfirmasi
              aiReply = "Dari foto yang kamu kirim, terdeteksi transaksi sebesar **Rp${_formatRupiahMentah(amount)}** untuk '$title'.\n\nAgar pencatatan sesuai, transaksi ini masuk ke **Pengeluaran** atau **Pemasukan**?";
            } else if (!isExpense) {
              _assistantState = 1;
              _pendingAllocations = [];

              // Muat target tabungan terbaru pengguna
              _savingsTargets = await _loadSavingsTargets();
              
              String tabunganListStr = "";
              if (_savingsTargets.isNotEmpty) {
                tabunganListStr = "Daftar target tabunganmu saat ini:\n";
                for (int i = 0; i < _savingsTargets.length; i++) {
                  final t = _savingsTargets[i];
                  final name = t['name'] ?? 'Tabungan';
                  final current = (t['currentAmount'] as num?)?.toDouble() ?? 0.0;
                  final target = (t['targetAmount'] as num?)?.toDouble() ?? 0.0;
                  tabunganListStr += "${i + 1}. $name (Terkumpul: Rp${_formatRupiahMentah(current)} / Rp${_formatRupiahMentah(target)})\n";
                }
              } else {
                tabunganListStr = "(Belum ada target tabungan terdaftar)\n";
              }
              
              aiReply = "Pemasukan sebesar **Rp${_formatRupiahMentah(amount)}** untuk '$title' berhasil dicatat.\n\nApakah kamu ingin mengalokasikan sebagian dana ini ke target tabunganmu?\n\n$tabunganListStr\nCara alokasi:\n• Sebutkan nama/nomor tabungan dan nominal (contoh: '2 juta ke Laptop', '1 ke Dana Darurat', atau 'Semua ke 1')\n• Atau balas **'Tidak'** jika ingin langsung disimpan 100% ke Saldo Utama.";
            } else {
              // PENGELUARAN: Langsung simpan otomatis tanpa validasi Ya/Tidak
              final String desc = _pendingTransactionDescription ?? 'Dicatat otomatis oleh Asisten AI';

              try {
                final response = await ApiService.createTransaction(
                  type: 'expense',
                  amount: amount,
                  category: 'Belanja|$title',
                  description: desc,
                  date: DateTime.now().toIso8601String(),
                  imageFile: imageToUpload,
                );

                if (response['data'] != null) {
                  await _loadAllData();
                  final String hasImageNote = imageToUpload != null ? " beserta foto struk" : "";
                  final String details = _pendingTransactionDescription != null && _pendingTransactionDescription != 'Dicatat otomatis oleh Asisten AI'
                      ? "\n\nDetail Belanja:\n$_pendingTransactionDescription"
                      : "";
                  
                  final bool isOverBudget = _totalPemasukan > 0 && (_totalPengeluaran + amount) > _totalPemasukan;
                  final String contextualAdvice = isOverBudget
                      ? "\n\nCatatan: Pengeluaran bulan ini sudah melebihi pemasukan, prioritaskan kebutuhan utama terlebih dahulu ya."
                      : "\n\nCatatan: Sisa saldo dan budget harianmu telah diperbarui.";

                  aiReply = "Pengeluaran sebesar **Rp${_formatRupiahMentah(amount)}** untuk '$title' via $paymentMethod$hasImageNote sudah berhasil dicatat.$details$contextualAdvice";
                } else {
                  aiReply = "Maaf, gagal menyimpan pengeluaran '$title' ke server. Silakan coba sebentar lagi.";
                }
              } catch (e) {
                aiReply = "Gagal menyimpan pengeluaran: $e";
              }

              _assistantState = 0;
              _pendingTransactionImagePath = null;
              _pendingTransactionDescription = null;
            }
          } else {
            if (imageToUpload != null && text.trim().isEmpty) {
              aiReply = "Gambar yang kamu unggah tidak terdeteksi sebagai bukti transaksi, struk belanja, atau invoice pembayaran.\n\nPastikan mengunggah foto struk fisik, mutasi bank, atau bukti transfer yang jelas ya.";
            } else {
              final historyList = messages.take(messages.length - 1).toList();
              final trimmedHistory = historyList.length > 6
                  ? historyList.sublist(historyList.length - 6)
                  : historyList;
              aiReply = await ApiService.chatWithAI(humanPersonaPrompt, trimmedHistory, imageBase64: base64Image);
            }
          }
        }
      } else if (_assistantState == 1) {

        final textLower = text.toLowerCase().trim();
        if (textLower == 'tidak' || textLower == 'tidak ingin' || textLower == 'no') {
          _assistantState = 2;
          _pendingAllocations = [];
          
          aiReply = "Baik, pemasukan sebesar **Rp${_formatRupiahMentah(_pendingIncomeAmount)}** untuk '$_pendingIncomeTitle' akan disimpan ke Saldo Utama tanpa alokasi tabungan.\n\nBoleh disimpan sekarang? (Balas **'Ya'** / **'Tidak'**)";
        } else {
          // Pastikan target tabungan terbaru telah dimuat
          if (_savingsTargets.isEmpty) {
            _savingsTargets = await _loadSavingsTargets();
          }
          final allocations = _parseAllocations(text, _pendingIncomeAmount, _savingsTargets);
          if (allocations.isNotEmpty) {
            _pendingAllocations = allocations;
            
            String? unregisteredTarget;
            for (var alloc in allocations) {
              final exists = _savingsTargets.any((t) => (t['name'] as String).toLowerCase() == alloc.targetName.toLowerCase());
              if (!exists) {
                unregisteredTarget = alloc.targetName;
                break;
              }
            }

            if (unregisteredTarget != null) {
              _assistantState = 3;
              _pendingNewTargetName = unregisteredTarget;
              
              final allocVal = allocations.firstWhere((a) => a.targetName == unregisteredTarget).amount;
              
              // Ekstrak nominal target secara dinamis dari teks input
              double targetAmount = allocVal * 2; // Default kelipatan 2 jika tidak ditentukan
              final RegExp targetReg = RegExp(
                r'(?:nominal\s+awal|target|sasaran|sebesar|nominal)\s+(\d+[\d.,\s]*(?:juta|jt|ribu|rb|ratus)?)',
                caseSensitive: false
              );
              final targetMatch = targetReg.firstMatch(textLower);
              if (targetMatch != null) {
                final extractedTarget = _extractAmountFromText(targetMatch.group(1)!);
                if (extractedTarget != null && extractedTarget > 0) {
                  targetAmount = extractedTarget;
                }
              }
              _pendingNewTargetAmount = targetAmount;
              
              aiReply = "Target tabungan '$unregisteredTarget' belum ada di daftarmu.\n\nMau dibuatkan target baru **'$unregisteredTarget'** dengan sasaran **Rp${_formatRupiahMentah(_pendingNewTargetAmount)}**? (Balas **'Ya'** / **'Tidak'**)";
            } else {
              double totalAllocated = allocations.fold(0.0, (sum, item) => sum + item.amount);
              double remainingIncome = _pendingIncomeAmount - totalAllocated;
              
              if (remainingIncome < 0) {
                aiReply = "Total alokasi (Rp${_formatRupiahMentah(totalAllocated)}) melebihi nominal pemasukanmu (Rp${_formatRupiahMentah(_pendingIncomeAmount)}).\n\nSilakan sesuaikan alokasi kembali, atau balas **'Tidak'** untuk menyimpan langsung tanpa alokasi.";
              } else {
                _assistantState = 2;
                
                String allocSummary = "Rincian alokasi sudah disiapkan:\n";
                for (var alloc in allocations) {
                  allocSummary += "• ${alloc.targetName}: Rp${_formatRupiahMentah(alloc.amount)}\n";
                }
                allocSummary += "\nSisa pemasukan yang masuk ke Saldo Utama: **Rp${_formatRupiahMentah(remainingIncome)}**.\n\nBoleh disimpan sekarang? (Balas **'Ya'** / **'Tidak'**)";
                aiReply = allocSummary;
              }
            }
          } else {
            aiReply = "Maaf, pilihan tabungan belum terbaca. Sebutkan nama atau nomor tabungan (contoh: '2 juta ke Laptop' atau '1 ke Dana Darurat').\n\nAtau balas **'Tidak'** jika ingin simpan tanpa alokasi.";
          }
        }
      } else if (_assistantState == 2) {
        final textLower = text.toLowerCase().trim();
        if (textLower == 'ya' || textLower == 'setuju' || textLower == 'ok' || textLower == 'yes') {
          final bool success = await _saveIncomeAndAllocations();
          if (success) {
            aiReply = "Pemasukan dan alokasi tabunganmu sudah berhasil disimpan ke sistem. Terima kasih sudah konsisten mencatat keuangan!";
          } else {
            aiReply = "Gagal menyimpan transaksi ke database server. Pastikan koneksi internet aktif dan coba lagi.";
          }
          _assistantState = 0;
          _pendingTransactionImagePath = null;
          _pendingTransactionDescription = null;
        } else if (textLower == 'tidak' || textLower == 'batal' || textLower == 'no' || textLower == 'cancel') {
          aiReply = "Pencatatan transaksi ini dibatalkan secara aman. Ada lagi yang ingin dicatat?";
          _assistantState = 0;
          _pendingTransactionImagePath = null;
          _pendingTransactionDescription = null;
        } else {
          aiReply = "Mohon balas **'Ya'** untuk menyimpan atau **'Tidak'** untuk membatalkan.";
        }
      } else if (_assistantState == 3) {
        final textLower = text.toLowerCase().trim();
        if (textLower == 'ya' || textLower == 'setuju' || textLower == 'yes') {
          await _createNewSavingsTarget(_pendingNewTargetName);
          
          double totalAllocated = _pendingAllocations.fold(0.0, (sum, item) => sum + item.amount);
          double remainingIncome = _pendingIncomeAmount - totalAllocated;
          
          _assistantState = 2;
          
          String allocSummary = "Target tabungan baru **'$_pendingNewTargetName'** berhasil dibuat.\n\nRincian alokasi dana:\n";
          for (var alloc in _pendingAllocations) {
            allocSummary += "• ${alloc.targetName}: Rp${_formatRupiahMentah(alloc.amount)}\n";
          }
          allocSummary += "\nSisa pemasukan yang masuk ke Saldo Utama: **Rp${_formatRupiahMentah(remainingIncome)}**.\n\nBoleh disimpan sekarang? (Balas **'Ya'** / **'Tidak'**)";
          aiReply = allocSummary;
        } else if (textLower == 'tidak' || textLower == 'no') {
          _assistantState = 1;
          aiReply = "Pembuatan target baru dibatalkan.\n\nSilakan tentukan alokasi ke target lain yang sudah ada, atau balas **'Tidak'** untuk menyimpan tanpa alokasi.";
        } else {
          aiReply = "Mohon balas **'Ya'** untuk membuat target baru atau **'Tidak'** untuk membatalkan.";
        }
      } else if (_assistantState == 4) {
        final textLower = text.toLowerCase().trim();
        
        if (textLower.contains('bukan') || textLower.contains('batal') || textLower == 'tidak' || textLower.contains('cancel')) {
          _assistantState = 0;
          _pendingTransactionImagePath = null;
          _pendingTransactionDescription = null;
          
          final historyList = messages.take(messages.length - 1).toList();
          final trimmedHistory = historyList.length > 6
              ? historyList.sublist(historyList.length - 6)
              : historyList;
          aiReply = await ApiService.chatWithAI(humanPersonaPrompt, trimmedHistory, imageBase64: base64Image);
        } else if (textLower.contains('pemasukan') || textLower.contains('masuk') || textLower.contains('income') || textLower == '1') {
          _assistantState = 1;
          _pendingAllocations = [];
          
          _savingsTargets = await _loadSavingsTargets();
          
          String tabunganListStr = "";
          if (_savingsTargets.isNotEmpty) {
            tabunganListStr = "Daftar target tabunganmu saat ini:\n";
            for (int i = 0; i < _savingsTargets.length; i++) {
              final t = _savingsTargets[i];
              final name = t['name'] ?? 'Tabungan';
              final current = (t['currentAmount'] as num?)?.toDouble() ?? 0.0;
              final target = (t['targetAmount'] as num?)?.toDouble() ?? 0.0;
              tabunganListStr += "${i + 1}. $name (Terkumpul: Rp${_formatRupiahMentah(current)} / Rp${_formatRupiahMentah(target)})\n";
            }
          } else {
            tabunganListStr = "(Belum ada target tabungan terdaftar)\n";
          }
          
          aiReply = "Baik, transaksi sebesar Rp${_formatRupiahMentah(_pendingIncomeAmount)} untuk '$_pendingIncomeTitle' diatur sebagai **Pemasukan**.\n\nApakah Anda ingin memasukkan/mengalokasikan dana ini ke tabungan?\n\n$tabunganListStr\nCara memilih tabungan:\n• Sebutkan nama/nomor tabungan dan nominal (contoh: '2 juta ke Laptop', '1 ke Dana Darurat', atau 'Semua ke 1')\n• Atau balas 'Tidak' jika ingin menyimpan langsung ke Saldo Utama tanpa alokasi tabungan.";
        } else if (textLower.contains('pengeluaran') || textLower.contains('keluar') || textLower.contains('expense') || textLower == '2') {
          final String desc = _pendingTransactionDescription ?? 'Dicatat otomatis oleh Asisten AI';

          File? imageToUpload;
          if (_pendingTransactionImagePath != null) {
            imageToUpload = File(_pendingTransactionImagePath!);
          }

          try {
            final response = await ApiService.createTransaction(
              type: 'expense',
              amount: _pendingIncomeAmount,
              category: 'Belanja|$_pendingIncomeTitle',
              description: desc,
              date: DateTime.now().toIso8601String(),
              imageFile: imageToUpload,
            );

            if (response['data'] != null) {
              await _loadAllData();
              final String hasImageNote = imageToUpload != null ? " beserta foto struk" : "";
              final String details = _pendingTransactionDescription != null && _pendingTransactionDescription != 'Dicatat otomatis oleh Asisten AI'
                  ? "\n\nDetail Belanja:\n$_pendingTransactionDescription"
                  : "";
              aiReply = "Pengeluaran sebesar Rp${_formatRupiahMentah(_pendingIncomeAmount)} untuk '$_pendingIncomeTitle' via $_pendingTransactionPaymentMethod$hasImageNote telah berhasil disimpan secara otomatis! 💸$details";
            } else {
              aiReply = "Gagal menyimpan pengeluaran '$_pendingIncomeTitle' ke server. Silakan coba lagi.";
            }
          } catch (e) {
            aiReply = "Gagal menyimpan pengeluaran: $e";
          }

          _assistantState = 0;
          _pendingTransactionImagePath = null;
          _pendingTransactionDescription = null;
        } else {
          aiReply = "Mohon ketik **Pemasukan**, **Pengeluaran**, atau **Bukan** jika gambar ini bukan bukti pembayaran.";
        }
      }

      setStateSheet(() {
        messages.removeLast();
        messages.add({
          'sender': 'ai',
          'text': aiReply,
        });
      });
      scrollToBottom();
      
      // [FIX] Tidak perlu _incrementAILimit — backend sudah otomatis mencatat
      // penggunaan AI ke tabel ai_usage_logs saat request berhasil.
      // loadLocalUsage() yang dipanggil setelah _handleUserMessage akan
      // mengambil persentase terbaru langsung dari server via GET /user/ai-quota.

      if (_currentAiSessionId.isNotEmpty) {
        await ApiService.saveAiChatHistory(_currentAiSessionId, "Sesi Asisten Keuangan", messages);
      }

    } catch (e) {
      _assistantState = 0;
      _pendingTransactionImagePath = null;
      _pendingTransactionDescription = null;
      final errorMsg = e.toString().toLowerCase();
      String friendlyMessage = 'Maaf, terjadi kesalahan saat memproses pesan Anda: $e';
      
      if (errorMsg.contains('429') || 
          errorMsg.contains('too many requests') || 
          errorMsg.contains('rate limit')) {
        friendlyMessage = 'Limit kuota penggunaan AI telah tercapai. Silakan coba beberapa saat lagi atau upgrade akun Anda.';
      } else if (imageToUpload != null) {
        friendlyMessage = 'Gambar yang kamu unggah tidak terbaca sebagai bukti transaksi keuangan. Pastikan mengunggah foto struk belanja, mutasi bank, atau bukti transfer yang jelas ya.';
      } else if (errorMsg.contains('layanan ai') || errorMsg.contains('gagal terhubung') || errorMsg.contains('socketexception') || errorMsg.contains('timed out')) {
        friendlyMessage = 'Koneksi ke server AI terputus. Pastikan internet aktif dan coba lagi sebentar.';
      }

      setStateSheet(() {
        messages.removeLast();
        messages.add({
          'sender': 'ai',
          'text': friendlyMessage,
        });
      });
      scrollToBottom();
    }
  }

  void _showAIAssistantSheet(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color hintColor = isDarkMode ? Colors.white54 : Colors.black38;

    // Setiap kali AI dibuka, buat sesi baru (halaman baru) secara default
    _currentAiSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    _assistantState = 0;
    _pendingIncomeAmount = 0.0;
    _pendingIncomeTitle = '';
    _pendingAllocations = [];
    _pendingNewTargetName = '';
    _pendingNewTargetAmount = 0.0;
    _aiChatMessages.clear();
    _aiChatMessages.add({
      'sender': 'ai',
      'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
    });

    final List<Map<String, dynamic>> messages = _aiChatMessages;

    final TextEditingController textController = TextEditingController();
    final ScrollController scrollController = ScrollController();

    File? selectedImage;
    final ImagePicker picker = ImagePicker();

    // --- Rate Limit State & Helper ---
    final bool isPremium = _userRole == 'premium' || _userRole == 'admin';
    int aiUsed = 0;
    bool isLoadingLimit = true;

    void loadLocalUsage(StateSetter setStateSheet) async {
      int serverPercentage = await ApiService.getAIQuota();

      setStateSheet(() {
        aiUsed = serverPercentage;
        isLoadingLimit = false;
      });
    }

    // Validasi Keamanan Upload Gambar di Sisi Client
    Future<bool> validateImageSecurity(File file) async {
      // 1. Validasi Ukuran File (Maksimal 2 MB)
      final int fileSize = await file.length();
      if (fileSize > 2 * 1024 * 1024) {
        debugPrint("Keamanan: Ukuran file melebihi 2MB");
        return false;
      }

      // 2. Validasi Ekstensi File
      final String path = file.path.toLowerCase();
      if (!path.endsWith('.jpg') && !path.endsWith('.jpeg') && !path.endsWith('.png') && !path.endsWith('.webp')) {
        debugPrint("Keamanan: Ekstensi file tidak valid");
        return false;
      }

      // 3. Validasi Magic Bytes (Header Biner File asli)
      try {
        final List<int> bytes = await file.openRead(0, 12).first;
        if (bytes.length >= 4) {
          // PNG: 89 50 4E 47
          final isPng = bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47;
          // JPEG/JPG: FF D8 FF
          final isJpg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
          // WebP: RIFF dan WEBP
          final isWebp = bytes.length >= 12 &&
              bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
              bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50;

          if (!isPng && !isJpg && !isWebp) {
            debugPrint("Keamanan: Struktur biner file bukan gambar PNG/JPG/WebP asli!");
            return false;
          }
        } else {
          return false;
        }
      } catch (e) {
        debugPrint("Gagal membaca header file: $e");
        return false;
      }

      return true;
    }

    Future<void> pickImage(StateSetter setStateSheet, {ImageSource source = ImageSource.gallery}) async {
      try {
        final XFile? image = await picker.pickImage(
          source: source,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 70,
        );
        if (image != null) {
          final file = File(image.path);
          final bool isValid = await validateImageSecurity(file);
          if (!isValid) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('File tidak aman! Gunakan gambar PNG/JPG/WebP asli dengan ukuran maksimal 2MB.'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
            return;
          }
          setStateSheet(() {
            selectedImage = file;
          });
        }
      } catch (e) {
        debugPrint("Gagal memilih gambar: $e");
      }
    }

    void showImagePickerSourceModal(StateSetter setStateSheet) {
      final isDarkMode = isDarkModeNotifier.value;
      showModalBottomSheet(
        context: context,
        backgroundColor: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF3498DB)),
                title: Text(
                  'Ambil Foto dengan Kamera',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Foto barang atau label harga ("Boleh beli ngga?")',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(setStateSheet, source: ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF2ECC71)),
                title: Text(
                  'Pilih dari Galeri',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(setStateSheet, source: ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      );
    }



    // Helper simpan ke database local (SharedPreferences)
    // Helper simpan ke database local (SharedPreferences) dan sinkron ke server Laravel
    /*
    Future<bool> saveAITransaction(String title, double amount, bool isExpense, String paymentMethod) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final String? jsonStr = prefs.getString('transactions_json');
        List<Map<String, dynamic>> allTx = [];
        if (jsonStr != null && jsonStr.isNotEmpty) {
          final List decoded = jsonDecode(jsonStr);
          allTx = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }

        final newTx = {
          'id': null,
          'iconCodePoint': isExpense ? Icons.shopping_bag.codePoint : Icons.arrow_downward.codePoint,
          'iconFontFamily': 'MaterialIcons',
          'iconColorValue': isExpense ? 0xFFE74C3C : 0xFF2ECC71,
          'bgColorValue': isExpense ? 0xFFFDEDEC : 0xFFE8F8F5,
          'title': title,
          'time': "${DateTime.now().hour.toString().padLeft(2, '0')}.${DateTime.now().minute.toString().padLeft(2, '0')}",
          'amount': "${isExpense ? '-' : '+'}Rp. ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}",
          'isExpense': isExpense,
          'dateGroup': 'Hari Ini',
          'numericAmount': amount,
          'description': 'Dicatat otomatis oleh Asisten AI',
          'paymentMethod': paymentMethod,
          'date': 'Hari Ini',
        };

        // Masukkan data baru ke paling atas list lokal
        allTx.insert(0, newTx);
        await prefs.setString('transactions_json', jsonEncode(allTx));

        // ─── SINKRONISASI KE DATABASE LARAVEL ───
        try {
          // Cari kategori berdasarkan nama judul secara cerdas
          String categoryLabel = isExpense ? 'Belanja' : 'Gaji';
          final titleLower = title.toLowerCase();
          
          if (isExpense) {
            if (titleLower.contains('makan') || titleLower.contains('minum') || titleLower.contains('kopi') || titleLower.contains('nasi') || titleLower.contains('food')) {
              categoryLabel = 'Makanan';
            } else if (titleLower.contains('listrik') || titleLower.contains('token') || titleLower.contains('bolt')) {
              categoryLabel = 'Listrik';
            } else if (titleLower.contains('air') || titleLower.contains('water') || titleLower.contains('pdam')) {
              categoryLabel = 'Air';
            } else if (titleLower.contains('baju') || titleLower.contains('belanja') || titleLower.contains('shopping')) {
              categoryLabel = 'Belanja';
            } else if (titleLower.contains('mobil') || titleLower.contains('motor') || titleLower.contains('bensin') || titleLower.contains('transport') || titleLower.contains('grab') || titleLower.contains('gojek')) {
              categoryLabel = 'Transport';
            } else if (titleLower.contains('pulsa') || titleLower.contains('hp') || titleLower.contains('kuota')) {
              categoryLabel = 'Pulsa HP';
            }
          }

          // Gabungkan kategori dan judul transaksi menggunakan format "Kategori|Judul" sesuai standar database Anda
          final String combinedCategory = "$categoryLabel|$title";
          final String isoDate = DateTime.now().toIso8601String();

          // Kirim request ke backend Laravel
          final response = await ApiService.createTransaction(
            type: isExpense ? 'expense' : 'income',
            amount: amount,
            category: combinedCategory,
            description: 'Dicatat otomatis oleh Asisten AI',
            date: isoDate,
          );

          // Jika sukses mendapatkan ID baru dari server, simpan ID tersebut secara lokal
          final newId = response['data']?['id'] as int?;
          if (newId != null) {
            newTx['id'] = newId;
            await prefs.setString('transactions_json', jsonEncode(allTx));
          }
        } catch (e) {
          debugPrint("Gagal mensinkronisasikan transaksi AI ke database backend: $e");
        }

        // Cek limit anggaran dan buat notifikasi lokal
        if (isExpense) {
          await NotificationService.checkBudgetLimitAndNotify(amount);
        }
        
        return true;
      } catch (_) {
        return false;
      }
    }
    */


    Map<String, dynamic>? aiHeaderData;
    bool isLoadingHeader = true;
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            if (isLoadingLimit) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                loadLocalUsage(setStateSheet);
              });
            }

            if (isLoadingHeader) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                final headerData = await ApiService.getAiHeader();
                setStateSheet(() {
                  aiHeaderData = headerData;
                  isLoadingHeader = false;

                  if (headerData != null && headerData['status'] == 'success') {
                    final data = headerData['data'] ?? {};
                    final int currentHour = DateTime.now().hour;
                    String greeting = 'Selamat Pagi';
                    if (currentHour >= 4 && currentHour < 11) {
                      greeting = 'Selamat Pagi';
                    } else if (currentHour >= 11 && currentHour < 15) {
                      greeting = 'Selamat Siang';
                    } else if (currentHour >= 15 && currentHour < 18) {
                      greeting = 'Selamat Sore';
                    } else {
                      greeting = 'Selamat Malam';
                    }

                    final num expenseToday = data['expense_today'] ?? 0;
                    final num remainingBudget = data['remaining_budget'] ?? 0;
                    final String message = data['message'] ?? '';

                    String formatRupiah(num val) {
                      String str = val.toInt().toString();
                      RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
                      String res = str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
                      return 'Rp$res';
                    }

                    _aiChatMessages[0] = {
                      'sender': 'ai',
                      'text': '$greeting!\n\n'
                          'Posisi keuanganmu hari ini:\n'
                          '• Pengeluaran hari ini: ${formatRupiah(expenseToday)}\n'
                          '• Sisa budget harian: ${formatRupiah(remainingBudget)}\n\n'
                          '$message\n\n'
                          'Ada transaksi yang ingin dicatat atau dikonsultasikan hari ini?'
                    };
                  }
                });
              });
            }

            void scrollToBottom() {
              Future.delayed(const Duration(milliseconds: 100), () {
                if (scrollController.hasClients) {
                  scrollController.animateTo(
                    scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                  );
                }
              });
            }

            // Fungsi pengiriman pesan tunggal anti-double-send (Synchronous Lock)
            Future<void> submitUserMessage([String? customText]) async {
              if (isSending) return;
              final text = (customText ?? textController.text).trim();
              if (text.isEmpty && selectedImage == null) return;

              // 1. Kunci INSTAN secara sinkron sebelum ada jeda asynchronous
              isSending = true;
              final imageToUpload = selectedImage;
              textController.clear();
              selectedImage = null;
              setStateSheet(() {});

              try {
                final hasQuota = await _checkAILimit();
                if (!hasQuota) {
                  if (context.mounted) {
                    _showPremiumModal(context);
                  }
                  return;
                }

                await _handleUserMessage(
                  text: text,
                  imageToUpload: imageToUpload,
                  setStateSheet: setStateSheet,
                  scrollToBottom: scrollToBottom,
                  messages: messages,
                );
              } finally {
                setStateSheet(() {
                  isSending = false;
                });
                loadLocalUsage(setStateSheet);
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.55,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle Bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Riwayat Percakapan AI',
                              icon: Icon(Icons.menu, color: textColor),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                _showAiHistoryDrawer(context, setStateSheet, messages);
                              },
                            ),
                            const SizedBox(width: 8),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Color(0xFF8E44AD), Color(0xFF3498DB)],
                              ).createShader(bounds),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Asisten AI Walletku',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (isLoadingLimit)
                                  const SizedBox(
                                    width: 10,
                                    height: 10,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: Color(0xFF8E44AD),
                                    ),
                                  )
                                else
                                  Text(
                                    isPremium
                                        ? 'Premium (Kapasitas AI: $aiUsed%)'
                                        : 'Kapasitas AI: $aiUsed%',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: isPremium
                                          ? const Color(0xFF2ECC71)
                                          : (aiUsed <= 0
                                              ? Colors.redAccent
                                              : (isDarkMode ? Colors.white60 : Colors.black45)),
                                    ),
                                  ),
                                  if (!isLoadingLimit) ...[
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 140,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(2),
                                        child: LinearProgressIndicator(
                                          value: (aiUsed / 100.0).clamp(0.0, 1.0),
                                          backgroundColor: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            isPremium 
                                                ? const Color(0xFF2ECC71) 
                                                : (aiUsed <= 0 ? Colors.redAccent : const Color(0xFF8E44AD))
                                          ),
                                          minHeight: 4,
                                        ),
                                      ),
                                    ),
                                    // Info reset quota saat kapasitas habis/menipis
                                    if (aiUsed <= 0) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        () {
                                          final now = DateTime.now();
                                          final midnight = DateTime(now.year, now.month, now.day + 1);
                                          final diff = midnight.difference(now);
                                          final h = diff.inHours;
                                          final m = diff.inMinutes % 60;
                                          return 'Reset dalam ${h}j ${m}m';
                                        }(),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          color: Colors.redAccent,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ]
                              ],
                            ),
                          ],
                        ),
                        // Tombol Reset / Hapus Riwayat Chat
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                             onTap: () {
                               _currentAiSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
                               _assistantState = 0;
                               _pendingIncomeAmount = 0.0;
                               _pendingIncomeTitle = '';
                               _pendingAllocations = [];
                               _pendingNewTargetName = '';
                               _pendingNewTargetAmount = 0.0;
                               setStateSheet(() {
                                 messages.clear();
                                 messages.add({
                                   'sender': 'ai',
                                   'text': 'Halo! Ada yang bisa saya bantu catat hari ini?'
                                 });
                               });
                               _saveAIChatHistory();
                             },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.restart_alt_rounded,
                                    color: isDarkMode ? Colors.white60 : Colors.black45,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Hapus Chat',
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.white60 : Colors.black45,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Area Chat (Scrollable)
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: messages.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return DynamicAiHeaderCard(
                              headerData: aiHeaderData,
                              isLoading: isLoadingHeader,
                              isDarkMode: isDarkMode,
                            );
                          }

                          final msg = messages[index - 1];
                          final bool isAI = msg['sender'] == 'ai';
                          final File? imgFile = msg['image'] as File?;

                          // Suggestion chips muncul hanya di bawah pesan pertama AI
                          final bool isFirstAiMessage = index == 1 && isAI && messages.length == 1;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.all(10),
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isAI
                                        ? (isDarkMode ? const Color(0xFF0B1528) : Colors.grey.shade100)
                                        : (isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(16),
                                      topRight: const Radius.circular(16),
                                      bottomLeft: Radius.circular(isAI ? 4 : 16),
                                      bottomRight: Radius.circular(isAI ? 16 : 4),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (imgFile != null) ...[
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.file(
                                            imgFile,
                                            width: 160,
                                            height: 120,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        if (msg['text'] != null && (msg['text'] as String).isNotEmpty)
                                          const SizedBox(height: 6),
                                      ],
                                      if (msg['text'] != null && (msg['text'] as String).isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          child: Text(
                                            msg['text'] ?? '',
                                            style: TextStyle(
                                              color: isAI
                                                  ? (isDarkMode ? Colors.white : Colors.black87)
                                                  : Colors.white,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              // Suggestion chips setelah pesan pembuka AI
                              if (isFirstAiMessage) ...[
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    'Analisis bulan ini',
                                    'Boleh beli sesuatu?',
                                    'Alokasikan gajimu',
                                    'Tambah target tabungan',
                                  ].map((chip) {
                                    return GestureDetector(
                                      onTap: () {
                                        submitUserMessage(chip);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isDarkMode
                                              ? const Color(0xFF1F355A)
                                              : const Color(0xFF03254C).withAlpha(12),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: isDarkMode
                                                ? const Color(0xFF3498DB).withAlpha(80)
                                                : const Color(0xFF03254C).withAlpha(40),
                                          ),
                                        ),
                                        child: Text(
                                          chip,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDarkMode
                                                ? const Color(0xFF3498DB)
                                                : const Color(0xFF03254C),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 6),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Preview Gambar
                    if (selectedImage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  selectedImage!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setStateSheet(() {
                                    selectedImage = null;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Input Bar
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.camera_alt_rounded,
                            color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                          ),
                          tooltip: 'Ambil Foto Produk / Price Tag',
                          onPressed: () {
                            showImagePickerSourceModal(setStateSheet);
                          },
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TextField(
                            controller: textController,
                            maxLength: _userRole == 'premium' ? null : 250,
                            decoration: InputDecoration(
                              hintText: selectedImage != null
                                  ? 'Foto terpilih! Tanya "Boleh beli ngga?"...'
                                  : "Tanya AI: 'Aku mau beli laptop Rp8jt, boleh ngga?'...",
                              hintStyle: TextStyle(color: hintColor, fontSize: 12),
                              counterText: "",
                              filled: true,
                              fillColor: isDarkMode ? const Color(0xFF0B1528) : Colors.white,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDarkMode ? Colors.white10 : Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                                  width: 1.5,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            style: TextStyle(color: textColor, fontSize: 13),
                            onSubmitted: (_) => submitUserMessage(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSending
                                ? (isDarkMode ? Colors.white24 : Colors.grey.shade400)
                                : (isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                          ),
                          child: IconButton(
                            tooltip: isSending ? 'Sedang Memproses...' : 'Kirim Pesan',
                            icon: isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, color: Colors.white),
                            onPressed: isSending ? null : submitUserMessage,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /*
  // Menampilkan Dialog Ajakan Upgrade Premium
  void _showUpgradePremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber, size: 28),
              SizedBox(width: 8),
              Text('Fitur Premium'),
            ],
          ),
          content: const Text(
            'Maaf, fitur analisis dan unggah gambar hanya tersedia bagi akun Premium. Dapatkan juga analisis AI yang lebih mendalam tanpa batas karakter!',
            style: TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _upgradeUserToPremium();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF03254C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Upgrade Sekarang', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
  */

  // Melakukan Upgrade Akun ke Premium
  Future<void> _upgradeUserToPremium() async {
    if (_userRole == 'admin') {
      // Admin: langsung upgrade ke premium (mode demo)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', 'premium');
      await prefs.setString('premium_expiry', DateTime.now().add(const Duration(days: 30)).toIso8601String());
      setState(() {
        _userRole = 'premium';
      });
      _loadAllData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Berhasil Upgrade ke Premium! (Mode Demo Admin)'),
            backgroundColor: Color(0xFF2ECC71),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      // User biasa: arahkan ke admin untuk validasi pembayaran
      if (mounted) {
        _showPremiumPricelistModal(context);
      }
    }
  }

  void _showPremiumPricelistModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Bintang
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1C40F).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, color: Color(0xFFF1C40F), size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'M-Walletku Premium',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kelola keuangan lebih pintar dengan AI tanpa batas!',
                style: TextStyle(fontSize: 13, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Box Harga
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF03254C), Color(0xFF0A3D78)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF03254C).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                ),
                child: const Column(
                  children: [
                    Text(
                      'Rp 36.000',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '/ Bulan',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // List Fitur
              _buildFeatureItem(Icons.chat_bubble_outline, 'Akses AI Assistant tanpa limit 15x per hari'),
              const SizedBox(height: 12),
              _buildFeatureItem(Icons.document_scanner_outlined, 'Fitur eksklusif pindai Struk Otomatis'),
              const SizedBox(height: 12),
              _buildFeatureItem(Icons.analytics_outlined, 'Tidak ada iklan & Laporan lanjutan'),
              
              const SizedBox(height: 32),
              
              // Tombol Aktifkan Premium Sekarang
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final String rawUrl = ApiService.baseUrl.replaceAll('/api', '');
                    final Uri whatsappUrl = Uri.parse('$rawUrl/premium/whatsapp');
                    
                    // Base64 Obfuscated link: 'https://wa.me/6281230796613?text=Halo%20Admin%20M-Walletku%2C%20saya%20tertarik%20untuk%20mengaktifkan%20status%20akun%20Premium.'
                    final String obfuscatedUrl = utf8.decode(base64.decode(
                      'aHR0cHM6Ly93YS5tZS82MjgxMjMwNzk2NjEzP3RleHQ9SGFsbyUyMEFkbWluJTIwTS1XYWxsZXRrdSUyQyUyMHNheWElMjB0ZXJ0YXJpayUyMHVudHVrJTIwbWVuZ2FrdGlma2FuJTIwc3RhdHVzJTIwYWt1biUyMFByZW1pdW0u'
                    ));
                    final Uri fallbackWaUrl = Uri.parse(obfuscatedUrl);

                    try {
                      // Coba buka URL redirect backend terlebih dahulu
                      if (await canLaunchUrl(whatsappUrl)) {
                        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
                      } else {
                        // Jika canLaunchUrl false, langsung coba buka fallback WhatsApp url
                        await launchUrl(fallbackWaUrl, mode: LaunchMode.externalApplication);
                      }
                    } catch (e) {
                      // Fallback kedua: Jika terjadi pengecualian platform, paksa launch fallback
                      try {
                        await launchUrl(fallbackWaUrl, mode: LaunchMode.externalApplication);
                      } catch (err) {
                        if (context.mounted) {
                          // Obfuscated phone number '6281230796613'
                          final String obfuscatedPhone = utf8.decode(base64.decode('NjI4MTIzMDc5NjYxMw=='));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Tidak dapat membuka WhatsApp. Silakan hubungi admin di $obfuscatedPhone')),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1C40F),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: Color(0xFF03254C), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Aktifkan Premium Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03254C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Nanti Saja', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF03254C), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        final Color currentBgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: currentBgColor,
            body: _buildBodyContent(),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
              indicatorColor: isDarkMode
                  ? const Color(0xFF1F4068)
                  : const Color(0xFF03254C).withAlpha(20),
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.black12,
              elevation: 3,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              animationDuration: const Duration(milliseconds: 300),
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
                if (index == 0) {
                  _loadAllData();
                } else if (index == 1) {
                  _transaksiKey.currentState?.loadTransactions();
                } else if (index == 2) {
                  _loadAllData();
                }
              },
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined, color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400),
                  selectedIcon: Icon(Icons.home, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined, color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400),
                  selectedIcon: Icon(Icons.receipt_long, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                  label: 'Transaksi',
                ),
                NavigationDestination(
                  icon: Icon(Icons.savings_outlined, color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400),
                  selectedIcon: Icon(Icons.savings, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                  label: 'Tabungan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline, color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400),
                  selectedIcon: Icon(Icons.person, color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C)),
                  label: 'Profil',
                ),
              ],
            ),
            floatingActionButton: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF8E44AD), Color(0xFF3498DB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8E44AD).withAlpha(80),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: FloatingActionButton(
                onPressed: () => _showAIAssistantSheet(context),
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBodyContent() {
    // Tampilkan loading screen saat data pertama kali dimuat setelah login
    if (_isInitialLoading) {
      final bool isDarkMode = isDarkModeNotifier.value;
      final Color bgColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
      final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
      final Color shimmerBase = isDarkMode ? const Color(0xFF1A2E50) : const Color(0xFFE8EDF2);

      return Container(
        color: bgColor,
        child: SafeArea(
          child: Column(
            children: [
              // Header skeleton
              Container(
                width: double.infinity,
                height: 180,
                color: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _shimmerBox(40, 40, shimmerBase, isCircle: true),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _shimmerBox(120, 12, shimmerBase),
                            const SizedBox(height: 8),
                            _shimmerBox(80, 10, shimmerBase),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    _shimmerBox(160, 32, shimmerBase),
                    const SizedBox(height: 8),
                    _shimmerBox(100, 14, shimmerBase),
                  ],
                ),
              ),
              // Cards skeleton
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _shimmerCard(cardColor, shimmerBase)),
                        const SizedBox(width: 12),
                        Expanded(child: _shimmerCard(cardColor, shimmerBase)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _shimmerCard(cardColor, shimmerBase, height: 80),
                    const SizedBox(height: 16),
                    _shimmerCard(cardColor, shimmerBase, height: 60),
                    const SizedBox(height: 16),
                    _shimmerCard(cardColor, shimmerBase, height: 60),
                  ],
                ),
              ),
              const Spacer(),
              // Loading indicator bawah
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Memuat data...',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.white54 : Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return IndexedStack(
      index: _currentIndex,
      children: [
        _buildHomeContent(),
        TransaksiPage(key: _transaksiKey),
        _buildSavingsContent(),
        const ProfilePage(),
      ],
    );
  }

  // Helper widget: kotak shimmer skeleton
  Widget _shimmerBox(double width, double height, Color color, {bool isCircle = false}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.5),
        borderRadius: isCircle ? BorderRadius.circular(width / 2) : BorderRadius.circular(6),
      ),
    );
  }

  // Helper widget: kartu shimmer skeleton
  Widget _shimmerCard(Color cardColor, Color shimmerBase, {double height = 100}) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _shimmerBox(80, 10, shimmerBase),
          const SizedBox(height: 10),
          _shimmerBox(140, 14, shimmerBase),
        ],
      ),
    );
  }


  Widget _buildHomeContent() {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final bool isDarkMode = isDarkModeNotifier.value;

    // Skema warna responsif terhadap tema
    final Color headerColor = isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C);
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    // Radius responsif: sesuai Figma radius 5
    final double headerRadius = 5.0;

    // ─── Logika dinamis 3 level limit anggaran ───
    String statusLabel;
    Color statusColor;       // Warna untuk limit, progress bar, & grafik
    Color badgeBgColor;
    Color badgeTextColor;
    String statusSubtitle;
    Color sisaSaldoColor;    // Warna khusus sisa saldo utama agar tetap hijau selama aman

    // Menghitung kesehatan Sisa Saldo Riil terhadap Pemasukan
    if (_totalPemasukan > 0) {
      final double sisaRatio = _sisaSaldo / _totalPemasukan;
      if (sisaRatio < 0) {
        sisaSaldoColor = const Color(0xFFEC5B5B); // Merah (Uang habis/defisit)
      } else if (sisaRatio < 0.2) {
        sisaSaldoColor = const Color(0xFFD4AF37); // Kuning (Uang tinggal sedikit < 20%)
      } else {
        sisaSaldoColor = const Color(0xFF2ECC71); // Hijau (Sangat Aman)
      }
    } else {
      sisaSaldoColor = _sisaSaldo >= 0 ? const Color(0xFF2ECC71) : const Color(0xFFEC5B5B);
    }

    if (_budgetLimit > 0) {
      final double percentage = (_totalPengeluaran / _budgetLimit) * 100;
      if (percentage > 90.0) {
        statusLabel = 'kamu boros banget 🚨';
        statusColor = const Color(0xFFEC5B5B); // Merah
        badgeBgColor = const Color(0xFFEC5B5B).withAlpha(20);
        badgeTextColor = const Color(0xFFEC5B5B);
      } else if (percentage >= 70.0) {
        statusLabel = 'lebih irit ya ⚠️';
        statusColor = const Color(0xFFD4AF37); // Kuning
        badgeBgColor = const Color(0xFFD4AF37).withAlpha(20);
        badgeTextColor = const Color(0xFFD4AF37);
      } else {
        statusLabel = 'kamu irit 🎉';
        statusColor = const Color(0xFF2ECC71); // Hijau
        badgeBgColor = const Color(0xFF2ECC71).withAlpha(20);
        badgeTextColor = const Color(0xFF27AE60);
      }
      statusSubtitle = 'Terpakai ${percentage.toStringAsFixed(0)}% dari limit ${_formatRupiahFull(_budgetLimit)}';
    } else {
      // Fallback Baru: Dihitung secara dinamis berdasarkan persentase pengeluaran terhadap pemasukan
      double spendPercentage = 0.0;
      if (_totalPemasukan > 0) {
        spendPercentage = (_totalPengeluaran / _totalPemasukan) * 100;
      }

      if (_totalPemasukan == 0 && _totalPengeluaran > 0) {
        statusLabel = 'kamu boros 🚨';
        statusColor = const Color(0xFFEC5B5B);
        badgeBgColor = const Color(0xFFEC5B5B).withAlpha(20);
        badgeTextColor = const Color(0xFFEC5B5B);
        statusSubtitle = 'Harap catat transaksi pemasukan dahulu';
      } else if (spendPercentage >= 80.0) {
        statusLabel = 'kamu boros banget 🚨';
        statusColor = const Color(0xFFEC5B5B);
        badgeBgColor = const Color(0xFFEC5B5B).withAlpha(20);
        badgeTextColor = const Color(0xFFEC5B5B);
        statusSubtitle = 'Pengeluaran Anda mencapai ${spendPercentage.toStringAsFixed(0)}% dari pemasukan';
      } else if (spendPercentage >= 50.0) {
        statusLabel = 'lebih irit ya ⚠️';
        statusColor = const Color(0xFFD4AF37);
        badgeBgColor = const Color(0xFFD4AF37).withAlpha(20);
        badgeTextColor = const Color(0xFFD4AF37);
        statusSubtitle = 'Pengeluaran Anda mencapai ${spendPercentage.toStringAsFixed(0)}% dari pemasukan';
      } else {
        statusLabel = 'kamu irit 🎉';
        statusColor = const Color(0xFF2ECC71);
        badgeBgColor = const Color(0xFF2ECC71).withAlpha(20);
        badgeTextColor = const Color(0xFF27AE60);
        statusSubtitle = _monthlyData.length > 1
            ? 'Rata-rata: ${_averageSavingPercentage.toStringAsFixed(0)}% dari pemasukan'
            : (_totalPemasukan > 0
                ? '${(_sisaSaldo / _totalPemasukan * 100).toStringAsFixed(0)}% dari pemasukan berhasil dihemat'
                : 'Tambah transaksi pemasukan');
      }
    }

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: statusBarHeight + 190,
              width: double.infinity,
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(headerRadius),
                  bottomRight: Radius.circular(headerRadius),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.contentMaxWidth(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: statusBarHeight + 22,
                        left: ResponsiveHelper.horizontalPadding(context),
                        right: ResponsiveHelper.horizontalPadding(context),
                      ),
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang,',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withAlpha(180),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _userName,
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          // Tombol Lonceng Notifikasi dengan Badge
                          GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NotifikasiPage(),
                                ),
                              );
                              _loadAllData(); // Refresh unread count saat kembali ke beranda
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Colors.white24,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                if (_unreadCount > 0)
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE74C3C),
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        '$_unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Avatar User
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person, color: Colors.white, size: 24),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Card Utama "kamu irit"
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.horizontalPadding(context),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDarkMode ? 20 : 10),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    statusLabel,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatRupiahFull(_sisaSaldo.abs()),
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: sisaSaldoColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    statusSubtitle,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: statusColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Navigasi tahun ← YYYY →
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedYear--;
                                          _selectedMonth = 0;
                                        });
                                        _loadAllData();
                                      },
                                      child: const Icon(Icons.chevron_left, color: Colors.white70, size: 18),
                                    ),
                                    const SizedBox(width: 4),
                                    PopupMenuButton<int>(
                                         offset: const Offset(0, 28),
                                         color: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                         shape: RoundedRectangleBorder(
                                           borderRadius: BorderRadius.circular(16),
                                           side: BorderSide(
                                             color: isDarkMode ? Colors.white.withAlpha(20) : Colors.black12,
                                             width: 1,
                                           ),
                                         ),
                                         elevation: 8,
                                         onSelected: (month) {
                                           setState(() {
                                             _selectedMonth = month;
                                           });
                                           _loadAllData();
                                         },
                                         itemBuilder: (context) {
                                           final List<PopupMenuEntry<int>> items = [];
                                           items.add(
                                             PopupMenuItem<int>(
                                               value: 0,
                                               child: Text(
                                                 'Semua Bulan $_selectedYear',
                                                 style: TextStyle(
                                                   color: _selectedMonth == 0
                                                       ? const Color(0xFFE25822)
                                                       : (isDarkMode ? Colors.white : Colors.black87),
                                                   fontWeight: _selectedMonth == 0
                                                       ? FontWeight.bold
                                                       : FontWeight.normal,
                                                   fontSize: 13,
                                                 ),
                                               ),
                                             ),
                                           );
                                           items.addAll(
                                             List.generate(12, (index) {
                                               final m = index + 1;
                                               return PopupMenuItem<int>(
                                                 value: m,
                                                 child: Text(
                                                   '${_indoMonthsFull[index]} $_selectedYear',
                                                   style: TextStyle(
                                                     color: _selectedMonth == m
                                                         ? const Color(0xFFE25822)
                                                         : (isDarkMode ? Colors.white : Colors.black87),
                                                     fontWeight: _selectedMonth == m
                                                         ? FontWeight.bold
                                                         : FontWeight.normal,
                                                     fontSize: 13,
                                                   ),
                                                 ),
                                               );
                                             })
                                           );
                                           return items;
                                         },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE25822),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                _selectedMonth == 0
                                                    ? 'Semua $_selectedYear'
                                                    : '${_indoMonthsShort[_selectedMonth - 1]} $_selectedYear',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 14),
                                            ],
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () {
                                        // Tidak bisa ke tahun masa depan
                                        if (_selectedYear < DateTime.now().year) {
                                          setState(() {
                                            _selectedYear++;
                                            _selectedMonth = 0;
                                          });
                                          _loadAllData();
                                        }
                                      },
                                      child: Icon(
                                        Icons.chevron_right,
                                        color: _selectedYear < DateTime.now().year
                                            ? Colors.white70
                                            : Colors.white30,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 120,
                                  height: 40,
                                  child: CustomPaint(
                                    painter: SparklinePainter(
                                      color: statusColor,
                                      dataPoints: _savingPoints.isEmpty ? [0.0, 0.0] : _savingPoints,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (_budgetLimit > 0) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (_totalPengeluaran / _budgetLimit).clamp(0.0, 1.0),
                              minHeight: 6,
                              backgroundColor: statusColor.withValues(alpha: 0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Divider(height: 1, color: dividerColor),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: badgeBgColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _budgetLimit > 0
                                      ? 'Limit: ${_formatRupiah(_budgetLimit)}'
                                      : (_sisaSaldo > 0
                                          ? 'Irit: ${_formatRupiahFull(_sisaSaldo)}'
                                          : 'Boros: ${_formatRupiahFull(_sisaSaldo.abs())}'),
                                  style: TextStyle(
                                    color: badgeTextColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: badgeBgColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _budgetLimit > 0
                                      ? (_budgetLimit >= _totalPengeluaran
                                          ? 'Sisa: ${_formatRupiah(_budgetLimit - _totalPengeluaran)}'
                                          : 'Over: ${_formatRupiah((_totalPengeluaran - _budgetLimit).abs())}')
                                      : (_totalPemasukan > 0
                                          ? '${(_sisaSaldo / _totalPemasukan * 100).abs().toStringAsFixed(0)}%'
                                          : '0%'),
                                  style: TextStyle(
                                    color: badgeTextColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_behavioralAlertData != null)
                  _buildBehavioralSmartAlertCard(
                    alertData: _behavioralAlertData!,
                    isDarkMode: isDarkMode,
                  ),
                const SizedBox(height: 20),

                // Ringkasan Stat
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.horizontalPadding(context),
                  ),
                  child: Row(
                    children: [
                      _buildStatCard(
                        icon: Icons.vertical_align_bottom,
                        iconColor: const Color(0xFF2ECC71),
                        bgColor: const Color(0xFF2ECC71).withAlpha(20),
                        title: 'Pemasukan',
                        value: _formatRupiahFull(_totalPemasukan),
                        isDarkMode: isDarkMode,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.vertical_align_top,
                        iconColor: const Color(0xFFE74C3C),
                        bgColor: const Color(0xFFE74C3C).withAlpha(20),
                        title: 'Pengeluaran',
                        value: _formatRupiahFull(_totalPengeluaran),
                        isDarkMode: isDarkMode,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.account_balance_wallet,
                        iconColor: const Color(0xFF3498DB),
                        bgColor: const Color(0xFF3498DB).withAlpha(20),
                        title: 'Sisa Saldo',
                        value: _formatRupiahFull(_sisaSaldo.abs()),
                        isDarkMode: isDarkMode,
                      ),
                    ],
                  ),
                ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // List Detail Scrollable (Pengeluaran & Rekap Bulanan)
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF03254C),
            backgroundColor: Colors.white,
            onRefresh: () async {
              await _loadAllData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard berhasil diperbarui!'),
                    backgroundColor: Color(0xFF2ECC71),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.contentMaxWidth(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.horizontalPadding(context),
                        ),
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pengeluaran Terakhir',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: titleColor,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Lihat Semua',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF3498DB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.horizontalPadding(context),
                    ),
                    child: _allTransactions.isEmpty
                        // User baru: belum ada transaksi sama sekali
                        ? _buildNewUserEmptyState(isDarkMode)
                        : _recentExpenses.isEmpty
                            // User lama: ada transaksi, tapi bulan ini tidak ada pengeluaran
                            ? Container(
                                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                                decoration: BoxDecoration(
                                  color: cardBgColor,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: isDarkMode
                                            ? const Color(0xFF1F355A)
                                            : const Color(0xFFF0F5FF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.receipt_long_outlined,
                                        size: 28,
                                        color: isDarkMode
                                            ? Colors.grey.shade500
                                            : Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Belum Ada Pengeluaran',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDarkMode ? Colors.white70 : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tidak ada pengeluaran di bulan ini',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            // Ada data: tampilkan list normal
                            : Column(
                                children: _recentExpenses.map((tx) {
                                  final double amount = (tx['numericAmount'] as num?)?.toDouble() ?? 0;
                                  final Color iconColor = Color(tx['iconColorValue'] as int? ?? 0xFFE74C3C);
                                  final IconData icon = getIconFromCodePoint(
                                    tx['iconCodePoint'] as int? ?? Icons.receipt.codePoint,
                                  );
                                  return ExpandableExpenseItem(
                                    icon: icon,
                                    iconColor: iconColor,
                                    bgColor: iconColor,
                                    title: tx['title'] as String? ?? '-',
                                    time: '${tx['dateGroup'] ?? 'Hari Ini'}, ${tx['time'] ?? ''}',
                                    amount: _formatRupiahFull(amount),
                                    date: tx['date'] as String? ?? '-',
                                    description: tx['description'] as String? ?? 'Tidak ada deskripsi',
                                    totalMonth: _formatRupiahFull(amount),
                                    badgeText: '',
                                    badgeColor: Colors.transparent,
                                    badgeBg: Colors.transparent,
                                    paymentMethod: tx['paymentMethod'] as String? ?? 'Cash',
                                    receiptImageUrl: tx['receiptImageUrl'] as String?,
                                  );
                                }).toList(),
                              ),
                  ),
                  const SizedBox(height: 20),

                  // Rekap Bulanan — hanya tampil jika ada transaksi
                  if (_allTransactions.isNotEmpty) ...[
                    // Perbandingan Bulanan
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.horizontalPadding(context),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Rekap Bulanan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            'Semua Bulan',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade400,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.horizontalPadding(context),
                      ),
                      child: _monthlyData.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: cardBgColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  'Belum ada data rekap bulan ini',
                                  style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                                ),
                              ),
                            )
                          : Column(
                              children: _monthlyData.map((m) {
                                final double inc = (m['income'] as double?) ?? 0;
                                final double exp = (m['expense'] as double?) ?? 0;
                                final double sisa = (m['sisa'] as double?) ?? 0;
                                final bool isIrit = sisa >= 0;
                                final double persen = inc > 0 ? (sisa.abs() / inc * 100) : 0;
                                return ExpandableComparisonItem(
                                  month: 'Total ${m['month']}',
                                  amount: _formatRupiahFull(sisa.abs()),
                                  totalIncome: _formatRupiahFull(inc),
                                  totalExpense: _formatRupiahFull(exp),
                                  transactions: _getTransactionsForMonthLabel(_allTransactions, m['month']),
                                  badgeText: isIrit
                                      ? 'Hemat ${persen.toStringAsFixed(0)}%'
                                      : 'Boros ${persen.toStringAsFixed(0)}%',
                                  badgeColor: isIrit
                                      ? const Color(0xFF2ECC71)
                                      : const Color(0xFFE74C3C),
                                  badgeBg: isIrit
                                      ? const Color(0xFF2ECC71).withAlpha(20)
                                      : const Color(0xFFE74C3C).withAlpha(20),
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: 30),
                  ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      ],
    );
  }

  // ─── EMPTY STATE: User baru yang belum punya transaksi sama sekali ───
  Widget _buildNewUserEmptyState(bool isDarkMode) {
    final Color cardBg = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color subtitleColor = isDarkMode ? Colors.white54 : Colors.grey.shade500;
    final Color titleColor = isDarkMode ? Colors.white : const Color(0xFF03254C);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode
              ? const Color(0xFF1F355A)
              : const Color(0xFFE8EDF5),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ikon wallet dengan gradient
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [const Color(0xFF1A3A6B), const Color(0xFF0F2347)]
                    : [const Color(0xFFE8F4FF), const Color(0xFFD0E8FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wallet_outlined,
              size: 38,
              color: isDarkMode
                  ? const Color(0xFF3498DB)
                  : const Color(0xFF03254C),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Halo, selamat datang! 👋',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada catatan keuanganmu.\nYuk mulai catat transaksi pertama!',
            style: TextStyle(
              fontSize: 13,
              color: subtitleColor,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // 3 langkah panduan singkat
          _buildOnboardingStep(
            number: '1',
            icon: Icons.receipt_long_outlined,
            text: 'Tap tab Transaksi di bawah',
            isDarkMode: isDarkMode,
          ),
          const SizedBox(height: 10),
          _buildOnboardingStep(
            number: '2',
            icon: Icons.edit_note_rounded,
            text: 'Catat pemasukan atau pengeluaranmu',
            isDarkMode: isDarkMode,
          ),
          const SizedBox(height: 10),
          _buildOnboardingStep(
            number: '3',
            icon: Icons.auto_awesome,
            text: 'Atau minta AI bantu catat dari chat',
            isDarkMode: isDarkMode,
          ),
          const SizedBox(height: 24),

          // Tombol utama
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() => _currentIndex = 1); // Langsung ke tab Transaksi
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF03254C),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add, color: Colors.white, size: 18),
              label: const Text(
                'Tambah Transaksi Pertama',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Tombol sekunder
          TextButton.icon(
            onPressed: () => _showAIAssistantSheet(context),
            icon: Icon(
              Icons.auto_awesome,
              size: 15,
              color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF8E44AD),
            ),
            label: Text(
              'Atau gunakan AI Assistant',
              style: TextStyle(
                fontSize: 13,
                color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF8E44AD),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: satu baris langkah onboarding
  Widget _buildOnboardingStep({
    required String number,
    required IconData icon,
    required String text,
    required bool isDarkMode,
  }) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color(0xFF1F4068)
                : const Color(0xFF03254C).withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(
          icon,
          size: 16,
          color: isDarkMode ? Colors.white54 : Colors.grey.shade600,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBehavioralSmartAlertCard({
    required Map<String, dynamic> alertData,
    required bool isDarkMode,
  }) {
    final String title = alertData['title'] ?? '⚠️ Pola pengeluaranmu berubah';
    final String message = alertData['message'] ?? '';

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.horizontalPadding(context),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [const Color(0xFF332000), const Color(0xFF4A3000)]
                : [const Color(0xFFFFF3CD), const Color(0xFFFFE69C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFC107), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.withAlpha(isDarkMode ? 20 : 40),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD35400), size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD35400),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white70 : const Color(0xFF5D4037),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _showAIAssistantSheet(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE67E22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.white, size: 13),
                      SizedBox(width: 4),
                      Text(
                        'Tanya Saran AI',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String value,
    required bool isDarkMode,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF13223C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _checkAILimit() async {
    int percentage = await ApiService.getAIQuota();
    return percentage > 0;
  }


  Widget _buildDetailRow(String label, String value, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: isDarkMode ? Colors.white : const Color(0xFF03254C),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ─── WIDGET UTAMA HALAMAN TABUNGAN (KONSISTEN DENGAN TRANSAKSI) ───
  Widget _buildSavingsContent() {
    final bool isDark = isDarkModeNotifier.value;
    final Color bgColor = isDark ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDark ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF03254C);
    final Color subtitleColor = isDark ? Colors.white70 : Colors.black54;

    // A. Hitung Kalkulasi Akumulatif Tabungan
    double totalTargetAccumulated = 0;
    double totalCollectedAccumulated = 0;
    
    for (var target in _savingsTargets) {
      totalTargetAccumulated += (target['targetAmount'] as num?)?.toDouble() ?? 0.0;
      totalCollectedAccumulated += (target['currentAmount'] as num?)?.toDouble() ?? 0.0;
    }

    final double remainingTargetAccumulated = totalTargetAccumulated - totalCollectedAccumulated;
    final double overallProgressPercent = totalTargetAccumulated > 0 
        ? (totalCollectedAccumulated / totalTargetAccumulated) * 100 
        : 0.0;

    // B. Siapkan Data Slices untuk Doughnut Chart
    final List<Color> sliceColors = [
      const Color(0xFF3498DB), // Blue
      const Color(0xFF2ECC71), // Green
      const Color(0xFFE67E22), // Orange
      const Color(0xFF9B59B6), // Purple
      const Color(0xFFF1C40F), // Yellow
      const Color(0xFF1ABC9C), // Turquoise
    ];

    List<SavingsPieChartSlice> slices = [];
    for (int i = 0; i < _savingsTargets.length; i++) {
      final t = _savingsTargets[i];
      final current = (t['currentAmount'] as num?)?.toDouble() ?? 0.0;
      if (current > 0) {
        slices.add(SavingsPieChartSlice(
          value: current,
          color: sliceColors[i % sliceColors.length],
          label: t['name'] ?? 'Target',
        ));
      }
    }

    return Container(
      color: bgColor,
      child: Column(
        children: [
          // 1. HEADER NAVY (Persis Halaman Transaksi)
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 48),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Tabungan',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.scaledFont(context, 20),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Alokasikan uang dingin secara bijak',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.scaledFont(context, 12),
                        color: Colors.white.withAlpha(180),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: 'Tambah Target Tabungan',
                  icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 28),
                  onPressed: () => _showAddTargetDialog(context),
                ),
              ],
            ),
          ),

          // 2. CARD PIE CHART & PROGRESS AKUMULATIF (Persis Card Anggaran di Transaksi)
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Doughnut Chart & Info Section
                    Row(
                      children: [
                        // Left: Custom Doughnut Chart
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CustomPaint(
                            painter: SavingsPieChartPainter(slices: slices),
                            child: Center(
                              child: Text(
                                '${overallProgressPercent.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Right: Legend / Keterangan
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Terkumpul',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${_formatRupiahMentah(totalCollectedAccumulated)}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF2ECC71),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Sisa Target: Rp ${_formatRupiahMentah(remainingTargetAccumulated)}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: subtitleColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: overallProgressPercent / 100,
                        backgroundColor: isDark ? const Color(0xFF1F355A) : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          overallProgressPercent >= 100
                              ? const Color(0xFF2ECC71) // Hijau jika tercapai
                              : const Color(0xFF3498DB), // Biru
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Detail text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sisa Sasaran Rencana',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                        Text(
                          'Target Rencana: Rp ${_formatRupiahMentah(totalTargetAccumulated)}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. TARGET TABUNGAN LIST (Expandable List, Persis Transaksi List)
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: _savingsTargets.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada target tabungan.',
                        style: TextStyle(color: subtitleColor),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _savingsTargets.length,
                      itemBuilder: (context, index) {
                        final target = _savingsTargets[index];
                        final int id = (target['id'] as num?)?.toInt() ?? 0;
                        final String name = target['name'] ?? 'Target';
                        final double goal = (target['targetAmount'] as num?)?.toDouble() ?? 0.0;
                        final double current = (target['currentAmount'] as num?)?.toDouble() ?? 0.0;
                        final double pct = goal > 0 ? (current / goal) * 100 : 0.0;
                        final bool isExpanded = _expandedSavingsTargets.contains(id);
                        final String? iconCode = target['icon'] as String?;

                        return _buildSavingsTile(
                          id: id,
                          name: name,
                          goal: goal,
                          current: current,
                          percent: pct,
                          isExpanded: isExpanded,
                          sliceColor: sliceColors[index % sliceColors.length],
                          cardColor: cardColor,
                          textColor: textColor,
                          subtitleColor: subtitleColor,
                          isDark: isDark,
                          iconCode: iconCode,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsTile({
    required int id,
    required String name,
    required double goal,
    required double current,
    required double percent,
    required bool isExpanded,
    required Color sliceColor,
    required Color cardColor,
    required Color textColor,
    required Color subtitleColor,
    required bool isDark,
    String? iconCode,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          // Baris Utama (Dapat Diklik untuk Expand)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: sliceColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(_getSavingIcon(iconCode), color: sliceColor, size: 24),
            ),
            title: Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terkumpul: Rp ${_formatRupiahMentah(current)} / Rp ${_formatRupiahMentah(goal)}',
                    style: TextStyle(fontSize: 11, color: subtitleColor),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      backgroundColor: isDark ? const Color(0xFF1F355A) : Colors.grey.shade100,
                      valueColor: AlwaysStoppedAnimation<Color>(sliceColor),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: sliceColor,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey.shade500,
                ),
              ],
            ),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedSavingsTargets.remove(id);
                } else {
                  _expandedSavingsTargets.add(id);
                }
              });
            },
          ),

          // Detail Section saat di-expand (Mirip Transaksi Detail)
          if (isExpanded) ...[
            Divider(height: 1, color: isDark ? const Color(0xFF1F355A) : Colors.grey.shade200),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildDetailRow(name, 'Nama Sasaran', isDark),
                  const SizedBox(height: 8),
                  _buildDetailRow('Rp ${_formatRupiahFull(goal)}', 'Target Finansial', isDark),
                  const SizedBox(height: 8),
                  _buildDetailRow('Rp ${_formatRupiahFull(current)}', 'Saldo Terkumpul', isDark),
                  const SizedBox(height: 8),
                  _buildDetailRow('Rp ${_formatRupiahFull(goal > current ? goal - current : 0.0)}', 'Kekurangan Target', isDark),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF2ECC71), size: 18),
                        label: const Text('Tambah Tabungan', style: TextStyle(color: Color(0xFF2ECC71), fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: () => _showAddMoneyToSavingDialog(id, name, current, goal),
                      ),
                      const SizedBox(width: 12),
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE74C3C), size: 18),
                        label: const Text('Hapus', style: TextStyle(color: Color(0xFFE74C3C), fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: () => _confirmDeleteSavingsTarget(id, name),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddMoneyToSavingDialog(int id, String name, double current, double goal) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    final Color subColor = isDarkMode ? Colors.white70 : Colors.black54;
    
    final TextEditingController amountCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Tambah Tabungan',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sasaran: $name',
                style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Terkumpul: Rp ${_formatRupiahFull(current)} / Rp ${_formatRupiahFull(goal)}',
                style: TextStyle(color: subColor, fontSize: 12),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  CurrencyInputFormatter(),
                ],
                decoration: InputDecoration(
                  labelText: 'Nominal Nabung Hari Ini',
                  prefixText: 'Rp ',
                  prefixStyle: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                  labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                  hintText: 'Contoh: 50.000',
                  hintStyle: const TextStyle(fontSize: 12),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: isDarkMode ? Colors.white24 : Colors.grey.shade300),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: isDarkMode ? const Color(0xFF2ECC71) : const Color(0xFF27AE60)),
                  ),
                ),
                style: TextStyle(color: textColor),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode ? const Color(0xFF2ECC71) : const Color(0xFF27AE60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final double? amount = parseFormattedCurrency(amountCtrl.text);
                if (amount != null && amount > 0) {
                  final prefs = await SharedPreferences.getInstance();
                  final targets = await _loadSavingsTargets();
                  
                  for (var t in targets) {
                    if ((t['id'] as num?)?.toInt() == id) {
                      final double curr = (t['currentAmount'] as num?)?.toDouble() ?? 0.0;
                      t['currentAmount'] = curr + amount;
                      break;
                    }
                  }
                  
                  await prefs.setString('saving_targets_json', jsonEncode(targets));
                  await _loadAllData();
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Berhasil menambah tabungan Rp ${_formatRupiahFull(amount)} ke target $name!'),
                        backgroundColor: const Color(0xFF2ECC71),
                      ),
                    );
                  }
                }
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteSavingsTarget(int id, String name) {
    final bool isDark = isDarkModeNotifier.value;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF13223C) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE74C3C).withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFE74C3C),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Hapus Target Tabungan?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Apakah Anda yakin ingin menghapus target \'$name\'? Tindakan ini tidak dapat dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        final targets = await _loadSavingsTargets();
                        targets.removeWhere((t) => (t['id'] as num?)?.toInt() == id);
                        await prefs.setString('saving_targets_json', jsonEncode(targets));
                        await _loadAllData();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddTargetDialog(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController amountCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        String selectedIcon = 'savings';
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget buildIconOption(String code, IconData icon, String label) {
              final bool isSelected = selectedIcon == code;
              final Color activeColor = isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C);
              return GestureDetector(
                onTap: () {
                  setDialogState(() {
                    selectedIcon = code;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? activeColor.withAlpha(30) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? activeColor : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon, 
                        size: 20, 
                        color: isSelected ? activeColor : Colors.grey,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label, 
                        style: TextStyle(
                          fontSize: 9, 
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? (isDarkMode ? Colors.white : activeColor) : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Tambah Target Baru',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Target',
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      hintText: 'Contoh: Beli Motor, Liburan Jepang',
                      hintStyle: const TextStyle(fontSize: 12),
                    ),
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyInputFormatter(),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Target Nominal',
                      prefixText: 'Rp ',
                      prefixStyle: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                      labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54),
                      hintText: 'Contoh: 15.000.000',
                      hintStyle: const TextStyle(fontSize: 12),
                    ),
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pilih Avatar / Kategori Sasaran:',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 58,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        buildIconOption('savings', Icons.savings_rounded, 'Umum'),
                        buildIconOption('car', Icons.directions_car_rounded, 'Mobil'),
                        buildIconOption('computer', Icons.laptop_mac_rounded, 'Komputer'),
                        buildIconOption('motorcycle', Icons.two_wheeler_rounded, 'Motor'),
                        buildIconOption('emergency', Icons.shield_rounded, 'Darurat'),
                        buildIconOption('house', Icons.home_rounded, 'Rumah'),
                        buildIconOption('travel', Icons.flight_takeoff_rounded, 'Travel'),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final double? amount = parseFormattedCurrency(amountCtrl.text);
                    
                    if (name.isNotEmpty && amount != null && amount > 0) {
                      final prefs = await SharedPreferences.getInstance();
                      final targets = await _loadSavingsTargets();
                      
                      // Cek Duplikat Nama Target
                      final bool exists = targets.any((t) => (t['name'] as String).toLowerCase() == name.toLowerCase());
                      if (exists) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Target dengan nama "$name" sudah terdaftar!'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                        return;
                      }

                      int maxId = 0;
                      for (var t in targets) {
                        int id = (t['id'] as num?)?.toInt() ?? 0;
                        if (id > maxId) maxId = id;
                      }
                      
                      targets.add({
                        "id": maxId + 1,
                        "name": name,
                        "targetAmount": amount,
                        "currentAmount": 0.0,
                        "icon": selectedIcon,
                      });
                      
                      await prefs.setString('saving_targets_json', jsonEncode(targets));
                      await _loadAllData();
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPremiumModal(BuildContext context) {
    final bool isPremium = _userRole == 'premium' || _userRole == 'admin';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1C40F).withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPremium ? Icons.info_outline_rounded : Icons.workspace_premium, 
                  color: const Color(0xFFF1C40F), 
                  size: 48
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isPremium ? 'Kapasitas AI Premium Habis!' : 'Limit AI Harian Habis (0%)!',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isPremium
                    ? 'Anda telah mencapai batas wajar kapasitas penggunaan AI Premium (0% tersisa). Silakan coba lagi besok untuk menjaga performa layanan.'
                    : 'Kapasitas AI harian gratis Anda telah mencapai 0%. Silakan upgrade ke Premium untuk mendapatkan kapasitas AI tak terbatas!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              if (!isPremium) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF03254C).withAlpha(10),
                    border: Border.all(color: const Color(0xFF03254C), width: 1.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'M-Walletku Premium',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Akses tak terbatas selamanya',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const Text(
                        'Rp 36.000',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF03254C),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF03254C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _upgradeUserToPremium();
                    },
                    child: const Text(
                      'Upgrade Sekarang',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  isPremium ? 'Mengerti' : 'Mungkin Nanti',
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SparklinePainter extends CustomPainter {
  final Color color;
  final List<double> dataPoints;

  SparklinePainter({required this.color, required this.dataPoints});

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    
    if (dataPoints.length == 1) {
      path.moveTo(0, size.height * 0.5);
      path.lineTo(size.width, size.height * 0.5);
    } else {
      double minVal = dataPoints.reduce((a, b) => a < b ? a : b);
      double maxVal = dataPoints.reduce((a, b) => a > b ? a : b);
      double range = maxVal - minVal;

      for (int i = 0; i < dataPoints.length; i++) {
        final double x = i * (size.width / (dataPoints.length - 1));
        double y;
        if (range == 0) {
          y = size.height * 0.5;
        } else {
          // Normalisasi ke area [0.2, 0.8] dari tinggi canvas agar garis tidak terpotong di tepi
          final double normalized = (dataPoints[i] - minVal) / range;
          y = size.height - (normalized * (size.height * 0.6) + size.height * 0.2);
        }

        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SparklinePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.dataPoints != dataPoints;
  }
}

class ExpandableExpenseItem extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  final String date;
  final String description;
  final String totalMonth;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;
  final String paymentMethod;
  final String? receiptImageUrl;

  const ExpandableExpenseItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.date,
    required this.description,
    required this.totalMonth,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
    required this.paymentMethod,
    this.receiptImageUrl,
  });

  @override
  State<ExpandableExpenseItem> createState() => _ExpandableExpenseItemState();
}

class _ExpandableExpenseItemState extends State<ExpandableExpenseItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded ? const Color(0xFF3498DB) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.bgColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  widget.amount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Divider(height: 1, color: dividerColor),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DESKRIPSI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      Text(
                        widget.date,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final hasImage = widget.description.contains('[IMAGE_PATH]:');
                      final cleanDesc = hasImage 
                          ? widget.description.split('[IMAGE_PATH]:').first.trim()
                          : widget.description;
                      final imagePath = hasImage 
                          ? widget.description.split('[IMAGE_PATH]:').last.trim()
                          : null;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cleanDesc,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDarkMode ? Colors.white70 : Colors.black87,
                              height: 1.4,
                            ),
                          ),
                          Builder(
                            builder: (context) {
                              final hasLocal = imagePath != null && File(imagePath).existsSync();
                              final hasNetwork = widget.receiptImageUrl != null && widget.receiptImageUrl!.isNotEmpty;

                              if (hasLocal || hasNetwork) {
                                return Column(
                                  children: [
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: hasLocal
                                          ? Image.file(
                                              File(imagePath),
                                              width: double.infinity,
                                              height: 200,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.network(
                                              widget.receiptImageUrl!,
                                              width: double.infinity,
                                              height: 200,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Container(
                                                  height: 80,
                                                  color: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade200,
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    'Gagal memuat gambar struk dari server',
                                                    style: TextStyle(
                                                      color: isDarkMode ? Colors.white54 : Colors.black54, 
                                                      fontSize: 12
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ],
                                );
                              }
                              return const SizedBox.shrink();
                            }
                          ),
                        ],
                      );
                    }
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Metode Pembayaran', widget.paymentMethod, isDarkMode),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Bulan Ini',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.totalMonth,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.badgeText,
                          style: TextStyle(
                            color: widget.badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: isDarkMode ? Colors.white : const Color(0xFF03254C),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

}

class ExpandableComparisonItem extends StatefulWidget {
  final String month;
  final String amount;
  final String totalIncome;
  final String totalExpense;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;
  final List<Map<String, dynamic>> transactions;

  const ExpandableComparisonItem({
    super.key,
    required this.month,
    required this.amount,
    required this.totalIncome,
    required this.totalExpense,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
    required this.transactions,
  });

  @override
  State<ExpandableComparisonItem> createState() => _ExpandableComparisonItemState();
}

class _ExpandableComparisonItemState extends State<ExpandableComparisonItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color cardBgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color dividerColor = isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color titleColor = isDarkMode ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded ? const Color(0xFF3498DB) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.month,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.amount,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.badgeText,
                        style: TextStyle(
                          color: widget.badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Divider(height: 1, color: dividerColor),
                  const SizedBox(height: 12),
                  _buildDetailRow('Total Pemasukan', widget.totalIncome, const Color(0xFF2ECC71)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Total Pengeluaran', widget.totalExpense, const Color(0xFFE74C3C)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Selisih (Tabungan)', widget.amount, isDarkMode ? Colors.white : const Color(0xFF03254C)),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        _showDetailRecapModal(context, widget.month, widget.transactions);
                      },
                      icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF3498DB)),
                      label: const Text(
                        'Lihat Rincian Transaksi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3498DB),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailRecapModal(
      BuildContext context, String monthLabel, List<Map<String, dynamic>> transactions) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color bgColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    final incomeList = transactions.where((t) => t['isExpense'] == false).toList();
    final expenseList = transactions.where((t) => t['isExpense'] == true).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Rincian Transaksi $monthLabel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    icon: Icon(Icons.close_rounded, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5)),
              const SizedBox(height: 12),
              // List Scrollable
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // --- PEMASUKAN SECTION ---
                    Text(
                      'Pemasukan',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2ECC71),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (incomeList.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Tidak ada pemasukan bulan ini',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      )
                    else
                      ...incomeList.map((t) => _buildRecapItemTile(t, isDarkMode, textColor, subtitleColor)),
                    const SizedBox(height: 20),
                    // --- PENGELUARAN SECTION ---
                    Text(
                      'Pengeluaran',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE74C3C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (expenseList.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Tidak ada pengeluaran bulan ini',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      )
                    else
                      ...expenseList.map((t) => _buildRecapItemTile(t, isDarkMode, textColor, subtitleColor)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecapItemTile(
      Map<String, dynamic> t, bool isDarkMode, Color textColor, Color subtitleColor) {
    final double amount = ((t['numericAmount'] as num?)?.toDouble() ?? 0);
    final bool isExpense = t['isExpense'] == true;
    final int iconCodePoint = t['iconCodePoint'] as int? ?? Icons.shopping_bag.codePoint;
    final String title = t['title'] as String? ?? 'Transaksi';
    final String date = t['date'] as String? ?? 'Hari Ini';
    final String time = t['time'] as String? ?? '';
    
    final Color iconColor = t['iconColorValue'] != null 
        ? Color(t['iconColorValue'] as int) 
        : (isExpense ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71));
    final Color bgColor = t['bgColorValue'] != null 
        ? Color(t['bgColorValue'] as int) 
        : (isExpense ? const Color(0xFFFDEDEC) : const Color(0xFFE8F8F5));

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1F355A).withAlpha(120) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              getIconFromCodePoint(iconCodePoint),
              color: iconColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$date  $time',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isExpense ? '-' : '+'} Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isExpense ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ─── CLASS PEMBANTU UNTUK KINERJA TARGET TABUNGAN LOKAL ───

class ParsedAllocation {
  final String targetName;
  final double amount;
  ParsedAllocation(this.targetName, this.amount);
}

class SavingsPieChartSlice {
  final double value;
  final Color color;
  final String label;

  SavingsPieChartSlice({
    required this.value,
    required this.color,
    required this.label,
  });
}

class SavingsPieChartPainter extends CustomPainter {
  final List<SavingsPieChartSlice> slices;

  SavingsPieChartPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final double total = slices.fold(0.0, (sum, slice) => sum + slice.value);
    if (total == 0) {
      // Bulatan abu-abu polos jika tidak ada data tabungan yang terkumpul
      final paint = Paint()
        ..color = Colors.grey.shade300
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2 - 6,
        paint,
      );
      return;
    }

    double startAngle = -3.1415926535 / 2;
    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius - 6);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    for (var slice in slices) {
      final double sweepAngle = (slice.value / total) * 2 * 3.1415926535;
      paint.color = slice.color;
      canvas.drawArc(rect, startAngle, sweepAngle - 0.05, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// === WIDGET HEADER AI DINAMIS (MIMO ASSISTANT) ===
class DynamicAiHeaderCard extends StatelessWidget {
  final Map<String, dynamic>? headerData;
  final bool isLoading;
  final bool isDarkMode;

  const DynamicAiHeaderCard({
    super.key,
    required this.headerData,
    required this.isLoading,
    required this.isDarkMode,
  });

  String _formatCurrency(num amount) {
    String str = amount.toInt().toString();
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String result = str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
    return 'Rp$result';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDarkMode ? Colors.white10 : Colors.black12,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isDarkMode ? Colors.white70 : const Color(0xFF03254C),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Menyiapkan ringkasan Asisten AI...',
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    // Salam real-time berdasarkan jam lokal HP
    final int currentHour = DateTime.now().hour;
    String greeting = 'Selamat Pagi';
    if (currentHour >= 4 && currentHour < 11) {
      greeting = 'Selamat Pagi';
    } else if (currentHour >= 11 && currentHour < 15) {
      greeting = 'Selamat Siang';
    } else if (currentHour >= 15 && currentHour < 18) {
      greeting = 'Selamat Sore';
    } else {
      greeting = 'Selamat Malam';
    }

    final String message = headerData!['message'] ?? '';
    final String status = headerData!['status'] ?? 'safe';
    final String statusLabel = headerData!['status_label'] ?? 'Budget Aman';
    final num budgetToday = headerData!['budget_today'] ?? 0;
    final num expenseToday = headerData!['expense_today'] ?? 0;
    final num remainingBudget = headerData!['remaining_budget'] ?? 0;
    final Map<String, dynamic>? mainSaving = headerData!['main_saving'] as Map<String, dynamic>?;

    // Warna aksen status
    Color statusBgColor = const Color(0xFF2ECC71).withValues(alpha: 0.15);
    Color statusTextColor = const Color(0xFF2ECC71);
    if (status == 'exceeded') {
      statusBgColor = Colors.red.withValues(alpha: 0.15);
      statusTextColor = Colors.redAccent;
    } else if (status == 'warning') {
      statusBgColor = Colors.orange.withValues(alpha: 0.15);
      statusTextColor = Colors.orangeAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDarkMode
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDarkMode ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (Greeting & Status Badge)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                greeting,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.white70 : Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),

          // Metrik Keuangan
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'Budget Hari Ini',
                  _formatCurrency(budgetToday),
                  isDarkMode,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricTile(
                  'Pengeluaran',
                  _formatCurrency(expenseToday),
                  isDarkMode,
                  textColor: expenseToday > budgetToday ? Colors.redAccent : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricTile(
                  'Sisa Budget',
                  _formatCurrency(remainingBudget),
                  isDarkMode,
                  textColor: const Color(0xFF3498DB),
                ),
              ),
            ],
          ),

          // Progress Target Tabungan Utama
          if (mainSaving != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.black26 : Colors.white60,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Target: ${mainSaving['name']}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      Text(
                        '${mainSaving['progress']}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8E44AD),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ((mainSaving['progress'] as num) / 100).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: isDarkMode ? Colors.white10 : Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8E44AD)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, bool isDarkMode, {Color? textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withValues(alpha: 0.04) : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: isDarkMode ? Colors.white54 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: textColor ?? (isDarkMode ? Colors.white : Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
