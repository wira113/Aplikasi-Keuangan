import 'package:flutter/material.dart';
import '../responsive_helper.dart';
import '../services/api_service.dart';

class BlogDetailPage extends StatefulWidget {
  final String encryptedSlug;
  const BlogDetailPage({super.key, required this.encryptedSlug});

  @override
  State<BlogDetailPage> createState() => _BlogDetailPageState();
}

class _BlogDetailPageState extends State<BlogDetailPage> {
  Map<String, dynamic>? _blogData;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchBlogDetail();
  }

  Future<void> _fetchBlogDetail() async {
    try {
      final blogData = await ApiService.fetchBlogDetail(widget.encryptedSlug);
      setState(() {
        _blogData = blogData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF03254C);
    final Color bgColor = isDark ? const Color(0xFF0B1528) : const Color(0xFFF7F9FC);
    final Color cardColor = isDark ? const Color(0xFF13223C) : Colors.white;
    final Color contentTextColor = isDark ? Colors.white70 : Colors.black87.withAlpha(220);
    final Color metaColor = isDark ? Colors.white54 : Colors.grey.shade600;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF03254C)),
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Detail Artikel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  _errorMessage,
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Detail data parsing
    final title = _blogData?['title'] ?? 'Artikel';
    final content = _blogData?['content'] ?? '';
    final category = _blogData?['category'] ?? 'tips';
    final hasThumbnail = _blogData?['thumbnail'] != null && _blogData?['thumbnail'].toString().isNotEmpty == true;
    final thumbnailUrl = _blogData?['thumbnail'].toString();
    final publishedStr = _blogData?['published_at'];
    
    // Perkiraan waktu baca (150 kata/menit)
    final wordCount = content.split(RegExp(r'\s+')).length;
    final readTime = (wordCount / 150).ceil() < 1 ? 1 : (wordCount / 150).ceil();

    // Map Category Badge styling
    Color badgeBgColor = Colors.purple.withAlpha(20);
    Color badgeTextColor = Colors.purple;
    String categoryName = 'Tips';
    
    if (category == 'promo') {
      badgeBgColor = const Color(0xFF2ECC71).withAlpha(20);
      badgeTextColor = const Color(0xFF27AE60);
      categoryName = 'Promo & Hadiah';
    } else if (category == 'update') {
      badgeBgColor = const Color(0xFF3498DB).withAlpha(20);
      badgeTextColor = const Color(0xFF2980B9);
      categoryName = 'Update';
    } else {
      badgeBgColor = const Color(0xFF9B59B6).withAlpha(20);
      badgeTextColor = const Color(0xFF8E44AD);
      categoryName = 'Tips Finansial';
    }

    String formattedDate = '-';
    if (publishedStr != null) {
      try {
        final parsedDate = DateTime.parse(publishedStr).toLocal();
        final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
        formattedDate = '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
      } catch (_) {
        formattedDate = publishedStr.toString();
      }
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. SLIVER HEADER BAR (MODERN GRAPHIC HEADER / IMAGE)
          SliverAppBar(
            expandedHeight: hasThumbnail ? 280.0 : 90.0,
            pinned: true,
            elevation: 0,
            backgroundColor: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withAlpha(80),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: hasThumbnail
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFF03254C),
                            child: const Icon(Icons.image, color: Colors.white24, size: 80),
                          ),
                        ),
                        // Dark scrim overlay for better back-button visibility
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withAlpha(120),
                                Colors.transparent,
                                Colors.black.withAlpha(160),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
                    ),
            ),
          ),

          // 2. KONTEN DETAIL ARTIKEL DENGAN EFEK OVERLAY CARD
          SliverToBoxAdapter(
            child: Transform.translate(
              // Dorong ke atas menumpuk gambar jika ada gambar thumbnail
              offset: Offset(0, hasThumbnail ? -24.0 : 0.0),
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: hasThumbnail
                      ? const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        )
                      : BorderRadius.zero,
                  boxShadow: hasThumbnail
                      ? [
                          BoxShadow(
                            color: Colors.black.withAlpha(20),
                            blurRadius: 15,
                            offset: const Offset(0, -5),
                          )
                        ]
                      : null,
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kategori & Metadata Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            categoryName.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badgeTextColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.menu_book_rounded, color: metaColor, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '$readTime mnt baca',
                              style: TextStyle(color: metaColor, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Judul Utama Artikel
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.scaledFont(context, 20),
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Metadata Penulis & Tanggal
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: badgeTextColor.withAlpha(30),
                          child: Icon(Icons.person, color: badgeTextColor, size: 14),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'M-Walletku Editor',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor.withAlpha(180),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•',
                          style: TextStyle(color: metaColor, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.calendar_today_rounded, color: metaColor, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 12,
                            color: metaColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(height: 1, color: isDark ? const Color(0xFF1F355A) : Colors.grey.shade200),
                    const SizedBox(height: 20),

                    // Konten Utama Teks
                    Text(
                      content,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.scaledFont(context, 14.5),
                        height: 1.75,
                        color: contentTextColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // CARD TIPS / CTA FRUGAL PENUTUP
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF0F2B5C), const Color(0xFF08183A)]
                              : [const Color(0xFFE8F1FC), const Color(0xFFD4E5F9)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1F3F7A) : const Color(0xFFB8D3F5),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_rounded,
                                color: isDark ? const Color(0xFFF1C40F) : const Color(0xFFE25822),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Tips Finansial Frugal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Ingin merdeka finansial lebih cepat? 🚀 Kunci utamanya adalah disiplin. Yuk biasakan mencatat pengeluaran dan pemasukan harian Anda secara rutin di M-Walletku!',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
