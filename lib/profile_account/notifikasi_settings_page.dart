// lib/profile_account/notifikasi_settings_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/notification_parser_service.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../responsive_helper.dart';

class NotifikasiSettingsPage extends StatefulWidget {
  const NotifikasiSettingsPage({super.key});

  @override
  State<NotifikasiSettingsPage> createState() => _NotifikasiSettingsPageState();
}

class _NotifikasiSettingsPageState extends State<NotifikasiSettingsPage> {
  bool _isLoading = true;

  // Settings switch states
  bool _notifBudget = true;
  bool _notifSystem = true;
  bool _notifTips = true;
  bool _notifMBanking = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final b = await NotificationService.getSetting('budget');
    final s = await NotificationService.getSetting('system');
    final t = await NotificationService.getSetting('tips');
    final mb = await NotificationParserService.isAutoRecordEnabled();

    setState(() {
      _notifBudget = b;
      _notifSystem = s;
      _notifTips = t;
      _notifMBanking = mb;
      _isLoading = false;
    });
  }

  Future<void> _toggleSetting(String category, bool value) async {
    if (category == 'mbanking') {
      await NotificationParserService.setAutoRecordEnabled(value);
      setState(() => _notifMBanking = value);
    } else {
      await NotificationService.setSetting(category, value);
      setState(() {
        if (category == 'budget') _notifBudget = value;
        if (category == 'system') _notifSystem = value;
        if (category == 'tips') _notifTips = value;
      });
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Fitur notifikasi ini diaktifkan'
                : 'Fitur notifikasi ini dinonaktifkan',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  /// Simulasi Uji Auto-Record m-Banking
  void _showTestNotificationModal(BuildContext context, bool isDarkMode) {
    String selectedBank = 'BCA';
    final TextEditingController amountController = TextEditingController(text: '150000');
    final TextEditingController noteController = TextEditingController(text: 'Transfer ke Toko Sukses');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3498DB).withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.touch_app_rounded, color: Color(0xFF3498DB), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Uji Simulasi Auto-Record m-Banking',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : const Color(0xFF03254C),
                              ),
                            ),
                            Text(
                              'Simulasikan notifikasi masuk dari bank untuk menguji pencatatan otomatis.',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDarkMode ? Colors.white60 : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Pilih Bank / E-Wallet
                  Text(
                    'Pilih Bank / E-Wallet:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['BCA', 'Mandiri', 'BRI', 'BNI', 'GoPay', 'OVO', 'DANA', 'ShopeePay'].map((bank) {
                      final bool isSelected = selectedBank == bank;
                      return ChoiceChip(
                        label: Text(bank),
                        selected: isSelected,
                        selectedColor: const Color(0xFF03254C),
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : (isDarkMode ? Colors.white70 : Colors.black87),
                        ),
                        onSelected: (val) {
                          setModalState(() {
                            selectedBank = bank;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Input Nominal
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Nominal Transaksi (Rp)',
                      hintText: 'Contoh: 150000',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Input Catatan / Tujuan
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'Keterangan / Tujuan',
                      hintText: 'Contoh: Transfer ke Rekening BCA',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Simulasi
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2ECC71),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final String amountStr = amountController.text.trim();
                        final String noteStr = noteController.text.trim();
                        final double amt = double.tryParse(amountStr) ?? 150000;
                        final String formattedAmt = 'Rp ${amt.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

                        final String simulatedTitle = '$selectedBank: Transfer Berhasil';
                        final String simulatedBody = 'Transfer sebesar $formattedAmt ke $noteStr berhasil diproses.';

                        Navigator.pop(ctx);

                        await NotificationParserService.processAndRecordNotification(
                          context,
                          title: simulatedTitle,
                          body: simulatedBody,
                          showSnackBarNotice: true,
                        );
                      },
                      icon: const Icon(Icons.flash_on_rounded, color: Colors.white, size: 20),
                      label: const Text(
                        'Simulasikan Notifikasi Masuk',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;
    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF061A33) : const Color(0xFF03254C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveHelper.scaledFont(context, 18),
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ResponsiveHelper.centered(
                  context: context,
                  withPadding: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aktifkan jenis notifikasi yang ingin Anda terima:',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 13),
                            color: subtitleColor,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Auto-Catat m-Banking Toggle (Fitur Utama Baru)
                        _buildMBankingTile(
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                          isDarkMode: isDarkMode,
                        ),
                        const SizedBox(height: 16),

                        _buildSettingTile(
                          icon: Icons.track_changes_outlined,
                          iconColor: const Color(0xFFE67E22),
                          title: 'Anggaran & Limit',
                          subtitle: 'Peringatan ketika pengeluaran mendekati atau melampaui limit anggaran.',
                          value: _notifBudget,
                          onChanged: (val) => _toggleSetting('budget', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: Icons.calendar_today_outlined,
                          iconColor: const Color(0xFF3498DB),
                          title: 'Pengingat Harian',
                          subtitle: 'Pemberitahuan untuk mencatat transaksi keuangan setiap malam.',
                          value: _notifSystem,
                          onChanged: (val) => _toggleSetting('system', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: Icons.lightbulb_outline_rounded,
                          iconColor: const Color(0xFF2ECC71),
                          title: 'Tips & Analisis Keuangan',
                          subtitle: 'Tips mingguan untuk hidup hemat dan analisis frugal bulanan.',
                          value: _notifTips,
                          onChanged: (val) => _toggleSetting('tips', val),
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subtitleColor,
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMBankingTile({
    required Color cardColor,
    required Color textColor,
    required Color subColor,
    required bool isDarkMode,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _notifMBanking
              ? const Color(0xFF2ECC71).withAlpha(80)
              : (isDarkMode ? Colors.white12 : Colors.grey.shade200),
          width: _notifMBanking ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF2ECC71), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Auto-Catat m-Banking & E-Wallet',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2ECC71).withAlpha(30),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'OTOMATIS',
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF2ECC71)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Otomatis mengekstrak nominal transaksi saat notifikasi BCA, Mandiri, BRI, BNI, GoPay, OVO, DANA, ShopeePay muncul.',
                      style: TextStyle(fontSize: 11, color: subColor, height: 1.3),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _notifMBanking,
                activeThumbColor: const Color(0xFF2ECC71),
                onChanged: (val) => _toggleSetting('mbanking', val),
              ),
            ],
          ),

          if (_notifMBanking) ...[
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bank & E-Wallet Terdukung:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: subColor),
                ),
                TextButton.icon(
                  onPressed: () => _showTestNotificationModal(context, isDarkMode),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.flash_on_rounded, size: 14, color: Color(0xFF3498DB)),
                  label: const Text(
                    'Uji Simulasi Notifikasi',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF3498DB)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ['BCA', 'Mandiri', 'BRI', 'BNI', 'GoPay', 'OVO', 'DANA', 'ShopeePay'].map((bank) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFF0F5FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDarkMode ? const Color(0xFF3498DB).withAlpha(50) : const Color(0xFF03254C).withAlpha(20),
                    ),
                  ),
                  child: Text(
                    bank,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color cardColor,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: subColor, height: 1.3),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: const Color(0xFF2ECC71),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}