import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

// ══════════════════════════════════════════════════════════════════
// MODEL
// ══════════════════════════════════════════════════════════════════

class ReceiptItem {
  TextEditingController nameCtrl;
  TextEditingController qtyCtrl;
  TextEditingController unitPriceCtrl;
  double totalPrice;
  String confidence; // HIGH | MEDIUM | LOW

  ReceiptItem({
    required String name,
    required int qty,
    required double unitPrice,
    required this.totalPrice,
    required this.confidence,
  })  : nameCtrl = TextEditingController(text: name),
        qtyCtrl = TextEditingController(text: qty.toString()),
        unitPriceCtrl = TextEditingController(text: unitPrice.toStringAsFixed(0));

  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
    unitPriceCtrl.dispose();
  }
}

// ══════════════════════════════════════════════════════════════════
// DESIGN TOKENS
// ══════════════════════════════════════════════════════════════════

const _kBg = Color(0xFF0F172A);
const _kCard = Color(0xFF1E293B);
const _kBorder = Color(0xFF334155);
const _kPrimary = Color(0xFF7C3AED);
const _kPrimaryLight = Color(0xFF8B5CF6);
const _kAccent = Color(0xFFF59E0B);
const _kGreen = Color(0xFF10B981);
const _kYellow = Color(0xFFF59E0B);
const _kRed = Color(0xFFEF4444);
const _kTextPrimary = Color(0xFFF1F5F9);
const _kTextSecondary = Color(0xFF94A3B8);

// ══════════════════════════════════════════════════════════════════
// PAGE
// ══════════════════════════════════════════════════════════════════

class ScanStrukPage extends StatefulWidget {
  const ScanStrukPage({super.key});

  @override
  State<ScanStrukPage> createState() => _ScanStrukPageState();
}

enum _PageState { idle, loading, success, error }

class _ScanStrukPageState extends State<ScanStrukPage>
    with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────
  _PageState _state = _PageState.idle;
  File? _imageFile;
  String _errorMessage = '';
  bool _isSaving = false;

  // ── Loading animation ──────────────────────────────────
  int _loadingStep = 0;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  // ── Editable fields (result) ───────────────────────────
  final TextEditingController _storeCtrl = TextEditingController();
  final TextEditingController _paymentCtrl = TextEditingController();
  String _transactionDate = '';
  List<ReceiptItem> _items = [];
  double _subtotal = 0;
  double _tax = 0;
  double _discount = 0;
  double _totalAmount = 0;
  double _amountPaid = 0;
  double _changeAmount = 0;
  bool _mathValid = true;
  String _confidence = 'MEDIUM';
  String _notes = '';

  // ── Misc ───────────────────────────────────────────────
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _storeCtrl.dispose();
    _paymentCtrl.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  // ══════════════════════════════════════════════════════
  // IMAGE PICKING
  // ══════════════════════════════════════════════════════

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
      );
      if (picked == null) return;
      setState(() {
        _imageFile = File(picked.path);
        _state = _PageState.idle;
        _errorMessage = '';
      });
    } catch (e) {
      _showSnack(
          'Gagal membuka ${source == ImageSource.camera ? "kamera" : "galeri"}: $e');
    }
  }

  // ══════════════════════════════════════════════════════
  // ANALYZE
  // ══════════════════════════════════════════════════════

  Future<void> _analyze() async {
    if (_imageFile == null) return;

    // Cek kuota sebelum mulai request
    final int currentQuota = await ApiService.getAIQuota();
    if (currentQuota <= 0) {
      if (mounted) _showQuotaExceededModal(context);
      return;
    }

    setState(() {
      _state = _PageState.loading;
      _loadingStep = 0;
    });

    _animateLoadingSteps();

    try {
      final Uint8List bytes = await _imageFile!.readAsBytes();
      final String base64Image = base64Encode(bytes);

      final Map<String, dynamic> result =
          await ApiService.scanReceipt(base64Image);

      _parseResult(result);
      if (mounted) setState(() => _state = _PageState.success);
    } on Exception catch (e) {
      final errStr = e.toString().replaceAll('Exception: ', '');
      if (mounted) {
        if (errStr.contains('429') || errStr.toLowerCase().contains('kuota') || errStr.toLowerCase().contains('limit')) {
          setState(() => _state = _PageState.idle);
          _showQuotaExceededModal(context);
        } else {
          setState(() {
            _state = _PageState.error;
            _errorMessage = errStr;
          });
        }
      }
    }
  }

  void _showQuotaExceededModal(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final String userRole = prefs.getString('user_role') ?? 'free';
    final bool isPremium = userRole == 'premium' || userRole == 'admin';

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1C40F).withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPremium ? Icons.info_outline_rounded : Icons.workspace_premium_rounded,
                color: const Color(0xFFF1C40F),
                size: 44,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isPremium ? 'Batas Harian Tercapai (0%)' : 'Kuota Free Harian Habis (0%)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF03254C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isPremium
                  ? 'Anda telah mencapai batas wajar scan struk harian Premium. Kuota akan direset kembali besok pukul 00:00.'
                  : 'Pengguna Free mendapatkan kuota scan terbatas per hari. Upgrade ke Premium untuk kapasitas scan hingga 10x per hari & AI lebih leluasa!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPremium ? const Color(0xFF03254C) : const Color(0xFFF39C12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: Text(
                  isPremium ? 'Tutup' : 'Tingkatkan ke Premium ⭐',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _animateLoadingSteps() async {
    for (int i = 0; i < 3; i++) {
      if (!mounted) return;
      setState(() => _loadingStep = i);
      await Future.delayed(const Duration(milliseconds: 1200));
    }
  }

  void _parseResult(Map<String, dynamic> d) {
    _storeCtrl.text = d['store_name']?.toString() ?? '';
    _transactionDate = d['transaction_date']?.toString() ?? '';
    _paymentCtrl.text = d['payment_method']?.toString() ?? '';
    _subtotal = _toDouble(d['subtotal']);
    _tax = _toDouble(d['tax']);
    _discount = _toDouble(d['discount']);
    _totalAmount = _toDouble(d['total_amount']);
    _amountPaid = _toDouble(d['amount_paid']);
    _changeAmount = _toDouble(d['change_amount']);
    _mathValid = d['math_validation_passed'] == true;
    _notes = d['notes']?.toString() ?? '';

    final rawConf = d['overall_confidence'];
    if (rawConf is num) {
      if (rawConf >= 0.9) {
        _confidence = 'HIGH';
      } else if (rawConf >= 0.7) {
        _confidence = 'MEDIUM';
      } else {
        _confidence = 'LOW';
      }
    } else {
      _confidence = 'HIGH';
    }

    for (final item in _items) {
      item.dispose();
    }
    _items = [];
    final rawItems = d['items'] as List<dynamic>? ?? [];
    for (final raw in rawItems) {
      final m = raw as Map<String, dynamic>;
      _items.add(ReceiptItem(
        name: m['item_name']?.toString() ?? m['name']?.toString() ?? '',
        qty: (m['qty'] as num?)?.toInt() ?? 1,
        unitPrice: _toDouble(m['unit_price']),
        totalPrice: _toDouble(m['total_price']),
        confidence: _parseItemConf(m['confidence']),
      ));
    }
  }

  String _parseItemConf(dynamic raw) {
    if (raw == null) return 'HIGH';
    if (raw is String) return raw.toUpperCase();
    if (raw is num) {
      if (raw >= 0.9) return 'HIGH';
      if (raw >= 0.7) return 'MEDIUM';
      return 'LOW';
    }
    return 'HIGH';
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  // ══════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: _kTextPrimary)),
        backgroundColor: _kCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatRupiah(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(s[i]);
      count++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  Color _confColor(String c) {
    switch (c) {
      case 'HIGH':
        return _kGreen;
      case 'MEDIUM':
        return _kYellow;
      default:
        return _kRed;
    }
  }

  String _confLabel(String c) {
    switch (c) {
      case 'HIGH':
        return '✅ Akurasi Tinggi';
      case 'MEDIUM':
        return '⚠️ Akurasi Sedang';
      default:
        return '❌ Akurasi Rendah';
    }
  }

  // ══════════════════════════════════════════════════════
  // WEBP COMPRESS
  // ══════════════════════════════════════════════════════
  Future<File?> _compressToWebP(File source) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = '${dir.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.webp';
      final result = await FlutterImageCompress.compressAndGetFile(
        source.absolute.path,
        targetPath,
        format: CompressFormat.webp,
        quality: 80,
        minWidth: 1280,
        minHeight: 1280,
      );
      return result != null ? File(result.path) : null;
    } catch (_) {
      return null; // fallback: kirim file original
    }
  }

  // ══════════════════════════════════════════════════════
  // AUTO CATEGORY DETECTION
  // ══════════════════════════════════════════════════════
  ({String label, String icon}) _detectCategory() {
    final store = _storeCtrl.text.toLowerCase();
    final itemNames = _items.map((i) => i.nameCtrl.text.toLowerCase()).join(' ');
    final combined = '$store $itemNames';

    if (RegExp(r'resto|cafe|kfc|mcd|warteg|makan|nasi|burger|pizza|ayam|seafood|sushi|rumah makan').hasMatch(combined)) {
      return (label: 'Makanan', icon: 'restaurant');
    }
    if (RegExp(r'grab|gojek|parkir|bensin|spbu|pertamina|toll|tol|angkot|bus|taxi|ojek').hasMatch(combined)) {
      return (label: 'Transport', icon: 'transport');
    }
    if (RegExp(r'apotek|kimia farma|klinik|rumah sakit|puskesmas|obat|dokter|rs ').hasMatch(combined)) {
      return (label: 'Kesehatan', icon: 'health');
    }
    if (RegExp(r'sekolah|kampus|buku|alat tulis|gramedia|toko buku|stationery').hasMatch(combined)) {
      return (label: 'Pendidikan', icon: 'education');
    }
    if (RegExp(r'pln|listrik|token|pam|air bersih|telkom|internet|indihome|wifi|pulsa').hasMatch(combined)) {
      return (label: 'Utilitas', icon: 'utility');
    }
    // Default → Belanja
    return (label: 'Belanja', icon: 'shopping');
  }

  // ══════════════════════════════════════════════════════
  // AUTO DESCRIPTION
  // ══════════════════════════════════════════════════════
  String _generateDescription() {
    final store = _storeCtrl.text.trim();
    final storeLine = store.isNotEmpty ? store : 'Toko';
    if (_items.isEmpty) return storeLine;
    if (_items.length <= 5) {
      final lines = _items.map((i) => '• ${i.nameCtrl.text.trim()}').join('\n');
      return 'Belanja di $storeLine\n$lines';
    }
    return 'Belanja di $storeLine\n${_items.length} barang';
  }

  // ══════════════════════════════════════════════════════
  // SAVE TO EXPENSE
  // ══════════════════════════════════════════════════════
  Future<void> _saveToExpense() async {
    // Tampilkan warning jika akurasi rendah/sedang
    if (_confidence != 'HIGH') {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: _kCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            '⚠️ Akurasi Tidak Sempurna',
            style: TextStyle(color: _kTextPrimary, fontWeight: FontWeight.w700, fontSize: 16),
          ),
          content: const Text(
            'Beberapa data mungkin kurang akurat.\nSilakan periksa kembali sebelum menyimpan.',
            style: TextStyle(color: _kTextSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal', style: TextStyle(color: _kTextSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Tetap Simpan'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _isSaving = true);
    try {
      // 1. Compress gambar ke WebP
      File? uploadFile;
      if (_imageFile != null) {
        uploadFile = await _compressToWebP(_imageFile!) ?? _imageFile;
      }

      // 2. Auto category
      final cat = _detectCategory();
      final description = _generateDescription();
      final store = _storeCtrl.text.trim();
      final categoryStr = '${cat.label}|${store.isNotEmpty ? store : description.split('\n').first}';

      // 3. Build receipt JSON string
      final receiptData = {
        'store_name': store,
        'transaction_date': _transactionDate,
        'payment_method': _paymentCtrl.text.trim(),
        'subtotal': _subtotal,
        'tax': _tax,
        'discount': _discount,
        'total_amount': _totalAmount,
        'amount_paid': _amountPaid,
        'change_amount': _changeAmount,
        'items': _items.map((i) => {
          'name': i.nameCtrl.text,
          'qty': int.tryParse(i.qtyCtrl.text) ?? 1,
          'unit_price': double.tryParse(i.unitPriceCtrl.text) ?? 0,
          'total_price': i.totalPrice,
          'confidence': i.confidence,
        }).toList(),
      };

      // 4. Simpan transaksi ke backend
      await ApiService.createTransaction(
        type: 'expense',
        amount: _totalAmount,
        category: categoryStr,
        description: description,
        date: DateTime.now().toIso8601String(),
        imageFile: uploadFile,
        merchantName: store.isNotEmpty ? store : null,
        receiptJson: jsonEncode(receiptData),
        receiptScanSource: 'ai_scan',
        receiptConfidence: _confidence,
      );

      if (mounted) {
        _showSnack('✅ Transaksi berhasil disimpan ke pengeluaran!');
        final navigator = Navigator.of(context); // simpan sebelum await
        await Future.delayed(const Duration(milliseconds: 800));
        navigator.pop(true); // pop dengan result=true agar caller bisa refresh
      }
    } on Exception catch (e) {
      _showSnack('❌ Gagal menyimpan: ${e.toString().replaceAll("Exception: ", "")}');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ══════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _kTextPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Scan Struk',
          style: TextStyle(
            color: _kTextPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          if (_state == _PageState.success)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _imageFile = null;
                  _state = _PageState.idle;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Ulang'),
              style: TextButton.styleFrom(foregroundColor: _kPrimaryLight),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case _PageState.idle:
        return _buildIdleScreen();
      case _PageState.loading:
        return _buildLoadingScreen();
      case _PageState.success:
        return _buildResultScreen();
      case _PageState.error:
        return _buildErrorScreen();
    }
  }

  // ══════════════════════════════════════════════════════
  // IDLE SCREEN
  // ══════════════════════════════════════════════════════

  Widget _buildIdleScreen() {
    return SingleChildScrollView(
      key: const ValueKey('idle'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero banner
          Container(
            height: 170,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4C1D95), Color(0xFF1E1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(10),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 30,
                  bottom: -30,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(8),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.document_scanner_rounded,
                            color: Colors.white, size: 28),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'AI Receipt Scanner',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Foto struk → AI baca otomatis',
                        style: TextStyle(
                          color: Colors.white.withAlpha(180),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          if (_imageFile != null) ...[
            _buildImagePreview(),
          ] else ...[
            const Text(
              'Pilih Sumber Foto',
              style: TextStyle(
                color: _kTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ambil foto baru atau pilih dari galeri',
              style: TextStyle(color: _kTextSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildPickerCard(
                  icon: Icons.camera_alt_rounded,
                  label: 'Kamera',
                  sublabel: 'Ambil foto baru',
                  gradient: const [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                  onTap: () => _pickImage(ImageSource.camera),
                )),
                const SizedBox(width: 14),
                Expanded(
                    child: _buildPickerCard(
                  icon: Icons.photo_library_rounded,
                  label: 'Galeri',
                  sublabel: 'Pilih dari galeri',
                  gradient: const [Color(0xFF0369A1), Color(0xFF0C1A2E)],
                  onTap: () => _pickImage(ImageSource.gallery),
                )),
              ],
            ),
          ],

          const SizedBox(height: 28),

          // Tips card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tips_and_updates_rounded,
                        color: _kAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Tips agar hasil akurat',
                      style: TextStyle(
                        color: _kTextPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...[
                  '📸 Foto dalam cahaya yang cukup',
                  '📄 Struk tidak terlipat atau kusut',
                  '🔍 Teks harus terbaca dengan jelas',
                  '📐 Foto tegak lurus, bukan miring',
                ].map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(t,
                          style: const TextStyle(
                              color: _kTextSecondary, fontSize: 13)),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickerCard({
    required IconData icon,
    required String label,
    required String sublabel,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withAlpha(80),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: Colors.white.withAlpha(30),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        )),
                    Text(sublabel,
                        style: TextStyle(
                          color: Colors.white.withAlpha(180),
                          fontSize: 11,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Preview Foto',
          style: TextStyle(
            color: _kTextPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(80),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              _imageFile!,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _imageFile = null),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('Ganti Foto'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _kTextSecondary,
                  side: const BorderSide(color: _kBorder),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _analyze,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text(
                  'Analisis Struk',
                  style:
                      TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════
  // LOADING SCREEN
  // ══════════════════════════════════════════════════════

  Widget _buildLoadingScreen() {
    final steps = [
      ('🔍', 'Membaca tulisan...', 'OCR dan deteksi teks pada gambar'),
      ('🧠', 'Mengenali produk...', 'AI mengidentifikasi item dan harga'),
      ('🧮', 'Memvalidasi total...', 'Verifikasi matematika struk'),
    ];

    return Center(
      key: const ValueKey('loading'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, _) => Transform.scale(
                scale: _pulseAnim.value,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const RadialGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _kPrimary.withAlpha(100),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.document_scanner_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'AI sedang menganalisis...',
              style: TextStyle(
                color: _kTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Proses ini membutuhkan beberapa detik',
              style: TextStyle(color: _kTextSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ...List.generate(steps.length, (i) {
              final isDone = i < _loadingStep;
              final isActive = i == _loadingStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isActive
                      ? _kPrimary.withAlpha(40)
                      : isDone
                          ? _kGreen.withAlpha(20)
                          : _kCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isActive
                        ? _kPrimary
                        : isDone
                            ? _kGreen.withAlpha(80)
                            : _kBorder,
                    width: isActive ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(steps[i].$1,
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            steps[i].$2,
                            style: TextStyle(
                              color: isActive || isDone
                                  ? _kTextPrimary
                                  : _kTextSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            steps[i].$3,
                            style: const TextStyle(
                              color: _kTextSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isDone)
                      const Icon(Icons.check_circle_rounded,
                          color: _kGreen, size: 20)
                    else if (isActive)
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, _) => Opacity(
                          opacity: _pulseAnim.value,
                          child: const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _kPrimaryLight,
                            ),
                          ),
                        ),
                      )
                    else
                      const Icon(Icons.radio_button_unchecked,
                          color: _kBorder, size: 20),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // RESULT SCREEN
  // ══════════════════════════════════════════════════════

  Widget _buildResultScreen() {
    return Column(
      key: const ValueKey('success'),
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 14),
                if (_items.isNotEmpty) ...[
                  _buildItemsTable(),
                  const SizedBox(height: 14),
                ],
                _buildPaymentSummaryCard(),
                if (_notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildNotesCard(),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildHeaderCard() {
    final confColor = _confColor(_confidence);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'INFORMASI TOKO',
                  style: TextStyle(
                    color: _kTextSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: confColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: confColor.withAlpha(80)),
                ),
                child: Text(
                  _confLabel(_confidence),
                  style: TextStyle(
                    color: confColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildEditableField(
            controller: _storeCtrl,
            label: 'Nama Toko',
            hint: 'Masukkan nama toko...',
            icon: Icons.store_rounded,
          ),
          if (_transactionDate.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 16, color: _kTextSecondary),
                const SizedBox(width: 8),
                Text(
                  'Tanggal: $_transactionDate',
                  style:
                      const TextStyle(color: _kTextSecondary, fontSize: 13),
                ),
              ],
            ),
          ],
          if (_mathValid) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.check_circle_outline_rounded,
                    size: 15, color: _kGreen),
                SizedBox(width: 6),
                Text(
                  'Kalkulasi matematika valid',
                  style: TextStyle(color: _kGreen, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: _kTextPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: _kTextSecondary, fontSize: 12),
        hintStyle:
            TextStyle(color: _kTextSecondary.withAlpha(120), fontSize: 13),
        prefixIcon: Icon(icon, color: _kTextSecondary, size: 18),
        filled: true,
        fillColor: _kBg,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kPrimaryLight, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildItemsTable() {
    return Container(
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    color: _kPrimaryLight, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Item Belanja (${_items.length})',
                  style: const TextStyle(
                    color: _kTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Table header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            color: _kBg.withAlpha(200),
            child: const Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text('Nama',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                SizedBox(
                  width: 42,
                  child: Text('Qty',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center),
                ),
                SizedBox(
                  width: 70,
                  child: Text('Satuan',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.right),
                ),
                SizedBox(
                  width: 70,
                  child: Text('Total',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _kBorder),
          // Rows
          ...List.generate(_items.length, (i) {
            final item = _items[i];
            final rowConf = _confColor(item.confidence);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: rowConf,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: item.nameCtrl,
                                style: const TextStyle(
                                    color: _kTextPrimary, fontSize: 12),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: _kBg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 38,
                        child: TextField(
                          controller: item.qtyCtrl,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: const TextStyle(
                              color: _kTextPrimary, fontSize: 12),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: _kBg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 66,
                        child: TextField(
                          controller: item.unitPriceCtrl,
                          textAlign: TextAlign.right,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: const TextStyle(
                              color: _kTextPrimary, fontSize: 11),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: _kBg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 66,
                        child: Text(
                          _formatRupiah(item.totalPrice),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: _kTextPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < _items.length - 1)
                  const Divider(
                      height: 1,
                      color: _kBorder,
                      indent: 18,
                      endIndent: 18),
              ],
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded,
                  color: _kAccent, size: 18),
              SizedBox(width: 8),
              Text(
                'Ringkasan Pembayaran',
                style: TextStyle(
                  color: _kTextPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Subtotal', _subtotal),
          if (_tax > 0) _buildSummaryRow('Pajak', _tax),
          if (_discount > 0)
            _buildSummaryRow('Diskon', -_discount, isDiscount: true),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: _kBorder),
          ),
          _buildSummaryRow('Total', _totalAmount, isTotal: true),
          if (_amountPaid > 0) ...[
            const SizedBox(height: 6),
            _buildSummaryRow('Dibayar', _amountPaid),
            _buildSummaryRow('Kembalian', _changeAmount),
          ],
          const SizedBox(height: 16),
          _buildEditableField(
            controller: _paymentCtrl,
            label: 'Metode Pembayaran',
            hint: 'Tunai / Transfer / QRIS...',
            icon: Icons.payment_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value,
      {bool isTotal = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? _kTextPrimary : _kTextSecondary,
              fontSize: isTotal ? 15 : 13,
              fontWeight:
                  isTotal ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          Text(
            _formatRupiah(value.abs()),
            style: TextStyle(
              color: isDiscount
                  ? _kGreen
                  : isTotal
                      ? _kAccent
                      : _kTextPrimary,
              fontSize: isTotal ? 16 : 13,
              fontWeight:
                  isTotal ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: _kTextSecondary, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _notes,
              style:
                  const TextStyle(color: _kTextSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: _kCard,
        border: const Border(top: BorderSide(color: _kBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Total',
                    style:
                        TextStyle(color: _kTextSecondary, fontSize: 11)),
                Text(
                  _formatRupiah(_totalAmount),
                  style: const TextStyle(
                    color: _kAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveToExpense,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_alt_rounded, size: 18),
            label: Text(
              _isSaving ? 'Menyimpan...' : 'Simpan ke Pengeluaran',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _kPrimary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _kPrimary.withAlpha(120),
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // ERROR SCREEN
  // ══════════════════════════════════════════════════════

  Widget _buildErrorScreen() {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _kRed.withAlpha(25),
                shape: BoxShape.circle,
                border: Border.all(color: _kRed.withAlpha(80)),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: _kRed,
                size: 44,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Analisis Gagal',
              style: TextStyle(
                color: _kTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage.isNotEmpty
                  ? _errorMessage
                  : 'Terjadi kesalahan saat menganalisis struk.',
              style:
                  const TextStyle(color: _kTextSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _state = _PageState.idle),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Kembali'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kTextSecondary,
                    side: const BorderSide(color: _kBorder),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _imageFile != null ? _analyze : null,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 13),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
