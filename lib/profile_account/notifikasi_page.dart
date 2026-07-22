// lib/profile_account/notifikasi_page.dart

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../main.dart'; // Import isDarkModeNotifier
import '../responsive_helper.dart';
import 'blog_detail.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  // Filter category selection state
  String _selectedFilter = 'all'; // 'all', 'budget', 'system', 'tips'

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
      _isLoading = false;
    });
  }

  Future<void> _markAsRead(String id) async {
    await NotificationService.markAsRead(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
  }

  Future<void> _deleteNotif(String id) async {
    await NotificationService.deleteNotification(id);
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi telah dihapus'),
          duration: Duration(seconds: 1),
          backgroundColor: Color(0xFFE74C3C),
        ),
      );
    }
  }

  Future<void> _clearAllNotifs() async {
    await NotificationService.clearAll();
    setState(() {
      _notifications = [];
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua riwayat notifikasi dibersihkan')),
      );
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    final notifs = await NotificationService.getNotifications();
    setState(() {
      _notifications = notifs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ditandai telah dibaca'), backgroundColor: Color(0xFF2ECC71)),
      );
    }
  }

  // Helper Kategori Icon
  Widget _buildCategoryIcon(String category) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (category) {
      case 'budget':
        iconData = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFE67E22);
        bgColor = const Color(0xFFFDF2E9);
        break;
      case 'tips':
        iconData = Icons.lightbulb_outline_rounded;
        iconColor = const Color(0xFF2ECC71);
        bgColor = const Color(0xFFE8F8F5);
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        iconColor = const Color(0xFF3498DB);
        bgColor = const Color(0xFFEBF5FB);
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}j lalu';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = isDarkModeNotifier.value;
    final Color backgroundColor = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDarkMode ? const Color(0xFF13223C) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;
    final Color subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;

    final Color iconColor = isDarkMode ? Colors.white : const Color(0xFF03254C);
    final Color appBarBg = isDarkMode ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: iconColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifikasi Keuangan',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveHelper.scaledFont(context, 18),
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              color: isDarkMode ? const Color(0xFF13223C) : Colors.white,
              onSelected: (val) {
                if (val == 'read_all') {
                  _markAllRead();
                } else if (val == 'clear_all') {
                  _clearAllNotifs();
                }
              },
              icon: Icon(Icons.more_vert, color: iconColor),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'read_all',
                  child: Text('Tandai semua dibaca', style: TextStyle(color: textColor)),
                ),
                PopupMenuItem(
                  value: 'clear_all',
                  child: Text('Hapus semua riwayat', style: TextStyle(color: const Color(0xFFEC5B5B))),
                ),
              ],
            )
        ],
      ),
      body: SafeArea(
        child: _buildNotificationsTab(backgroundColor, cardColor, textColor, subtitleColor),
      ),
    );
  }

  Widget _buildNotificationsTab(
    Color backgroundColor,
    Color cardColor,
    Color textColor,
    Color subtitleColor,
  ) {
    final filteredNotifications = _notifications.where((n) {
      if (_selectedFilter == 'all') return true;
      return n.category == _selectedFilter;
    }).toList();

    final double horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // CHIPS FILTER (UX Baru yang dinamis)
              if (_notifications.isNotEmpty)
                ResponsiveHelper.centered(
                  context: context,
                  withPadding: false,
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                      children: [
                        _buildFilterChip('all', 'Semua'),
                        _buildFilterChip('budget', 'Anggaran'),
                        _buildFilterChip('tips', 'Tips Finansial'),
                        _buildFilterChip('system', 'Aktivitas'),
                      ],
                    ),
                  ),
                ),
              
              Expanded(
                child: filteredNotifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'all'
                                  ? 'Belum ada pemberitahuan'
                                  : 'Tidak ada notifikasi kategori ini',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.scaledFont(context, 14),
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAllData,
                        child: ResponsiveHelper.centered(
                          context: context,
                          withPadding: false,
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
                            itemCount: filteredNotifications.length,
                            itemBuilder: (context, index) {
                              final notif = filteredNotifications[index];
                              final bool isDarkMode = isDarkModeNotifier.value;
                              final Color unreadBgColor = isDarkMode ? const Color(0xFF1B2E4D) : const Color(0xFFEEF6FF);
                              final Color itemBgColor = notif.isRead ? cardColor : unreadBgColor;

                              return GestureDetector(
                                onTap: () {
                                  _markAsRead(notif.id);
                                  if (notif.encryptedSlug != null && notif.encryptedSlug!.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BlogDetailPage(encryptedSlug: notif.encryptedSlug!),
                                      ),
                                    );
                                  }
                                },
                                child: Dismissible(
                                  key: Key(notif.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE74C3C),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                                  ),
                                  onDismissed: (_) => _deleteNotif(notif.id),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: itemBgColor,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(5),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        )
                                      ],
                                      border: Border.all(
                                        color: notif.isRead
                                            ? (isDarkMode ? const Color(0xFF1F355A) : const Color(0xFFE2E8F0))
                                            : const Color(0xFF3498DB).withAlpha(150),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        notif.thumbnail != null && notif.thumbnail!.isNotEmpty
                                            ? ClipRRect(
                                                borderRadius: BorderRadius.circular(10),
                                                child: Image.network(
                                                  notif.thumbnail!,
                                                  width: 46,
                                                  height: 46,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) =>
                                                      _buildCategoryIcon(notif.category),
                                                ),
                                              )
                                            : _buildCategoryIcon(notif.category),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      _cleanTitle(notif.title),
                                                      style: TextStyle(
                                                        fontSize: ResponsiveHelper.scaledFont(context, 13),
                                                        fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      if (!notif.isRead)
                                                        Container(
                                                          margin: const EdgeInsets.only(right: 6),
                                                          width: 8,
                                                          height: 8,
                                                          decoration: const BoxDecoration(
                                                            color: Color(0xFF3498DB),
                                                            shape: BoxShape.circle,
                                                          ),
                                                        ),
                                                      Text(
                                                        _formatTime(notif.timestamp),
                                                        style: TextStyle(
                                                          fontSize: ResponsiveHelper.scaledFont(context, 10),
                                                          color: notif.isRead ? Colors.grey.shade500 : const Color(0xFF3498DB),
                                                          fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                notif.message,
                                                style: TextStyle(
                                                  fontSize: ResponsiveHelper.scaledFont(context, 11.5),
                                                  color: subtitleColor,
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          );
  }

  Widget _buildFilterChip(String value, String label) {
    final bool isSelected = _selectedFilter == value;
    final bool isDarkMode = isDarkModeNotifier.value;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        selected: isSelected,
        showCheckmark: false,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected 
                ? Colors.white 
                : (isDarkMode ? Colors.white70 : Colors.black87),
          ),
        ),
        selectedColor: const Color(0xFF03254C),
        checkmarkColor: Colors.white,
        backgroundColor: isDarkMode ? const Color(0xFF13223C) : Colors.grey.shade200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected 
                ? const Color(0xFF03254C) 
                : (isDarkMode ? Colors.white10 : Colors.grey.shade300),
          ),
        ),
        onSelected: (bool selected) {
          setState(() {
            _selectedFilter = value;
          });
        },
      ),
    );
  }

  String _cleanTitle(String title) {
    if (title.isEmpty) return title;
    final emojis = ['🚨', '⚠️', '📊', '💡', '📅', '🔒', '📈'];
    for (var emoji in emojis) {
      if (title.startsWith(emoji)) {
        return title.substring(emoji.length).trim();
      }
    }
    return title;
  }
}
