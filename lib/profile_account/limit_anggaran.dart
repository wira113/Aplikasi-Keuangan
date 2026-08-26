// lib/profile_account/limit_anggaran.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../responsive_helper.dart';
import '../services/api_service.dart';

// ============================================================
//  HELPER: Format angka ke format Rupiah lokal (manual)
// ============================================================
String formatRupiah(double value) {
  if (value == 0) return 'Rp 0';
  final parts = value.toStringAsFixed(0).split('');
  final buffer = StringBuffer();
  int count = 0;
  for (int i = parts.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) buffer.write('.');
    buffer.write(parts[i]);
    count++;
  }
  return 'Rp ${buffer.toString().split('').reversed.join()}';
}

// ============================================================
//  MODEL: Kategori Limit Anggaran
// ============================================================
class BudgetCategory {
  final String key; // Kunci untuk SharedPreferences
  final String name;
  final IconData icon;
  final Color color;

  const BudgetCategory({
    required this.key,
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<BudgetCategory> budgetCategories = [
  BudgetCategory(
    key: 'limit_makanan',
    name: 'Makanan & Minum',
    icon: Icons.restaurant,
    color: Color(0xFFE74C3C),
  ),
  BudgetCategory(
    key: 'limit_transportasi',
    name: 'Transportasi',
    icon: Icons.directions_car,
    color: Color(0xFF3498DB),
  ),
  BudgetCategory(
    key: 'limit_belanja',
    name: 'Belanja',
    icon: Icons.shopping_bag,
    color: Color(0xFF9B59B6),
  ),
  BudgetCategory(
    key: 'limit_tagihan',
    name: 'Tagihan & Utilitas',
    icon: Icons.receipt_long,
    color: Color(0xFFF39C12),
  ),
  BudgetCategory(
    key: 'limit_hiburan',
    name: 'Hiburan',
    icon: Icons.sports_esports,
    color: Color(0xFF1ABC9C),
  ),
  BudgetCategory(
    key: 'limit_kesehatan',
    name: 'Kesehatan',
    icon: Icons.health_and_safety,
    color: Color(0xFF2ECC71),
  ),
];

// ============================================================
//  HALAMAN UTAMA: Limit Anggaran
// ============================================================
class LimitAnggaranPage extends StatefulWidget {
  const LimitAnggaranPage({super.key});

  @override
  State<LimitAnggaranPage> createState() => _LimitAnggaranPageState();
}

class _LimitAnggaranPageState extends State<LimitAnggaranPage>
    with SingleTickerProviderStateMixin {
  // === Data Pemasukan & Limit Global ===
  double _pemasukan = 0;
  double _limitGlobal = 0; // 0 = belum diset
  double _limitGlobalPersen = 50; // Default 50%

  // === Data Limit & Pengeluaran Riil Per Kategori ===
  // key = BudgetCategory.key, value = nominal limit
  Map<String, double> _categoryLimits = {};
  Map<String, double> _categorySpent = {};
  double _totalExpenseThisMonth = 0;

  // === State UI ===
  bool _isLoading = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _getCategoryKeyForTransaction(String categoryName, String title) {
    final combined = '${categoryName.toLowerCase()} ${title.toLowerCase()}';
    if (combined.contains('makan') || combined.contains('minum') || combined.contains('resto') || 
        combined.contains('cafe') || combined.contains('kopi') || combined.contains('food') || combined.contains('kuliner')) {
      return 'limit_makanan';
    }
    if (combined.contains('transpor') || combined.contains('bensin') || combined.contains('ojol') || 
        combined.contains('gojek') || combined.contains('grab') || combined.contains('parkir') || combined.contains('tol') || combined.contains('kendaraan')) {
      return 'limit_transportasi';
    }
    if (combined.contains('belanja') || combined.contains('shopping') || combined.contains('baju') || 
        combined.contains('pasar') || combined.contains('mall') || combined.contains('toko') || combined.contains('shopee') || combined.contains('tokopedia') || combined.contains('po') || combined.contains('pre order')) {
      return 'limit_belanja';
    }
    if (combined.contains('tagihan') || combined.contains('listrik') || combined.contains('air') || 
        combined.contains('pdam') || combined.contains('wifi') || combined.contains('pulsa') || combined.contains('internet') || combined.contains('pln') || combined.contains('bpjs') || combined.contains('sewa') || combined.contains('kos')) {
      return 'limit_tagihan';
    }
    if (combined.contains('hiburan') || combined.contains('nonton') || combined.contains('bioskop') || 
        combined.contains('game') || combined.contains('streaming') || combined.contains('netflix') || combined.contains('spotify') || combined.contains('wisata') || combined.contains('liburan')) {
      return 'limit_hiburan';
    }
    if (combined.contains('kesehatan') || combined.contains('obat') || combined.contains('dokter') || 
        combined.contains('apotek') || combined.contains('klinik') || combined.contains('rs') || combined.contains('rumah sakit') || combined.contains('medis')) {
      return 'limit_kesehatan';
    }
    return 'limit_belanja';
  }

  // ─── Load data dari SharedPreferences & Transaksi Riil ─────
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, double> loadedLimits = {};
    for (final cat in budgetCategories) {
      loadedLimits[cat.key] = prefs.getDouble(cat.key) ?? 0;
    }

    final Map<String, double> spentMap = {};
    for (final cat in budgetCategories) {
      spentMap[cat.key] = 0.0;
    }
    double totalExpMonth = 0.0;

    final decoded = await ApiService.getLocalTransactions();
    if (decoded != null) {
      final now = DateTime.now();
      const monthNames = [
        '', 'januari', 'februari', 'maret', 'april', 'mei', 'juni',
        'juli', 'agustus', 'september', 'oktober', 'november', 'desember'
      ];
      final currentMonthStr = monthNames[now.month];
      final currentYearStr = now.year.toString();
      final isoFormatMonth = '-${now.month.toString().padLeft(2, '0')}-';

      for (final tx in decoded) {
        final isExpense = tx['isExpense'] == true || tx['type'] == 'expense';
        if (!isExpense) continue;

        final dateStr = (tx['date'] ?? '').toString().toLowerCase();
        final groupStr = (tx['dateGroup'] ?? '').toString().toLowerCase();

        bool isCurrentMonth = groupStr.contains('hari ini') || groupStr.contains('kemarin');
        if (!isCurrentMonth) {
          isCurrentMonth = (dateStr.contains(currentMonthStr) && dateStr.contains(currentYearStr)) ||
                           (groupStr.contains(currentMonthStr) && groupStr.contains(currentYearStr)) ||
                           (dateStr.contains(isoFormatMonth) && dateStr.contains(currentYearStr));
        }

        if (isCurrentMonth) {
          final double amount = (tx['numericAmount'] as num?)?.toDouble() ??
              (tx['amount'] as num?)?.toDouble() ??
              0.0;
          totalExpMonth += amount;

          final String catName = (tx['category'] ?? tx['title'] ?? '').toString();
          final String title = (tx['title'] ?? '').toString();
          final String key = _getCategoryKeyForTransaction(catName, title);
          spentMap[key] = (spentMap[key] ?? 0.0) + amount;
        }
      }
    }

    setState(() {
      _pemasukan = prefs.getDouble('budget_pemasukan') ?? 0;
      _limitGlobal = prefs.getDouble('budget_limit') ?? prefs.getDouble('budget_limit_global') ?? 0;
      _limitGlobalPersen = _pemasukan > 0 && _limitGlobal > 0
          ? (_limitGlobal / _pemasukan * 100).clamp(0, 100)
          : 50;
      _categoryLimits = loadedLimits;
      _categorySpent = spentMap;
      _totalExpenseThisMonth = totalExpMonth;
      _isLoading = false;
    });
    _animController.forward();
  }

  // ─── Simpan limit (pemasukan dikelola oleh transaksi.dart) ──
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    // Catatan: 'budget_pemasukan' TIDAK disimpan di sini
    // karena sudah otomatis dihitung & disimpan oleh transaksi.dart
    await prefs.setDouble('budget_limit_global', _limitGlobal);
    await prefs.setDouble('budget_limit', _limitGlobal);
    for (final cat in budgetCategories) {
      await prefs.setDouble(cat.key, _categoryLimits[cat.key] ?? 0);
    }
  }



  // ─── Dialog Edit Limit Global ───────────────────────────────
  void _showEditLimitGlobal() {
    if (_pemasukan <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap atur total pemasukan terlebih dahulu.'),
          backgroundColor: Color(0xFFE74C3C),
        ),
      );
      return;
    }

    final bool isDark = isDarkModeNotifier.value;
    double tempPersen = _limitGlobalPersen.clamp(10.0, 100.0);
    final nominalController = TextEditingController(
        text: _limitGlobal > 0 ? _limitGlobal.toInt().toString() : '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF13223C) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Atur Limit Anggaran Total',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF03254C),
              fontSize: 16,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info pemasukan
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71).withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet,
                          color: Color(0xFF2ECC71), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Pemasukan: ${formatRupiah(_pemasukan)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF27AE60),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Slider persen
                Text(
                  'Geser slider untuk mengatur persentase:',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white54 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: tempPersen,
                        min: 10,
                        max: 100,
                        divisions: 18,
                        activeColor: _getSliderColor(tempPersen),
                        inactiveColor: isDark
                            ? const Color(0xFF1F355A)
                            : Colors.grey.shade200,
                        onChanged: (val) {
                          setDialogState(() {
                            tempPersen = val;
                            final nomVal = (_pemasukan * val / 100).toInt();
                            nominalController.text = nomVal.toString();
                          });
                        },
                      ),
                    ),
                    Container(
                      width: 52,
                      alignment: Alignment.center,
                      child: Text(
                        '${tempPersen.toInt()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _getSliderColor(tempPersen),
                        ),
                      ),
                    ),
                  ],
                ),

                // Tampilan nominal hasil slider
                Center(
                  child: Text(
                    formatRupiah(_pemasukan * tempPersen / 100),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _getSliderColor(tempPersen),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    '${tempPersen.toInt()}% dari pemasukan',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white38 : Colors.grey.shade500,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Atau isi nominal langsung
                Text(
                  'Atau ketik nominal langsung:',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white54 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val) ?? 0;
                    if (parsed > 0 && _pemasukan > 0) {
                      setDialogState(() {
                        tempPersen = (parsed / _pemasukan * 100).clamp(10, 100);
                      });
                    }
                  },
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                    filled: true,
                    fillColor:
                        isDark ? const Color(0xFF0B1528) : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF3498DB), width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  Text('Batal', style: TextStyle(color: Colors.grey.shade500)),
            ),
            ElevatedButton(
              onPressed: () {
                final nominalInput =
                    double.tryParse(nominalController.text) ?? 0;
                final finalNominal = nominalInput > 0
                    ? nominalInput.clamp(0, _pemasukan).toDouble()
                    : (_pemasukan * tempPersen / 100);
                final finalPersen =
                    (finalNominal / _pemasukan * 100).clamp(10.0, 100.0).toDouble();

                setState(() {
                  _limitGlobal = finalNominal;
                  _limitGlobalPersen = finalPersen;
                });
                _saveData();
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF03254C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child:
                  const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Dialog Edit Limit Kategori ─────────────────────────────
  void _showEditCategoryLimit(BudgetCategory cat) {
    final bool isDark = isDarkModeNotifier.value;
    final current = _categoryLimits[cat.key] ?? 0;
    double tempPersen = _pemasukan > 0 && current > 0
        ? (current / _pemasukan * 100).clamp(0, 100)
        : 20;
    final nomController =
        TextEditingController(text: current > 0 ? current.toInt().toString() : '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF13223C) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cat.color.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(cat.icon, color: cat.color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cat.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF03254C),
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_pemasukan > 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: tempPersen,
                          min: 0,
                          max: 100,
                          divisions: 20,
                          activeColor: cat.color,
                          inactiveColor: isDark
                              ? const Color(0xFF1F355A)
                              : Colors.grey.shade200,
                          onChanged: (val) {
                            setDialogState(() {
                              tempPersen = val;
                              final nom = (_pemasukan * val / 100).toInt();
                              nomController.text = nom.toString();
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: 46,
                        child: Text(
                          '${tempPersen.toInt()}%',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: cat.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      formatRupiah(_pemasukan * tempPersen / 100),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: cat.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: nomController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val) ?? 0;
                    if (parsed > 0 && _pemasukan > 0) {
                      setDialogState(() {
                        tempPersen = (parsed / _pemasukan * 100).clamp(0, 100);
                      });
                    }
                  },
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    labelText: 'Nominal limit',
                    prefixStyle: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                    filled: true,
                    fillColor:
                        isDark ? const Color(0xFF0B1528) : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cat.color, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Batal',
                  style: TextStyle(color: Colors.grey.shade500)),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(nomController.text) ?? 0;
                setState(() {
                  _categoryLimits[cat.key] = val;
                });
                _saveData();
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cat.color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child:
                  const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helper: Warna slider berdasarkan nilai persen ──────────
  Color _getSliderColor(double persen) {
    if (persen <= 40) return const Color(0xFF2ECC71);
    if (persen <= 70) return const Color(0xFFF39C12);
    return const Color(0xFFE74C3C);
  }


  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final bool isDark = isDarkModeNotifier.value;
    final Color bg = isDark ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color header = isDark ? const Color(0xFF061A33) : const Color(0xFF03254C);
    final Color card = isDark ? const Color(0xFF13223C) : Colors.white;
    final Color divider = isDark ? const Color(0xFF1F355A) : const Color(0xFFF0F2F5);
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF03254C);
    final Color textSub = isDark ? Colors.white54 : Colors.grey.shade500;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: header,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: Text(
          'Limit Anggaran',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveHelper.scaledFont(context, 18),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveHelper.centered(
            context: context,
            withPadding: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.horizontalPadding(context),
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ═══ CARD: Total Pemasukan (Read-Only dari Transaksi) ══
                  _buildSectionLabel('TOTAL PEMASUKAN BULANAN', textSub),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF2ECC71).withAlpha(200),
                          const Color(0xFF27AE60),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2ECC71).withAlpha(60),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet,
                            color: Colors.white, size: 32),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Pemasukan dari Transaksi',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _pemasukan > 0
                                    ? formatRupiah(_pemasukan)
                                    : 'Belum ada data pemasukan',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Dihitung otomatis dari semua transaksi pemasukan',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Ikon info (read-only)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.sync,
                              color: Colors.white, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),


                  // ═══ CARD: Limit Global ══════════════════════════
                  _buildSectionLabel('LIMIT ANGGARAN TOTAL', textSub),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 20 : 8),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _limitGlobal > 0
                                        ? formatRupiah(_limitGlobal)
                                        : 'Belum diatur',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: _limitGlobal > 0
                                          ? (_totalExpenseThisMonth > _limitGlobal
                                              ? const Color(0xFFE74C3C)
                                              : (_limitGlobal > 0 && (_totalExpenseThisMonth / _limitGlobal) >= 0.8
                                                  ? const Color(0xFFE67E22)
                                                  : const Color(0xFF3498DB)))
                                          : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _limitGlobal > 0
                                        ? 'Terpakai: ${formatRupiah(_totalExpenseThisMonth)} (${((_totalExpenseThisMonth / _limitGlobal) * 100).toStringAsFixed(0)}%)'
                                        : 'Tap tombol Ubah untuk mengatur batas pengeluaran',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textSub,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: _showEditLimitGlobal,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF03254C).withAlpha(isDark ? 60 : 15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF03254C).withAlpha(100),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.tune,
                                        color: isDark
                                            ? const Color(0xFF3498DB)
                                            : const Color(0xFF03254C),
                                        size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Ubah',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? const Color(0xFF3498DB)
                                            : const Color(0xFF03254C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_limitGlobal > 0) ...[
                          const SizedBox(height: 16),
                          // Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_totalExpenseThisMonth / _limitGlobal).clamp(0.0, 1.0),
                              minHeight: 10,
                              backgroundColor: isDark
                                  ? const Color(0xFF1F355A)
                                  : Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _totalExpenseThisMonth > _limitGlobal
                                    ? const Color(0xFFE74C3C)
                                    : ((_totalExpenseThisMonth / _limitGlobal) >= 0.8
                                        ? const Color(0xFFE67E22)
                                        : const Color(0xFF3498DB)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Breakdown nominal & sisa
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatChip(
                                  label: 'Terpakai',
                                  value: formatRupiah(_totalExpenseThisMonth),
                                  persen: '${((_totalExpenseThisMonth / _limitGlobal) * 100).toStringAsFixed(0)}%',
                                  color: _totalExpenseThisMonth > _limitGlobal
                                      ? const Color(0xFFE74C3C)
                                      : const Color(0xFF3498DB),
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStatChip(
                                  label: _totalExpenseThisMonth > _limitGlobal ? 'Over Limit' : 'Sisa Kuota',
                                  value: _totalExpenseThisMonth > _limitGlobal
                                      ? formatRupiah(_totalExpenseThisMonth - _limitGlobal)
                                      : formatRupiah(_limitGlobal - _totalExpenseThisMonth),
                                  persen: _totalExpenseThisMonth > _limitGlobal
                                      ? 'Defisit'
                                      : '${((1 - (_totalExpenseThisMonth / _limitGlobal)) * 100).clamp(0, 100).toStringAsFixed(0)}%',
                                  color: _totalExpenseThisMonth > _limitGlobal
                                      ? const Color(0xFFE74C3C)
                                      : const Color(0xFF2ECC71),
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ═══ SECTION: Limit Per Kategori ════════════════
                  _buildSectionLabel('LIMIT PER KATEGORI', textSub),
                  const SizedBox(height: 4),
                  Text(
                    'Pantau pengeluaran riil dan atur batas untuk setiap kategori.',
                    style: TextStyle(fontSize: 12, color: textSub),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 20 : 8),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: List.generate(budgetCategories.length, (i) {
                        final cat = budgetCategories[i];
                        final limit = _categoryLimits[cat.key] ?? 0;
                        final spent = _categorySpent[cat.key] ?? 0;
                        final bool hasLimit = limit > 0;
                        final double ratio = hasLimit ? (spent / limit) : 0.0;
                        final bool isOver = hasLimit && spent > limit;
                        final bool isWarning = hasLimit && ratio >= 0.8 && !isOver;
                        final isLast = i == budgetCategories.length - 1;

                        Color statusColor = cat.color;
                        String statusBadge = 'Belum Diatur';
                        if (hasLimit) {
                          if (isOver) {
                            statusColor = const Color(0xFFE74C3C);
                            statusBadge = 'Over Budget';
                          } else if (isWarning) {
                            statusColor = const Color(0xFFE67E22);
                            statusBadge = 'Waspada 80%+';
                          } else {
                            statusColor = const Color(0xFF2ECC71);
                            statusBadge = 'Aman';
                          }
                        }

                        return Column(
                          children: [
                            InkWell(
                              onTap: () => _showEditCategoryLimit(cat),
                              borderRadius: BorderRadius.vertical(
                                top: i == 0
                                    ? const Radius.circular(16)
                                    : Radius.zero,
                                bottom: isLast
                                    ? const Radius.circular(16)
                                    : Radius.zero,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: cat.color.withAlpha(30),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(cat.icon,
                                              color: cat.color, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    cat.name,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: statusColor.withAlpha(isDark ? 40 : 25),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      statusBadge,
                                                      style: TextStyle(
                                                        fontSize: 9.5,
                                                        fontWeight: FontWeight.bold,
                                                        color: statusColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),
                                              if (hasLimit) ...[
                                                Text(
                                                  'Terpakai: ${formatRupiah(spent)} / ${formatRupiah(limit)} (${(ratio * 100).toStringAsFixed(0)}%)',
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: statusColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ] else ...[
                                                Text(
                                                  'Terpakai bulan ini: ${formatRupiah(spent)} • Tap untuk atur limit',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: textSub,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.chevron_right,
                                            color: Colors.grey.shade400, size: 20),
                                      ],
                                    ),
                                    if (hasLimit) ...[
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: ratio.clamp(0.0, 1.0),
                                          minHeight: 6,
                                          backgroundColor: isDark
                                              ? const Color(0xFF1F355A)
                                              : Colors.grey.shade200,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                              statusColor),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            isOver
                                                ? 'Melebihi budget sebesar ${formatRupiah(spent - limit)}'
                                                : 'Sisa kuota: ${formatRupiah(limit - spent)}',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: isOver ? FontWeight.bold : FontWeight.normal,
                                              color: isOver ? const Color(0xFFE74C3C) : textSub,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              Divider(
                                  height: 1, color: divider, indent: 68),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Helper Widgets ─────────────────────────────────────────
  Widget _buildSectionLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: color,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required String value,
    required String persen,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 30 : 15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  color: color,
                  fontWeight: FontWeight.bold)),
          Text(persen,
              style: TextStyle(
                  fontSize: 11,
                  color: color.withAlpha(180))),
        ],
      ),
    );
  }
}
