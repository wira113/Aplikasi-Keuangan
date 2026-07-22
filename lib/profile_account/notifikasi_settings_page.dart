// lib/profile_account/notifikasi_settings_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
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

    setState(() {
      _notifBudget = b;
      _notifSystem = s;
      _notifTips = t;
      _isLoading = false;
    });
  }

  Future<void> _toggleSetting(String category, bool value) async {
    await NotificationService.setSetting(category, value);
    setState(() {
      if (category == 'budget') _notifBudget = value;
      if (category == 'system') _notifSystem = value;
      if (category == 'tips') _notifTips = value;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value 
                ? 'Kategori notifikasi ini diaktifkan' 
                : 'Kategori notifikasi ini dinonaktifkan',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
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
