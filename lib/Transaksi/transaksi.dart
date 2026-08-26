// lib/Transaksi/transaksi.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../services/icon_helper.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart'; // Tambahkan ini
import '../responsive_helper.dart';
import '../beranda/receipt_detail_page.dart'; // Receipt detail page
import '../services/currency_formatter.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => TransaksiPageState();
}

class TransaksiPageState extends State<TransaksiPage> {
  // State untuk berpindah grafik: true = Pengeluaran, false = Pemasukan
  bool _showExpenseChart = true;

  // State untuk filter bulan (Default: Bulan saat ini, misal: 'Juli 2026')
  String _selectedMonthFilter = '';

  String get _currentMonthLabel {
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final now = DateTime.now();
    return '${monthNames[now.month - 1]} ${now.year}';
  }

  List<String> get _availableMonthFilters {
    final List<String> filters = ['Semua'];
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final currentLabel = _currentMonthLabel;
    final Set<String> monthsSet = {currentLabel};

    for (var tx in _transactions) {
      final dateStr = tx.date.trim();
      final dateGroupStr = tx.dateGroup.trim();

      if (dateGroupStr == 'Hari Ini' || dateGroupStr == 'Kemarin') {
        monthsSet.add(currentLabel);
      } else {
        final parsedIso = DateTime.tryParse(dateStr);
        if (parsedIso != null) {
          monthsSet.add('${monthNames[parsedIso.month - 1]} ${parsedIso.year}');
        } else {
          final parts = dateStr.split(' ');
          if (parts.length >= 3) {
            final monthStr = parts[parts.length - 2];
            final yearStr = parts.last;
            monthsSet.add('$monthStr $yearStr');
          }
        }
      }
    }

    final sortedMonths = monthsSet.toList();
    sortedMonths.sort((a, b) {
      final aParts = a.split(' ');
      final bParts = b.split(' ');
      if (aParts.length >= 2 && bParts.length >= 2) {
        final aMonthIdx = monthNames.indexWhere((m) => m.toLowerCase() == aParts[0].toLowerCase());
        final bMonthIdx = monthNames.indexWhere((m) => m.toLowerCase() == bParts[0].toLowerCase());
        final aYear = int.tryParse(aParts[1]) ?? 0;
        final bYear = int.tryParse(bParts[1]) ?? 0;
        if (aYear != bYear) return bYear.compareTo(aYear);
        return bMonthIdx.compareTo(aMonthIdx);
      }
      return 0;
    });

    filters.addAll(sortedMonths);
    return filters;
  }

  // State untuk menyimpan item transaksi yang sedang di-expand dropdown-nya
  final Set<TransactionItem> _expandedItems = {};

  // Limit anggaran global yang dibaca dari SharedPreferences
  double _limitGlobal = 0.0;

  @override
  void initState() {
    super.initState();
    _selectedMonthFilter = _currentMonthLabel;
    loadTransactions();
  }

  // ─── Load transaksi dari SharedPreferences (restore saat app dibuka) ────────
  // [F3 FIX] Sync sudah dilakukan di BerandaPage._loadAllData() saat startup.
  // Tidak perlu sync lagi di sini agar tidak ada 2 request bersamaan ke server.
  Future<void> loadTransactions() async {

    final prefs = await SharedPreferences.getInstance();

    // ❌ Hapus data lama (hardcode) dari SharedPreferences — satu kali saja
    // Tandai dengan flag 'data_cleared_v2' agar hanya dijalankan sekali
    final bool alreadyCleared = prefs.getBool('data_cleared_v2') ?? false;
    if (!alreadyCleared) {
      await prefs.remove('transactions_json');
      await prefs.remove('budget_pemasukan');
      await prefs.setBool('data_cleared_v2', true);
    }

    final decoded = await ApiService.getLocalTransactions();
    final double savedLimit =
        prefs.getDouble('budget_limit') ??
        prefs.getDouble('budget_limit_global') ??
        0.0;
    if (decoded != null) {
      final loaded = decoded
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _transactions.clear();
        _transactions.addAll(loaded);
        _limitGlobal = savedLimit;
      });
      _updateBudgetPemasukan();
    } else {
      // Data hardcode — tetap load limit-nya
      setState(() {
        _limitGlobal = savedLimit;
      });
    }
  }

  // ─── Simpan transaksi ke SharedPreferences ──────────────────────────────────
  Future<void> _saveTransactions() async {
    await ApiService.saveLocalTransactions(
        _transactions.map((t) => t.toJson()).toList());

    await _updateBudgetPemasukan();
  }

  Future<void> _updateBudgetPemasukan() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    const monthNames = [
      '', 'januari', 'februari', 'maret', 'april', 'mei', 'juni',
      'juli', 'agustus', 'september', 'oktober', 'november', 'desember'
    ];
    final currentMonthStr = monthNames[now.month];
    final currentYearStr = now.year.toString();
    
    final double totalIncome = _transactions.where((t) {
      if (t.isExpense) return false;
      final dateLower = t.date.toLowerCase();
      final groupLower = t.dateGroup.toLowerCase();
      
      bool isCurrentMonth = groupLower.contains('hari ini') || groupLower.contains('kemarin');
      
      if (!isCurrentMonth) {
         isCurrentMonth = (dateLower.contains(currentMonthStr) && dateLower.contains(currentYearStr)) ||
                          (groupLower.contains(currentMonthStr) && groupLower.contains(currentYearStr));
      }
      if (!isCurrentMonth) {
         final isoFormatMonth = '-${now.month.toString().padLeft(2, '0')}-';
         isCurrentMonth = dateLower.contains(isoFormatMonth) && dateLower.contains(currentYearStr);
      }
      return isCurrentMonth;
    }).fold(0.0, (sum, t) => sum + t.numericAmount);
    
    await prefs.setDouble('budget_pemasukan', totalIncome);
  }

  // List data transaksi (kosong - data diisi dari SharedPreferences atau input user)
  final List<TransactionItem> _transactions = [];

  void _showAddTransactionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _AddTransactionForm(
          onSave: (newItem) async {
            setState(() {
              _transactions.insert(0, newItem); // Masukkan di paling atas list
            });
            _saveTransactions(); // Simpan ke SharedPreferences
            
            // Cek limit anggaran secara dinamis jika transaksi pengeluaran (expense)
            if (newItem.isExpense) {
              NotificationService.checkBudgetLimitAndNotify(newItem.numericAmount);
            }

            // Sinkronisasi transaksi baru ke database backend Laravel dengan kategori dinamis
            try {
              // Cari label kategori berdasarkan ikon newItem
              String categoryLabel = 'Lainnya';
              if (newItem.icon == Icons.restaurant) {
                categoryLabel = 'Makanan';
              } else if (newItem.icon == Icons.bolt) {
                categoryLabel = 'Listrik';
              } else if (newItem.icon == Icons.water_drop) {
                categoryLabel = 'Air';
              } else if (newItem.icon == Icons.arrow_downward) {
                categoryLabel = 'Gaji';
              } else if (newItem.icon == Icons.shopping_bag) {
                categoryLabel = 'Belanja';
              } else if (newItem.icon == Icons.directions_car) {
                categoryLabel = 'Transport';
              } else if (newItem.icon == Icons.phone_android) {
                categoryLabel = 'Pulsa HP';
              }

              // Gabungkan label kategori dan judul transaksi menggunakan separator "|"
              final String combinedCategory = "$categoryLabel|${newItem.title}";
              final String isoDate = DateTime.now().toIso8601String();

              final response = await ApiService.createTransaction(
                type: newItem.isExpense ? 'expense' : 'income',
                amount: newItem.numericAmount,
                category: combinedCategory,
                description: newItem.description,
                date: isoDate,
                imageFile: newItem.imagePath != null && !newItem.imagePath!.startsWith('http')
                    ? File(newItem.imagePath!)
                    : null,
                // Receipt scan fields
                merchantName: newItem.merchantName,
                receiptJson: newItem.receiptJson,
                receiptScanSource: newItem.receiptScanSource,
                receiptConfidence: newItem.receiptConfidence,
              );

              final newId = response['data']?['id'] as int?;
              if (newId != null) {
                setState(() {
                  final index = _transactions.indexOf(newItem);
                  if (index != -1) {
                    _transactions[index] = TransactionItem(
                      id: newId,
                      icon: newItem.icon,
                      iconColor: newItem.iconColor,
                      bgColor: newItem.bgColor,
                      title: newItem.title,
                      time: newItem.time,
                      amount: newItem.amount,
                      isExpense: newItem.isExpense,
                      dateGroup: newItem.dateGroup,
                      numericAmount: newItem.numericAmount,
                      description: newItem.description,
                      paymentMethod: newItem.paymentMethod,
                      date: newItem.date,
                      imagePath: newItem.imagePath,
                      // Preserve receipt fields
                      merchantName: newItem.merchantName,
                      receiptJson: newItem.receiptJson,
                      receiptScanSource: newItem.receiptScanSource,
                      receiptConfidence: newItem.receiptConfidence,
                    );
                  }
                });
                _saveTransactions(); // Simpan ulang agar ID tersimpan di lokal
              }
            } catch (e) {
              debugPrint("Gagal sinkronisasi transaksi baru ke database: $e");
            }
          },
        );
      },
    );
  }

  // Helper: Format nominal mata uang penuh (Rp 1.000.000)
  String _formatFullAmount(double val) {
    return 'Rp. ${val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  // Helper: Format nominal ringkas (Rp 1Jt / Rp 25Rb) untuk layout padat
  String _formatCompactAmount(double val) {
    if (val >= 1000000) {
      return 'Rp ${(val / 1000000).toStringAsFixed(1).replaceAll('.0', '')}Jt';
    } else if (val >= 1000) {
      return 'Rp ${(val / 1000).toStringAsFixed(0)}Rb';
    } else {
      return 'Rp ${val.toStringAsFixed(0)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double screenWidth = MediaQuery.of(context).size.width;
    
    // Breakpoint dinamis untuk layout menengah ke atas (Tablet/Widescreen)
    final bool isWideLayout = screenWidth >= 800;
    
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);
    // Lebar konten maksimal disesuaikan: 1100dp untuk layar lebar agar kolom ganda leluasa
    final double maxContentWidth = isWideLayout ? 1100.0 : ResponsiveHelper.contentMaxWidth(context);

    // Filter list transaksi berdasarkan filter bulan yang dipilih
    final List<TransactionItem> filteredTransactions = _transactions.where((tx) {
      if (_selectedMonthFilter == 'Semua') return true;

      final dateStr = tx.date.trim();
      final dateGroupStr = tx.dateGroup.trim();
      final currentLabel = _currentMonthLabel;
      const monthNames = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];

      String txMonthLabel = currentLabel;

      if (dateGroupStr == 'Hari Ini' || dateGroupStr == 'Kemarin') {
        txMonthLabel = currentLabel;
      } else {
        final parsedIso = DateTime.tryParse(dateStr);
        if (parsedIso != null) {
          txMonthLabel = '${monthNames[parsedIso.month - 1]} ${parsedIso.year}';
        } else {
          final parts = dateStr.split(' ');
          if (parts.length >= 3) {
            final monthStr = parts[parts.length - 2];
            final yearStr = parts.last;
            txMonthLabel = '$monthStr $yearStr';
          }
        }
      }

      return _selectedMonthFilter.toLowerCase() == txMonthLabel.toLowerCase();
    }).toList();

    // Mengelompokkan transaksi berdasarkan grup tanggal
    final Map<String, List<TransactionItem>> groupedTransactions = {};
    for (var tx in filteredTransactions) {
      groupedTransactions.putIfAbsent(tx.dateGroup, () => []).add(tx);
    }

    // Kalkulasi data chart secara dinamis dari list transaksi
    double totalExpense = 0;
    double totalIncome = 0;

    final Map<String, double> expenseCategoryMap = {};
    final Map<String, double> incomeCategoryMap = {};

    final Map<String, Color> categoryColors = {
      'Makanan': const Color(0xFFE74C3C), // Merah
      'Listrik': const Color(0xFFF1C40F), // Kuning
      'Air': const Color(0xFF3498DB), // Biru
      'Gaji': const Color(0xFF2ECC71), // Hijau
      'Belanja': const Color(0xFF9B59B6), // Ungu
      'Transport': const Color(0xFFE67E22), // Orange
      'Pulsa HP': const Color(0xFF1ABC9C), // Toska/Teal
      'Lainnya': Colors.grey.shade400,
    };

    for (var tx in filteredTransactions) {
      String category = 'Lainnya';
      if (tx.icon == Icons.restaurant) {
        category = 'Makanan';
      } else if (tx.icon == Icons.bolt) {
        category = 'Listrik';
      } else if (tx.icon == Icons.water_drop) {
        category = 'Air';
      } else if (tx.icon == Icons.arrow_downward) {
        category = 'Gaji';
      } else if (tx.icon == Icons.shopping_bag) {
        category = 'Belanja';
      } else if (tx.icon == Icons.directions_car) {
        category = 'Transport';
      } else if (tx.icon == Icons.phone_android) {
        category = 'Pulsa HP';
      }

      if (tx.isExpense) {
        totalExpense += tx.numericAmount;
        expenseCategoryMap[category] =
            (expenseCategoryMap[category] ?? 0.0) + tx.numericAmount;
      } else {
        totalIncome += tx.numericAmount;
        incomeCategoryMap[category] =
            (incomeCategoryMap[category] ?? 0.0) + tx.numericAmount;
      }
    }

    // Menghasilkan slice pie chart berdasarkan tab yang aktif
    final List<PieChartSlice> currentSlices = [];
    final double totalActiveAmount = _showExpenseChart
        ? totalExpense
        : totalIncome;
    final Map<String, double> activeMap = _showExpenseChart
        ? expenseCategoryMap
        : incomeCategoryMap;

    activeMap.forEach((category, value) {
      currentSlices.add(
        PieChartSlice(
          value: value,
          color: categoryColors[category] ?? Colors.grey.shade400,
          label: category,
        ),
      );
    });

    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        final Color currentBgColor = isDarkMode
            ? const Color(0xFF0B1528)
            : const Color(0xFFF7F9FC);
        final Color headerColor = isDarkMode
            ? const Color(0xFF061A33)
            : const Color(0xFF03254C);
        final Color cardBgColor = isDarkMode
            ? const Color(0xFF13223C)
            : Colors.white;
        final Color textColor = isDarkMode
            ? Colors.white
            : const Color(0xFF03254C);
        final Color subTextInCard = isDarkMode
            ? Colors.grey.shade400
            : Colors.grey.shade500;
        final Color dividerColor = isDarkMode
            ? const Color(0xFF1F355A)
            : const Color(0xFFF0F2F5);
        // Radius sesuai Figma: 5
        final double headerRadius = 5.0;

        // ============================================================
        // LAYOUT 1: KOLOM GANDA / SIDE-BY-SIDE (Tablet & Layar Lebar)
        // ============================================================
        if (isWideLayout) {
          return Container(
            color: currentBgColor,
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async => await loadTransactions(),
                color: const Color(0xFFE25822),
                backgroundColor: cardBgColor,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Column(
                    children: [
                      // Header Page (Biru Navy tipis di atas)
                      Container(
                        width: double.infinity,
                        color: headerColor,
                        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxContentWidth),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedMonthFilter == 'Semua'
                                      ? 'Riwayat Transaksi'
                                      : 'Riwayat ($_selectedMonthFilter)',
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.scaledFont(context, 20),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  color: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                  onSelected: (val) => setState(() => _selectedMonthFilter = val),
                                  icon: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                                    child: const Icon(Icons.filter_list, color: Colors.white, size: 20),
                                  ),
                                  itemBuilder: (context) => _availableMonthFilters.map((String monthLabel) {
                                    return PopupMenuItem<String>(
                                      value: monthLabel,
                                      child: Text(
                                        monthLabel == 'Semua' ? 'Semua Bulan' : monthLabel,
                                        style: TextStyle(
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                          fontWeight: _selectedMonthFilter == monthLabel ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Konten Utama Kolom Ganda
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxContentWidth),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // KOLOM KIRI (40% Lebar): Visual Card Ringkasan & Chart
                                Expanded(
                                  flex: 4,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: cardBgColor,
                                      borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withAlpha(isDarkMode ? 24 : 12), blurRadius: 20, offset: const Offset(0, 8)),
                                      ],
                                    ),
                                    padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('RINGKASAN GRAFIK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subTextInCard, letterSpacing: 0.5)),
                                        const SizedBox(height: 14),
                                        Text(
                                          _showExpenseChart ? 'Total Pengeluaran' : 'Total Pemasukan',
                                          style: TextStyle(fontSize: 12, color: subTextInCard, fontWeight: FontWeight.w500),
                                        ),
                                        Text(
                                          _formatFullAmount(totalActiveAmount),
                                          style: TextStyle(
                                            fontSize: ResponsiveHelper.scaledFont(context, 20),
                                            color: _showExpenseChart ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 20),

                                        // Doughnut Chart & Legend Kategori
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (currentSlices.isEmpty)
                                                    Text('Tidak ada transaksi', style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontStyle: FontStyle.italic))
                                                  else
                                                    ...currentSlices.take(4).map((slice) {
                                                      final double pct = totalActiveAmount > 0 ? (slice.value / totalActiveAmount) * 100 : 0;
                                                      return Padding(
                                                        padding: const EdgeInsets.only(bottom: 8.0),
                                                        child: Row(
                                                          children: [
                                                            Container(width: 8, height: 8, decoration: BoxDecoration(color: slice.color, shape: BoxShape.circle)),
                                                            const SizedBox(width: 8),
                                                            Expanded(
                                                              child: Text(
                                                                '${slice.label} (${pct.toStringAsFixed(0)}%)',
                                                                style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600),
                                                                overflow: TextOverflow.ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 100,
                                                  height: 100,
                                                  child: CustomPaint(painter: PieChartPainter(slices: currentSlices)),
                                                ),
                                                Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text('Total', style: TextStyle(fontSize: 9, color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
                                                    Text(_formatCompactAmount(totalActiveAmount), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 24),

                                        // Progress Limit Anggaran
                                        Text('LIMIT ANGGARAN GLOBAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subTextInCard, letterSpacing: 0.5)),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Limit Anggaran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor)),
                                            if (_limitGlobal > 0)
                                              Text(
                                                (_limitGlobal - totalExpense) >= 0 ? 'Sisa: ${_formatFullAmount(_limitGlobal - totalExpense)}' : 'Lebih: ${_formatFullAmount(totalExpense - _limitGlobal)}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: (totalExpense / _limitGlobal) >= 1.0 ? const Color(0xFFE74C3C) : (totalExpense / _limitGlobal) >= 0.8 ? const Color(0xFFF39C12) : const Color(0xFF2ECC71),
                                                ),
                                              )
                                            else
                                              const Text('Belum diatur', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: _limitGlobal > 0 ? (totalExpense / _limitGlobal).clamp(0.0, 1.0) : 0.0,
                                            backgroundColor: isDarkMode ? const Color(0xFF1F355A) : Colors.grey.shade100,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              _limitGlobal > 0 && (totalExpense / _limitGlobal) >= 1.0 ? const Color(0xFFE74C3C) : _limitGlobal > 0 && (totalExpense / _limitGlobal) >= 0.8 ? const Color(0xFFF39C12) : const Color(0xFF2ECC71),
                                            ),
                                            minHeight: 7,
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        Divider(height: 1, color: dividerColor),
                                        const SizedBox(height: 20),

                                        // Tombol Masuk/Keluar
                                        Row(
                                          children: [
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () => setState(() => _showExpenseChart = false),
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 200),
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: !_showExpenseChart ? const Color(0xFF2ECC71) : const Color(0xFF2ECC71).withAlpha(20),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: const Color(0xFF2ECC71), width: 1.5),
                                                  ),
                                                  child: Text(
                                                    'Masuk: ${_formatCompactAmount(totalIncome)}',
                                                    style: TextStyle(color: !_showExpenseChart ? Colors.white : const Color(0xFF27AE60), fontSize: 11, fontWeight: FontWeight.bold),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () => setState(() => _showExpenseChart = true),
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 200),
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: _showExpenseChart ? const Color(0xFFE74C3C) : const Color(0xFFE74C3C).withAlpha(20),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: const Color(0xFFE74C3C), width: 1.5),
                                                  ),
                                                  child: Text(
                                                    'Keluar: ${_formatCompactAmount(totalExpense)}',
                                                    style: TextStyle(color: _showExpenseChart ? Colors.white : const Color(0xFFC0392B), fontSize: 11, fontWeight: FontWeight.bold),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 24),

                                // KOLOM KANAN (60% Lebar): Daftar Riwayat Transaksi
                                Expanded(
                                  flex: 6,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: cardBgColor,
                                      borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withAlpha(isDarkMode ? 12 : 6), blurRadius: 15, offset: const Offset(0, 6)),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Aktivitas Transaksi',
                                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                                            ),
                                            TextButton.icon(
                                              onPressed: () => _showAddTransactionDialog(context),
                                              icon: Icon(Icons.add, size: 18, color: isDarkMode ? Colors.white70 : const Color(0xFF021B37)),
                                              label: Text('Tambah', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white70 : const Color(0xFF021B37))),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        if (filteredTransactions.isEmpty)
                                          Center(
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 40.0),
                                              child: Text('Belum ada transaksi di bulan ini.', style: TextStyle(color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                                            ),
                                          )
                                        else
                                          ...groupedTransactions.entries.expand(
                                            (entry) => [
                                              _buildSectionTitle(entry.key),
                                              ...entry.value.map((item) => _buildTransactionTile(item)),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // ============================================================
        // LAYOUT 2: LAYOUT MOBILE STANDAR (Ponsel Kecil & Menengah)
        // ============================================================
        return Container(
          color: currentBgColor,
          child: SafeArea(
            top: false, // Membiarkan warna header biru navy naik menutupi status bar HP di atas
            child: Column(
              children: [
                Stack(
                  children: [
                    // 1. Background Biru Navy Header
                    Container(
                      height: statusBarHeight + 190, // Tinggi background biru navy dinamis
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: headerColor,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(headerRadius),
                          bottomRight: Radius.circular(headerRadius),
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxContentWidth),
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: statusBarHeight + 22,
                              left: horizontalPadding,
                              right: horizontalPadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Judul Halaman
                                    Expanded(
                                      child: Text(
                                        _selectedMonthFilter == 'Semua'
                                            ? 'Riwayat Transaksi'
                                            : 'Riwayat ($_selectedMonthFilter)',
                                        style: TextStyle(
                                          fontSize: ResponsiveHelper.scaledFont(context, 18),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // Ikon Tombol Filter (Interaktif)
                                    PopupMenuButton<String>(
                                      color: isDarkMode ? const Color(0xFF1B2A47) : Colors.white,
                                      onSelected: (String value) {
                                        setState(() {
                                          _selectedMonthFilter = value;
                                        });
                                      },
                                      offset: const Offset(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      icon: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(30),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.filter_list,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      itemBuilder: (BuildContext context) => _availableMonthFilters.map((String monthLabel) {
                                            return PopupMenuItem<String>(
                                              value: monthLabel,
                                              child: Text(
                                                monthLabel == 'Semua' ? 'Semua Bulan' : monthLabel,
                                                style: TextStyle(
                                                  color: isDarkMode ? Colors.white : Colors.black87,
                                                  fontWeight: _selectedMonthFilter == monthLabel ? FontWeight.bold : FontWeight.normal,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2. Card Melayang (Doughnut Chart & Slider)
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: statusBarHeight + 90,
                            ), // Jarak agar melayang menimpa bagian bawah biru — standar Android
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cardBgColor,
                                  borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(
                                        isDarkMode ? 24 : 12,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(ResponsiveHelper.cardPadding(context)),
                                child: Column(
                                  children: [

                                    // ROW UTAMA: PIE CHART & LEGEND
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // SISI KIRI: Total Nominal & Legend Kategori
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _showExpenseChart
                                                    ? 'Total Pengeluaran'
                                                    : 'Total Pemasukan',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 12),
                                                  color: subTextInCard,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _formatFullAmount(
                                                  totalActiveAmount,
                                                ),
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 20),
                                                  color: _showExpenseChart
                                                      ? const Color(0xFFE74C3C)
                                                      : const Color(0xFF2ECC71),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              // List Legend Kategori Dinamis
                                              if (currentSlices.isEmpty)
                                                Text(
                                                  'Tidak ada transaksi',
                                                  style: TextStyle(
                                                    fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                    color: Colors.grey.shade400,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                )
                                              else
                                                ...currentSlices.take(3).map((
                                                  slice,
                                                ) {
                                                  final double pct =
                                                      totalActiveAmount > 0
                                                      ? (slice.value /
                                                                totalActiveAmount) *
                                                            100
                                                      : 0;
                                                  return Padding(
                                                    padding: const EdgeInsets.only(
                                                      bottom: 6,
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          width: ResponsiveHelper.isSmallPhone(context) ? 6 : 8,
                                                          height: ResponsiveHelper.isSmallPhone(context) ? 6 : 8,
                                                          decoration: BoxDecoration(
                                                            color: slice.color,
                                                            shape: BoxShape.circle,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Expanded(
                                                          child: Text(
                                                            '${slice.label} (${pct.toStringAsFixed(0)}%)',
                                                            style: TextStyle(
                                                              fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                              color: isDarkMode
                                                                  ? Colors
                                                                        .grey
                                                                        .shade300
                                                                  : Colors
                                                                        .grey
                                                                        .shade600,
                                                            ),
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                            ],
                                          ),
                                        ),

                                        // SISI KANAN: DOUGHNUT CHART CUSTOM PAINT
                                        Expanded(
                                          flex: 2,
                                          child: Center(
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                SizedBox(
                                                  width: ResponsiveHelper.isSmallPhone(context) ? 75 : 90,
                                                  height: ResponsiveHelper.isSmallPhone(context) ? 75 : 90,
                                                  child: CustomPaint(
                                                    painter: PieChartPainter(
                                                      slices: currentSlices,
                                                    ),
                                                  ),
                                                ),
                                                Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      'Total',
                                                      style: TextStyle(
                                                        fontSize: ResponsiveHelper.scaledFont(context, 9),
                                                        color: Colors.grey.shade400,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      _formatCompactAmount(
                                                        totalActiveAmount,
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                        fontWeight: FontWeight.bold,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),
                                    // Widget Progress Bar Limit Anggaran
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Limit Anggaran',
                                              style: TextStyle(
                                                fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                fontWeight: FontWeight.bold,
                                                color: textColor,
                                              ),
                                            ),
                                            if (_limitGlobal > 0)
                                              Text(
                                                (_limitGlobal - totalExpense) >= 0
                                                    ? 'Sisa: ${_formatFullAmount(_limitGlobal - totalExpense)}'
                                                    : 'Lebih: ${_formatFullAmount(totalExpense - _limitGlobal)}',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      (totalExpense /
                                                              _limitGlobal) >=
                                                          1.0
                                                      ? const Color(0xFFE74C3C)
                                                      : (totalExpense /
                                                                _limitGlobal) >=
                                                            0.8
                                                      ? const Color(0xFFF39C12)
                                                      : const Color(0xFF2ECC71),
                                                ),
                                              )
                                            else
                                              Text(
                                                'Belum diatur',
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                  color: Colors.grey,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: _limitGlobal > 0
                                                ? (totalExpense / _limitGlobal)
                                                      .clamp(0.0, 1.0)
                                                : 0.0,
                                            backgroundColor: isDarkMode
                                                ? const Color(0xFF1F355A)
                                                : Colors.grey.shade100,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  _limitGlobal > 0 &&
                                                          (totalExpense /
                                                                  _limitGlobal) >=
                                                              1.0
                                                      ? const Color(0xFFE74C3C)
                                                      : _limitGlobal > 0 &&
                                                            (totalExpense /
                                                                    _limitGlobal) >=
                                                                0.8
                                                      ? const Color(0xFFF39C12)
                                                      : const Color(0xFF2ECC71),
                                                ),
                                            minHeight: 7,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),
                                    Divider(
                                      height: 1,
                                      color: dividerColor,
                                    ), // Garis pembatas abu-abu tipis
                                    const SizedBox(height: 12),

                                    // BAGIAN BAWAH CARD: Toggle Masuk / Keluar
                                    Row(
                                      children: [
                                        // TOMBOL MASUK (PEMASUKAN)
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(() => _showExpenseChart = false),
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 200),
                                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                              decoration: BoxDecoration(
                                                color: !_showExpenseChart
                                                    ? const Color(0xFF2ECC71)
                                                    : const Color(0xFF2ECC71).withAlpha(20),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: const Color(0xFF2ECC71), width: 1.5),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.arrow_downward_rounded,
                                                    size: 13,
                                                    color: !_showExpenseChart ? Colors.white : const Color(0xFF27AE60),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Flexible(
                                                    child: Text(
                                                      'Masuk: ${_formatCompactAmount(totalIncome)}',
                                                      style: TextStyle(
                                                        color: !_showExpenseChart ? Colors.white : const Color(0xFF27AE60),
                                                        fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        // TOMBOL KELUAR (PENGELUARAN)
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(() => _showExpenseChart = true),
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 200),
                                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                              decoration: BoxDecoration(
                                                color: _showExpenseChart
                                                    ? const Color(0xFFE74C3C)
                                                    : const Color(0xFFE74C3C).withAlpha(20),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: const Color(0xFFE74C3C), width: 1.5),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.arrow_upward_rounded,
                                                    size: 13,
                                                    color: _showExpenseChart ? Colors.white : const Color(0xFFC0392B),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Flexible(
                                                    child: Text(
                                                      'Keluar: ${_formatCompactAmount(totalExpense)}',
                                                      style: TextStyle(
                                                        color: _showExpenseChart ? Colors.white : const Color(0xFFC0392B),
                                                        fontSize: ResponsiveHelper.scaledFont(context, 11),
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ==========================================
                // BAGIAN BAWAH (SCROLLABLE): Daftar Riwayat Transaksi
                // ==========================================
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await loadTransactions();
                    },
                    color: const Color(0xFFE25822),
                    backgroundColor: cardBgColor,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: ResponsiveHelper.centered(
                        context: context,
                        withPadding: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: horizontalPadding,
                            right: horizontalPadding,
                            top: 20,
                            bottom: 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Aktivitas Transaksi',
                                    style: TextStyle(
                                      fontSize: ResponsiveHelper.scaledFont(context, 16),
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                  // Tombol Tambah Transaksi
                                  TextButton.icon(
                                    onPressed: () {
                                      _showAddTransactionDialog(context);
                                    },
                                    icon: Icon(
                                      Icons.add,
                                      size: ResponsiveHelper.scaledFont(context, 18),
                                      color: isDarkMode
                                          ? Colors.white70
                                          : const Color(0xFF021B37),
                                    ),
                                    label: Text(
                                      'Tambah',
                                      style: TextStyle(
                                        fontSize: ResponsiveHelper.scaledFont(context, 13),
                                        fontWeight: FontWeight.bold,
                                        color: isDarkMode
                                            ? Colors.white70
                                            : const Color(0xFF021B37),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Looping data transaksi dinamis berdasarkan pengelompokan tanggal
                              ...groupedTransactions.entries.expand(
                                (entry) => [
                                  _buildSectionTitle(entry.key),
                                  ...entry.value.map(
                                    (item) => _buildTransactionTile(item),
                                  ),
                                ],
                              ),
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
        );
      },
    );
  }

  // Aksi: Membuka Dialog Konfirmasi Hapus
  void _confirmDeleteTransaction(BuildContext context, TransactionItem item) {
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
              // Warning Icon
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
              // Title
              Text(
                'Hapus Transaksi?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF03254C),
                ),
              ),
              const SizedBox(height: 10),
              // Body
              Text(
                'Apakah Anda yakin ingin menghapus "${item.title}"? Tindakan ini tidak dapat dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final targetItem = item;
                      Navigator.pop(context);

                      // Sinkronisasi hapus ke database backend Laravel lebih dulu
                      if (targetItem.id != null) {
                        try {
                          await ApiService.deleteTransaction(targetItem.id!);
                        } catch (e) {
                          debugPrint("Gagal menghapus transaksi di backend (offline): $e");
                          final prefs = await SharedPreferences.getInstance();
                          final pending = prefs.getStringList('pending_delete_ids') ?? [];
                          final idStr = targetItem.id.toString();
                          if (!pending.contains(idStr)) {
                            pending.add(idStr);
                            await prefs.setStringList('pending_delete_ids', pending);
                          }
                        }
                      }

                      setState(() {
                        _transactions.remove(targetItem);
                        _expandedItems.remove(targetItem);
                      });
                      _saveTransactions(); // Simpan ke SharedPreferences
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE74C3C),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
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
        );
      },
    );
  }

  // Aksi: Membuka Form untuk Mengedit Transaksi
  void _showEditTransactionDialog(BuildContext context, TransactionItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _AddTransactionForm(
          initialItem: item, // Melewatkan item yang diedit untuk pra-populasi
          onSave: (editedItem) async {
            setState(() {
              final index = _transactions.indexOf(item);
              if (index != -1) {
                _transactions[index] = editedItem;
              }
            });
            _saveTransactions(); // Simpan ke SharedPreferences

            // Sinkronisasi update ke database backend Laravel
            if (editedItem.id != null) {
              try {
                // Cari nama kategori dari ikon editedItem
                String categoryLabel = 'Lainnya';
                if (editedItem.icon == Icons.restaurant) {
                  categoryLabel = 'Makanan';
                } else if (editedItem.icon == Icons.bolt) {
                  categoryLabel = 'Listrik';
                } else if (editedItem.icon == Icons.water_drop) {
                  categoryLabel = 'Air';
                } else if (editedItem.icon == Icons.arrow_downward) {
                  categoryLabel = 'Gaji';
                } else if (editedItem.icon == Icons.shopping_bag) {
                  categoryLabel = 'Belanja';
                } else if (editedItem.icon == Icons.directions_car) {
                  categoryLabel = 'Transport';
                } else if (editedItem.icon == Icons.phone_android) {
                  categoryLabel = 'Pulsa HP';
                }

                final String combinedCategory = "$categoryLabel|${editedItem.title}";

                await ApiService.updateTransaction(
                  id: editedItem.id!,
                  type: editedItem.isExpense ? 'expense' : 'income',
                  amount: editedItem.numericAmount,
                  category: combinedCategory,
                  description: editedItem.description,
                );
              } catch (e) {
                debugPrint("Gagal update transaksi di backend: $e");
              }
            }
          },
        );
      },
    );
  }

  // Helper Function untuk Membuka Dialog Zoom Gambar Fullscreen Lightbox
  void _showZoomableImageDialog(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: imagePath.startsWith('http')
                      ? Image.network(imagePath, fit: BoxFit.contain)
                      : Image.file(File(imagePath), fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 30),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              const Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Cubit untuk memperbesar (Pinch to Zoom)',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 9. WIDGET BUILDER: Membuat teks pemisah grup tanggal (Hari ini, kemarin, dll)
  Widget _buildSectionTitle(String title) {
    final bool isDarkMode = isDarkModeNotifier.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // 10. WIDGET BUILDER: Membuat baris item list transaksi (Dropdown / Expandable)
  Widget _buildTransactionTile(TransactionItem item) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final isExpanded = _expandedItems.contains(item);
    final Color cardBgColor = isDarkMode
        ? const Color(0xFF13223C)
        : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDarkMode ? 8 : 4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isExpanded
            ? Border.all(
                color: const Color(0xFF3498DB).withAlpha(120),
                width: 1.5,
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            // Jika transaksi dari AI scan → buka halaman detail struk
            if (item.receiptScanSource == 'ai_scan' && item.receiptJson != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReceiptDetailPage(transaction: item),
                ),
              );
              return;
            }
            setState(() {
              if (isExpanded) {
                _expandedItems.remove(item);
              } else {
                _expandedItems.add(item);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    // Lingkaran Ikon kategori transaksi
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: item.bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: item.iconColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    // Kolom berisi Nama Transaksi dan Waktu/Jam
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (item.receiptScanSource == 'ai_scan') ...
                                [
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C3AED).withAlpha(30),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFF7C3AED).withAlpha(80),
                                      ),
                                    ),
                                    child: const Text(
                                      '🧾 Scan AI',
                                      style: TextStyle(
                                        color: Color(0xFF8B5CF6),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.time,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDarkMode
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Nominal Transaksi (Berwarna merah jika pengeluaran, hijau jika pemasukan)
                    Text(
                      item.amount,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: item.isExpense
                            ? const Color(0xFFE74C3C)
                            : const Color(0xFF2ECC71),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Icon Dropdown Indicator
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),

                if (isExpanded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(
                      color: isDarkMode
                          ? Colors.grey.shade800
                          : Colors.grey.shade100,
                      height: 1,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'DESKRIPSI',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            item.date,
                            style: TextStyle(
                              fontSize: 10,
                              color: isDarkMode
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description.contains('[IMAGE_PATH]:')
                            ? item.description.split('[IMAGE_PATH]:').first.trim()
                            : item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white70 : Colors.black87,
                          height: 1.3,
                        ),
                      ),
                      if (item.imagePath != null && item.imagePath!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => _showZoomableImageDialog(context, item.imagePath!),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: isDarkMode
                                  ? Colors.black26
                                  : Colors.grey.withValues(alpha: 0.1),
                              border: Border.all(
                                color: isDarkMode
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: item.imagePath!.startsWith('http')
                                      ? Image.network(item.imagePath!, height: 48, width: 48, fit: BoxFit.cover)
                                      : Image.file(File(item.imagePath!), height: 48, width: 48, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bukti Struk / Transaksi',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        'Klik untuk melihat & zoom foto',
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.zoom_in, color: Colors.blue, size: 22),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Metode Pembayaran',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          Text(
                            item.paymentMethod,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Colors.white70
                                  : const Color(0xFF03254C),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Bulan Ini',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.amount,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: item.isExpense
                                      ? const Color(0xFFE74C3C)
                                      : const Color(0xFF2ECC71),
                                ),
                              ),
                            ],
                          ),
                          // Tombol Edit & Hapus Berdampingan di Kanan Bawah
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Tombol Edit
                              ElevatedButton.icon(
                                onPressed: () {
                                  _showEditTransactionDialog(context, item);
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  size: 12,
                                  color: Colors.blue,
                                ),
                                label: const Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.withAlpha(15),
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(
                                      color: Colors.blue,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Tombol Hapus
                              ElevatedButton.icon(
                                onPressed: () {
                                  _confirmDeleteTransaction(context, item);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  size: 12,
                                  color: Colors.red,
                                ),
                                label: const Text(
                                  'Hapus',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withAlpha(15),
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(
                                      color: Colors.red,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 11. CUSTOM PAINTER: Menggambar Pie/Doughnut Chart interaktif
class PieChartSlice {
  final double value;
  final Color color;
  final String label;

  PieChartSlice({
    required this.value,
    required this.color,
    required this.label,
  });
}

class PieChartPainter extends CustomPainter {
  final List<PieChartSlice> slices;

  PieChartPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final double total = slices.fold(0.0, (sum, slice) => sum + slice.value);
    if (total == 0) {
      // Bulatan abu-abu polos jika tidak ada data
      final paint = Paint()
        ..color = Colors.grey.shade100
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2 - 7,
        paint,
      );
      return;
    }

    double startAngle = -3.1415926535 / 2; // Mulai dari atas jam 12
    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius - 7);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round; // Ujung slice membulat halus

    for (var slice in slices) {
      final double sweepAngle = (slice.value / total) * 2 * 3.1415926535;
      paint.color = slice.color;
      // Berikan sedikit celah (gap) antar potongan slice agar terlihat modern
      canvas.drawArc(rect, startAngle, sweepAngle - 0.05, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ==========================================
// 12. MODEL DATA UNTUK ITEM TRANSAKSI
// ==========================================
class TransactionItem {
  final int? id; // ID dari database backend Laravel
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String time;
  final String amount;
  final bool isExpense;
  final String dateGroup;
  final double numericAmount; // Nilai numerik nominal transaksi
  final String description; // Deskripsi detail transaksi
  final String paymentMethod; // Metode pembayaran (misal: Cash, E-Wallet, Transfer)
  final String date; // Tanggal lengkap transaksi
  final String? imagePath; // Path file lokal atau URL bukti foto transaksi
  // Receipt scan fields
  final String? merchantName;
  final String? receiptImageUrl;
  final String? receiptJson; // JSON string dari AI scan
  final String? receiptScanSource; // "ai_scan" | null
  final String? receiptConfidence; // "HIGH" | "MEDIUM" | "LOW" | null

  TransactionItem({
    this.id,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.time,
    required this.amount,
    required this.isExpense,
    required this.dateGroup,
    required this.numericAmount,
    this.description = 'Tidak ada deskripsi',
    this.paymentMethod = 'Cash',
    this.date = 'Hari Ini',
    this.imagePath,
    this.merchantName,
    this.receiptImageUrl,
    this.receiptJson,
    this.receiptScanSource,
    this.receiptConfidence,
  });

  // ─── Serialisasi ke JSON untuk disimpan ke SharedPreferences ────────────────
  Map<String, dynamic> toJson() => {
    'id': id,
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily ?? 'MaterialIcons',
    'iconColorValue': iconColor.toARGB32(),
    'bgColorValue': bgColor.toARGB32(),
    'title': title,
    'time': time,
    'amount': amount,
    'isExpense': isExpense,
    'dateGroup': dateGroup,
    'numericAmount': numericAmount,
    'description': description,
    'paymentMethod': paymentMethod,
    'date': date,
    'imagePath': imagePath,
    'merchantName': merchantName,
    'receiptImageUrl': receiptImageUrl,
    'receiptJson': receiptJson,
    'receiptScanSource': receiptScanSource,
    'receiptConfidence': receiptConfidence,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as int?,
      icon: getIconFromCodePoint(json['iconCodePoint'] as int),
      iconColor: Color(json['iconColorValue'] as int),
      bgColor: Color(json['bgColorValue'] as int),
      title: json['title'] as String,
      time: json['time'] as String,
      amount: json['amount'] as String,
      isExpense: json['isExpense'] as bool,
      dateGroup: json['dateGroup'] as String,
      numericAmount: (json['numericAmount'] as num).toDouble(),
      description: json['description'] as String? ?? 'Tidak ada deskripsi',
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
      date: json['date'] as String? ?? 'Hari Ini',
      imagePath: json['imagePath'] as String?,
      merchantName: json['merchantName'] as String?,
      receiptImageUrl: json['receiptImageUrl'] as String?,
      receiptJson: json['receiptJson'] as String?,
      receiptScanSource: json['receiptScanSource'] as String?,
      receiptConfidence: json['receiptConfidence'] as String?,
    );
  }
}

// ==========================================
// 13. WIDGET FORM TAMBAH TRANSAKSI (BOTTOM SHEET)
// ==========================================
class _AddTransactionForm extends StatefulWidget {
  final Function(TransactionItem) onSave;
  final TransactionItem? initialItem;

  const _AddTransactionForm({required this.onSave, this.initialItem});

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedPaymentMethod = 'Cash';
  final List<String> _paymentMethods = ['Cash', 'Transfer', 'E-Wallet', 'QRIS', 'Kartu Kredit'];

  bool _isExpense = true; // Default Pengeluaran
  IconData _selectedIcon = Icons.restaurant;
  Color _selectedIconColor = const Color(0xFFE74C3C);

  File? _selectedImage;
  String? _existingImagePath;
  final ImagePicker _picker = ImagePicker();

  // ─── Receipt scan state ──────────────────────────────────────────
  bool _isScanning = false;
  Map<String, dynamic>? _scannedReceiptData;
  String? _receiptScanSource;
  String? _receiptConfidence;
  String? _merchantName;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _existingImagePath = null;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  /// Scan struk fisik dengan AI → auto-fill form
  Future<void> _scanReceiptAndFill() async {
    // 1. Tanya sumber: Kamera atau Galeri
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ReceiptSourcePicker(),
    );
    if (source == null) return;

    XFile? pickedFile;
    try {
      pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka kamera/galeri')),
        );
      }
      return;
    }
    if (pickedFile == null) return;

    final int currentQuota = await ApiService.getAIQuota();
    if (currentQuota <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Kuota AI harian Anda telah habis (0%). Upgrade ke Premium untuk scan struk lebih leluasa!'),
            backgroundColor: Color(0xFFE67E22),
          ),
        );
      }
      return;
    }

    setState(() => _isScanning = true);

    try {
      // 2. Kompres ke WebP
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        pickedFile.path,
        format: CompressFormat.webp,
        quality: 80,
        minWidth: 800,
      );
      if (compressedBytes == null) throw Exception('Gagal kompres gambar');

      // 3. Simpan file sementara
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.webp',
      );
      await tempFile.writeAsBytes(compressedBytes);

      // 4. Encode base64 → kirim ke AI
      final base64Str = base64Encode(compressedBytes);
      final receiptData = await ApiService.scanReceipt(base64Str);

      if (receiptData.isEmpty) {
        throw Exception('AI gagal membaca struk');
      }

      final data = receiptData;

      // 5. Auto-fill form
      setState(() {
        _scannedReceiptData = data;
        _selectedImage = tempFile;
        _existingImagePath = null;
        _receiptScanSource = 'ai_scan';
        _receiptConfidence =
            data['math_validation_passed'] == true ? 'HIGH' : 'MEDIUM';
        _merchantName = data['store_name']?.toString();

        // Judul ← nama toko
        if (_merchantName != null && _merchantName!.isNotEmpty) {
          _titleController.text = _merchantName!;
        }

        // Nominal ← total_amount
        final total = data['total_amount'];
        if (total != null) {
          final totalVal = total is num
              ? total.toDouble()
              : double.tryParse(total.toString()) ?? 0.0;
          if (totalVal > 0) {
            _amountController.text = formatCurrencyWithDots(totalVal.toStringAsFixed(0));
          }
        }

        // Kategori default → Belanja
        _isExpense = true;
        _selectedIcon = Icons.shopping_bag;
        _selectedIconColor = const Color(0xFF9B59B6);

        // Deskripsi ← item-item
        final items = data['items'] as List<dynamic>? ?? [];
        if (items.isNotEmpty && _descriptionController.text.isEmpty) {
          final itemNames = items
              .take(3)
              .map((i) =>
                  (i as Map<String, dynamic>)['item_name']?.toString() ?? '')
              .where((n) => n.isNotEmpty)
              .join(', ');
          if (itemNames.isNotEmpty) {
            _descriptionController.text = itemNames +
                (items.length > 3
                    ? ', +${items.length - 3} item lainnya'
                    : '');
          }
        }

        // Metode bayar
        final paymentRaw = data['payment_method']?.toString() ?? '';
        if (paymentRaw.isNotEmpty) {
          final match = _paymentMethods.firstWhere(
            (m) => paymentRaw.toLowerCase().contains(m.toLowerCase()),
            orElse: () => 'Cash',
          );
          _selectedPaymentMethod = match;
        }
      });

      if (mounted) {
        final itemCount =
            (_scannedReceiptData?['items'] as List?)?.length ?? 0;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Struk terbaca! ${_merchantName ?? "Toko"} · $itemCount item',
            ),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ Gagal scan: ${e.toString().replaceAll("Exception: ", "")}',
            ),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialItem != null) {
      _titleController.text = widget.initialItem!.title;
      _amountController.text = formatCurrencyWithDots(
          widget.initialItem!.numericAmount.toStringAsFixed(0));
      _isExpense = widget.initialItem!.isExpense;
      _selectedIcon = widget.initialItem!.icon;
      _selectedIconColor = widget.initialItem!.iconColor;
      _descriptionController.text = widget.initialItem!.description;
      _selectedPaymentMethod = widget.initialItem!.paymentMethod;
      if (widget.initialItem!.imagePath != null && widget.initialItem!.imagePath!.isNotEmpty) {
        _existingImagePath = widget.initialItem!.imagePath;
        if (!_existingImagePath!.startsWith('http')) {
          _selectedImage = File(_existingImagePath!);
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[month - 1];
  }

  // Daftar kategori yang bisa dipilih
  final List<Map<String, dynamic>> _categories = [
    {
      'icon': Icons.restaurant,
      'color': const Color(0xFFE74C3C),
      'label': 'Makanan',
    },
    {'icon': Icons.bolt, 'color': const Color(0xFFF1C40F), 'label': 'Listrik'},
    {
      'icon': Icons.water_drop,
      'color': const Color(0xFF3498DB),
      'label': 'Air',
    },
    {
      'icon': Icons.arrow_downward,
      'color': const Color(0xFF2ECC71),
      'label': 'Gaji',
    },
    {
      'icon': Icons.shopping_bag,
      'color': const Color(0xFF9B59B6),
      'label': 'Belanja',
    },
    {
      'icon': Icons.directions_car,
      'color': const Color(0xFFE67E22),
      'label': 'Transport',
    },
    {
      'icon': Icons.phone_android,
      'color': const Color(0xFF1ABC9C),
      'label': 'Pulsa HP',
    },
  ];

  List<Map<String, dynamic>> get _filteredCategories {
    return _categories.where((cat) {
      if (_isExpense) {
        // Pengeluaran: menampilkan semua kecuali Gaji (Makanan, Listrik, Air, Belanja, Transport, Pulsa HP)
        return cat['label'] != 'Gaji';
      } else {
        // Pemasukan: menampilkan gaji saja
        return cat['label'] == 'Gaji';
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Membaca inset keyboard agar Bottom Sheet naik ke atas keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color modalBgColor = isDarkMode
        ? const Color(0xFF13223C)
        : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    final Color inputFillColor = isDarkMode
        ? const Color(0xFF1C2D4A)
        : Colors.grey.shade50;
    final Color captionColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.black54;
    final Color borderColor = isDarkMode
        ? const Color(0xFF243B62)
        : Colors.grey.shade200;
    final Color dividerColor = isDarkMode
        ? const Color(0xFF243B62)
        : Colors.grey.shade300;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: modalBgColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle garis dekoratif di atas BottomSheet
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                widget.initialItem != null
                    ? 'Edit Transaksi'
                    : 'Tambah Transaksi Baru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 20),

              // Segmented Button Custom (Pemasukan / Pengeluaran)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isExpense = true;
                          _selectedIcon = Icons.restaurant;
                          _selectedIconColor = const Color(0xFFE74C3C);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isExpense
                              ? const Color(0xFFE74C3C).withAlpha(20)
                              : inputFillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isExpense
                                ? const Color(0xFFE74C3C)
                                : borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_upward,
                              color: _isExpense
                                  ? const Color(0xFFE74C3C)
                                  : (isDarkMode
                                        ? Colors.grey.shade500
                                        : Colors.grey),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pengeluaran',
                              style: TextStyle(
                                color: _isExpense
                                    ? const Color(0xFFE74C3C)
                                    : (isDarkMode
                                          ? Colors.grey.shade500
                                          : Colors.grey),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isExpense = false;
                          _selectedIcon = Icons.arrow_downward;
                          _selectedIconColor = const Color(0xFF2ECC71);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isExpense
                              ? const Color(0xFF2ECC71).withAlpha(20)
                              : inputFillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !_isExpense
                                ? const Color(0xFF2ECC71)
                                : borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_downward,
                              color: !_isExpense
                                  ? const Color(0xFF2ECC71)
                                  : (isDarkMode
                                        ? Colors.grey.shade500
                                        : Colors.grey),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pemasukan',
                              style: TextStyle(
                                color: !_isExpense
                                    ? const Color(0xFF2ECC71)
                                    : (isDarkMode
                                          ? Colors.grey.shade500
                                          : Colors.grey),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Input Nama Transaksi
              Text(
                'NAMA TRANSAKSI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama transaksi tidak boleh kosong';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Misal: Beli Kopi, Gaji Bulanan',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  filled: true,
                  fillColor: inputFillColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode
                          ? const Color(0xFF3498DB)
                          : const Color(0xFF03254C),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Input Nominal
              Text(
                'NOMINAL (RP)',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  CurrencyInputFormatter(),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }
                  if (double.tryParse(
                        value.replaceAll(RegExp(r'[^0-9]'), ''),
                      ) ==
                      null) {
                    return 'Masukkan angka yang valid';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  prefixText: 'Rp. ',
                  prefixStyle: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  hintText: '200.000',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  filled: true,
                  fillColor: inputFillColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode
                          ? const Color(0xFF3498DB)
                          : const Color(0xFF03254C),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Input Deskripsi
              Text(
                'DESKRIPSI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: 'Masukkan deskripsi tambahan (opsional)',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  filled: true,
                  fillColor: inputFillColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode
                          ? const Color(0xFF3498DB)
                          : const Color(0xFF03254C),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Input Bukti Foto / Struk Transaksi (Opsional)
              Text(
                'BUKTI STRUK / TRANSAKSI (OPSIONAL)',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              if (_selectedImage != null || (_existingImagePath != null && _existingImagePath!.isNotEmpty))
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _selectedImage != null
                          ? Image.file(
                              _selectedImage!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              _existingImagePath!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedImage = null;
                            _existingImagePath = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library, size: 18),
                        label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt, size: 18),
                        label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),

              // Input Metode Pembayaran
              Text(
                'METODE PEMBAYARAN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                dropdownColor: isDarkMode
                    ? const Color(0xFF1B2A47)
                    : Colors.white,
                initialValue: _selectedPaymentMethod,
                items: _paymentMethods.map((method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(
                      method,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedPaymentMethod = val;
                    });
                  }
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: inputFillColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode
                          ? const Color(0xFF3498DB)
                          : const Color(0xFF03254C),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Pilihan Kategori / Ikon
              Text(
                'PILIH KATEGORI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: captionColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 70,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filteredCategories.length,
                  itemBuilder: (context, index) {
                    final cat = _filteredCategories[index];
                    final isSelected = _selectedIcon == cat['icon'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIcon = cat['icon'];
                          _selectedIconColor = cat['color'];
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 16),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? cat['color']
                                    : cat['color'].withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? cat['color']
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                cat['icon'],
                                color: isSelected ? Colors.white : cat['color'],
                                size: 20,
                                // size: 20
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cat['label'],
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? cat['color']
                                    : (isDarkMode
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // ── TOMBOL SCAN STRUK AI ─────────────────────────────────
              GestureDetector(
                onTap: _isScanning ? null : _scanReceiptAndFill,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    gradient: _isScanning
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                          ),
                    color: _isScanning
                        ? const Color(0xFF334155)
                        : null,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _isScanning
                        ? []
                        : [
                            BoxShadow(
                              color: const Color(0xFF7C3AED).withAlpha(80),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isScanning)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        const Icon(
                          Icons.document_scanner_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      const SizedBox(width: 10),
                      Text(
                        _isScanning
                            ? 'AI sedang membaca struk...'
                            : '🧾 Scan Struk dengan AI',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Badge hasil scan
              if (_scannedReceiptData != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981).withAlpha(80),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF10B981),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '✅ ${_merchantName ?? "Toko"} · '
                          '${(_scannedReceiptData!["items"] as List?)?.length ?? 0} item · '
                          '${_receiptConfidence ?? "HIGH"}',
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() {
                          _scannedReceiptData = null;
                          _receiptScanSource = null;
                          _receiptConfidence = null;
                          _merchantName = null;
                          _selectedImage = null;
                        }),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF10B981),
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final rawAmount = _amountController.text.replaceAll(
                        RegExp(r'[^0-9]'),
                        '',
                      );
                      final parsed = double.tryParse(rawAmount) ?? 0.0;

                      // Format rupiah dengan tanda titik ribuan
                      final formattedAmount =
                          '${_isExpense ? "-" : "+"}Rp. ${parsed.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

                      // Format waktu jam
                      final now = DateTime.now();
                      final hour = now.hour.toString().padLeft(2, '0');
                      final minute = now.minute.toString().padLeft(2, '0');
                      final timeStr = '$hour.$minute';

                      final newItem = TransactionItem(
                        id: widget.initialItem?.id, // Pertahankan ID database jika mode edit
                        icon: _selectedIcon,
                        iconColor: _selectedIconColor,
                        bgColor: _selectedIconColor.withAlpha(20),
                        title: _titleController.text,
                        time: timeStr,
                        amount: formattedAmount,
                        isExpense: _isExpense,
                        dateGroup:
                            widget.initialItem?.dateGroup ??
                            'Hari Ini', // Tetap pertahankan grup tanggal jika edit
                        numericAmount: parsed, // Pasangkan nominal numerik!
                        description: _descriptionController.text.trim().isEmpty
                            ? 'Tidak ada deskripsi'
                            : _descriptionController.text.trim(),
                        paymentMethod: _selectedPaymentMethod,
                        date:
                            widget.initialItem?.date ??
                            '${now.day} ${_getMonthName(now.month)} ${now.year}',
                        imagePath: _selectedImage?.path ?? _existingImagePath,
                        // Receipt scan fields
                        merchantName: _merchantName,
                        receiptJson: _scannedReceiptData != null
                            ? jsonEncode(_scannedReceiptData)
                            : null,
                        receiptScanSource: _receiptScanSource,
                        receiptConfidence: _receiptConfidence,
                      );

                      widget.onSave(newItem);
                      Navigator.pop(context); // Tutup form modal
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE25822), // Orange aksen
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Pemilih Sumber Foto Struk (Kamera / Galeri)
// ══════════════════════════════════════════════════════════════════

class _ReceiptSourcePicker extends StatelessWidget {
  const _ReceiptSourcePicker();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Text(
            'Scan Struk dari mana?',
            style: TextStyle(
              color: Color(0xFFF1F5F9),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _SourceButton(
                  icon: Icons.camera_alt_rounded,
                  label: 'Kamera',
                  color: const Color(0xFF7C3AED),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SourceButton(
                  icon: Icons.photo_library_rounded,
                  label: 'Galeri',
                  color: const Color(0xFF0EA5E9),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
