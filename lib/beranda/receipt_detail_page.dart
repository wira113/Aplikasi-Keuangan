import 'dart:convert';
import 'package:flutter/material.dart';
import '../Transaksi/transaksi.dart';

// ══════════════════════════════════════════════════════════════════
// DESIGN TOKENS
// ══════════════════════════════════════════════════════════════════

const _kBg = Color(0xFF0F172A);
const _kCard = Color(0xFF1E293B);
const _kBorder = Color(0xFF334155);
const _kPrimary = Color(0xFF7C3AED);
const _kAccent = Color(0xFFF59E0B);
const _kGreen = Color(0xFF10B981);
const _kYellow = Color(0xFFF59E0B);
const _kRed = Color(0xFFEF4444);
const _kTextPrimary = Color(0xFFF1F5F9);
const _kTextSecondary = Color(0xFF94A3B8);

// ══════════════════════════════════════════════════════════════════
// PAGE
// ══════════════════════════════════════════════════════════════════

class ReceiptDetailPage extends StatefulWidget {
  final TransactionItem transaction;

  const ReceiptDetailPage({super.key, required this.transaction});

  @override
  State<ReceiptDetailPage> createState() => _ReceiptDetailPageState();
}

class _ReceiptDetailPageState extends State<ReceiptDetailPage> {
  Map<String, dynamic>? _receipt;

  @override
  void initState() {
    super.initState();
    _parseReceipt();
  }

  void _parseReceipt() {
    final jsonStr = widget.transaction.receiptJson;
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        _receipt = Map<String, dynamic>.from(jsonDecode(jsonStr) as Map);
      } catch (_) {}
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────

  String _formatRupiah(dynamic v) {
    if (v == null) return 'Rp 0';
    final val = v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;
    final s = val.toStringAsFixed(0);
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(s[i]);
      count++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  Color _confColor(String? c) {
    switch (c) {
      case 'HIGH':
        return _kGreen;
      case 'MEDIUM':
        return _kYellow;
      default:
        return _kRed;
    }
  }

  String _confLabel(String? c) {
    switch (c) {
      case 'HIGH':
        return '✅ Akurasi Tinggi';
      case 'MEDIUM':
        return '⚠️ Akurasi Sedang';
      default:
        return '❌ Akurasi Rendah';
    }
  }

  // ── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final tx = widget.transaction;
    final conf = tx.receiptConfidence;
    final confColor = _confColor(conf);

    final items = _receipt?['items'] as List<dynamic>? ?? [];
    final storeName = _receipt?['store_name']?.toString() ?? tx.merchantName ?? tx.title;
    final txDate = _receipt?['transaction_date']?.toString() ?? tx.date;
    final paymentMethod = _receipt?['payment_method']?.toString() ?? tx.paymentMethod;
    final subtotal = _receipt?['subtotal'];
    final tax = _receipt?['tax'];
    final discount = _receipt?['discount'];
    final totalAmount = _receipt?['total_amount'];
    final amountPaid = _receipt?['amount_paid'];
    final changeAmount = _receipt?['change_amount'];
    final notes = _receipt?['notes']?.toString();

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
          'Detail Struk',
          style: TextStyle(
            color: _kTextPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF7C3AED).withAlpha(80)),
            ),
            child: const Text(
              '🧾 Scan AI',
              style: TextStyle(
                color: Color(0xFF8B5CF6),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header card ──────────────────────────────────────
            _buildCard(children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'INFORMASI TOKO',
                          style: TextStyle(
                            color: _kTextSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          storeName,
                          style: const TextStyle(
                            color: _kTextPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                size: 13, color: _kTextSecondary),
                            const SizedBox(width: 5),
                            Text(
                              txDate,
                              style: const TextStyle(
                                  color: _kTextSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (conf != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: confColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: confColor.withAlpha(80)),
                      ),
                      child: Text(
                        _confLabel(conf),
                        style: TextStyle(
                          color: confColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ]),

            const SizedBox(height: 14),

            // ── Receipt image ─────────────────────────────────────
            if (tx.receiptImageUrl != null && tx.receiptImageUrl!.isNotEmpty)
              _buildReceiptImage(tx.receiptImageUrl!),

            const SizedBox(height: 14),

            // ── Items table ───────────────────────────────────────
            if (items.isNotEmpty) _buildItemsTable(items),

            if (items.isNotEmpty) const SizedBox(height: 14),

            // ── Payment summary ───────────────────────────────────
            _buildPaymentSummary(
              subtotal: subtotal,
              tax: tax,
              discount: discount,
              totalAmount: totalAmount,
              amountPaid: amountPaid,
              changeAmount: changeAmount,
              paymentMethod: paymentMethod,
            ),

            // ── Notes ─────────────────────────────────────────────
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildNotesCard(notes),
            ],
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // RECEIPT IMAGE (tap → fullscreen zoom)
  // ══════════════════════════════════════════════════════

  Widget _buildReceiptImage(String imageUrl) {
    return GestureDetector(
      onTap: () => _openFullscreen(imageUrl),
      child: Stack(
        children: [
          Container(
            height: 220,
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
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => Container(
                  color: _kCard,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_rounded,
                            color: _kTextSecondary, size: 40),
                        SizedBox(height: 8),
                        Text('Gambar tidak tersedia',
                            style: TextStyle(
                                color: _kTextSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: _kCard,
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: _kPrimary, strokeWidth: 2),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(140),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Tap untuk zoom',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openFullscreen(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullscreenImagePage(imageUrl: imageUrl),
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // ITEMS TABLE
  // ══════════════════════════════════════════════════════

  Widget _buildItemsTable(List<dynamic> items) {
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
                    color: Color(0xFF8B5CF6), size: 18),
                const SizedBox(width: 8),
                Text(
                  'Item Belanja (${items.length})',
                  style: const TextStyle(
                    color: _kTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
                  width: 36,
                  child: Text('Qty',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center),
                ),
                SizedBox(
                  width: 72,
                  child: Text('Satuan',
                      style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.right),
                ),
                SizedBox(
                  width: 72,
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
          ...List.generate(items.length, (i) {
            final item = items[i] as Map<String, dynamic>;
            final name = item['name']?.toString() ?? item['item_name']?.toString() ?? '-';
            final qty = item['qty'] ?? 1;
            final unitPrice = _toDouble(item['unit_price']);
            final totalPrice = _toDouble(item['total_price']);
            final conf = item['confidence']?.toString() ?? 'HIGH';
            final confColor = _confColorStr(conf);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: confColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: Text(
                          name,
                          style: const TextStyle(
                              color: _kTextPrimary, fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(
                        width: 36,
                        child: Text(
                          qty.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _kTextSecondary, fontSize: 12),
                        ),
                      ),
                      SizedBox(
                        width: 72,
                        child: Text(
                          _formatRupiah(unitPrice),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              color: _kTextSecondary, fontSize: 11),
                        ),
                      ),
                      SizedBox(
                        width: 72,
                        child: Text(
                          _formatRupiah(totalPrice),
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
                if (i < items.length - 1)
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

  Color _confColorStr(String c) {
    switch (c.toUpperCase()) {
      case 'HIGH':
        return _kGreen;
      case 'MEDIUM':
        return _kYellow;
      default:
        return _kRed;
    }
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  // ══════════════════════════════════════════════════════
  // PAYMENT SUMMARY
  // ══════════════════════════════════════════════════════

  Widget _buildPaymentSummary({
    required dynamic subtotal,
    required dynamic tax,
    required dynamic discount,
    required dynamic totalAmount,
    required dynamic amountPaid,
    required dynamic changeAmount,
    required String paymentMethod,
  }) {
    final subVal = _toDouble(subtotal);
    final taxVal = _toDouble(tax);
    final discVal = _toDouble(discount);
    final totalVal = _toDouble(totalAmount);
    final paidVal = _toDouble(amountPaid);
    final changeVal = _toDouble(changeAmount);

    return _buildCard(children: [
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
      _summaryRow('Subtotal', subVal),
      if (taxVal > 0) _summaryRow('Pajak', taxVal),
      if (discVal > 0) _summaryRow('Diskon', discVal, isDiscount: true),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Divider(height: 1, color: _kBorder),
      ),
      _summaryRow('Grand Total', totalVal, isTotal: true),
      if (paidVal > 0) ...[
        const SizedBox(height: 8),
        const Divider(height: 1, color: _kBorder),
        const SizedBox(height: 8),
        _summaryRow('Dibayar', paidVal),
        _summaryRow('Kembalian', changeVal),
      ],
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _kBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.payment_rounded,
                color: _kTextSecondary, size: 16),
            const SizedBox(width: 8),
            const Text('Metode Pembayaran',
                style: TextStyle(color: _kTextSecondary, fontSize: 12)),
            const Spacer(),
            Text(
              paymentMethod.isNotEmpty ? paymentMethod : '-',
              style: const TextStyle(
                color: _kTextPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _summaryRow(String label, double value,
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
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          Text(
            isDiscount ? '- ${_formatRupiah(value)}' : _formatRupiah(value),
            style: TextStyle(
              color: isDiscount
                  ? _kGreen
                  : isTotal
                      ? _kAccent
                      : _kTextPrimary,
              fontSize: isTotal ? 17 : 13,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // NOTES
  // ══════════════════════════════════════════════════════

  Widget _buildNotesCard(String notes) {
    return _buildCard(children: [
      const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: _kTextSecondary, size: 16),
          SizedBox(width: 8),
          Text('Catatan AI',
              style: TextStyle(
                  color: _kTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
      const SizedBox(height: 8),
      Text(notes,
          style: const TextStyle(color: _kTextSecondary, fontSize: 12)),
    ]);
  }

  // ══════════════════════════════════════════════════════
  // CARD WRAPPER
  // ══════════════════════════════════════════════════════

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// FULLSCREEN IMAGE PAGE (pinch-to-zoom)
// ══════════════════════════════════════════════════════════════════

class _FullscreenImagePage extends StatelessWidget {
  final String imageUrl;

  const _FullscreenImagePage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Struk Belanja',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5.0,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_rounded,
                    color: Colors.white54, size: 60),
                SizedBox(height: 12),
                Text('Gambar tidak dapat dimuat',
                    style: TextStyle(color: Colors.white54)),
              ],
            ),
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return const CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2);
            },
          ),
        ),
      ),
    );
  }
}
