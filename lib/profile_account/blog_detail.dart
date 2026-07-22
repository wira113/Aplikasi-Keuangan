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
    String categoryName = 'Tips';
    if (category == 'promo') {
      categoryName = 'Promo & Hadiah';
    } else if (category == 'update') {
      categoryName = 'Update';
    } else {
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
          // 1. SLIVER HEADER BAR (GAMBAR DENGAN OVERLAY JUDUL & CATEGORY)
          SliverAppBar(
            expandedHeight: 320.0,
            pinned: true,
            elevation: 0,
            backgroundColor: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            // Tombol kanan ditiadakan sesuai mockup
            actions: const [], 
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  hasThumbnail
                      ? Image.network(
                          thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFF03254C),
                            child: const Icon(Icons.image, color: Colors.white24, size: 80),
                          ),
                        )
                      : Container(
                          color: isDark ? const Color(0xFF061A33) : const Color(0xFF03254C),
                        ),
                  // Lapisan gradien gelap agar teks putih di atas gambar mudah dibaca
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(90),
                          Colors.transparent,
                          Colors.black.withAlpha(200),
                        ],
                        stops: const [0.0, 0.4, 1.0],
                      ),
                    ),
                  ),
                  // Kategori & Judul Artikel Menimpa Gambar di Bagian Bawah
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          categoryName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: ResponsiveHelper.scaledFont(context, 20),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. DETAIL ARTIKEL (Author, Tanggal, dan Teks Utama)
          SliverToBoxAdapter(
            child: Container(
              color: cardColor,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Penulis & Tanggal (Tanpa Lingkaran Avatar)
                  Text(
                    'M-Walletku Editor',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize: 12,
                              color: metaColor,
                            ),
                          ),
                          Text(
                            '  •  ',
                            style: TextStyle(fontSize: 12, color: metaColor),
                          ),
                          Text(
                            categoryName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xFF3498DB) : const Color(0xFF03254C),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '$readTime mnt dibaca',
                        style: TextStyle(
                          fontSize: 12,
                          color: metaColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(height: 1, color: isDark ? const Color(0xFF1F355A) : Colors.grey.shade200),
                  const SizedBox(height: 20),

                  // Konten Utama Teks Artikel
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

                  // Card Tips Finansial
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
        ],
      ),
    );
  }
}
