import 'package:flutter/material.dart';
import 'package:news_app/api/api.dart';
import 'detail_screen.dart';

class AllNewsScreen extends StatefulWidget {
  final String categoryName;
  final String categoryValue;
  final news;

  AllNewsScreen({
    super.key,
    required this.categoryName,
    required this.categoryValue,
    required this.news,
  });

  @override
  State<AllNewsScreen> createState() => _AllNewsScreenState();
}

class _AllNewsScreenState extends State<AllNewsScreen> {
  List<Map<String, dynamic>> _newsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() => _isLoading = true);
    try {
      final data = await Api().getAPi(category: widget.news);
      final dataNews = widget.news;
      if (mounted) {
        setState(() {
          _newsList.add(dataNews);
        });
      }
    } catch (e) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String formatDateRelative(String isoDate) {
    try {
      final now = DateTime.now();
      final date = DateTime.parse(isoDate);
      final difference = now.difference(date);
      if (difference.inDays > 0) return '${difference.inDays} day ago';
      if (difference.inHours > 0) return '${difference.inHours} hours ago';
      if (difference.inMinutes > 0) return '${difference.inMinutes} min ago';
      return 'Just now';
    } catch (e) {
      return '...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 1,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.categoryName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'poppins',
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
          bottom: TabBar(
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(
                width: 4.0,
                color: Theme.of(context).primaryColor,
              ),
              insets: const EdgeInsets.symmetric(horizontal: 50.0),
            ),
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "News"),
              Tab(text: "Authors"),
              Tab(text: "Publications"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).primaryColor,
                    ),
                  )
                : _buildNewsList(),
            const Center(child: Text("Halaman Authors (Segera Hadir)")),
            const Center(child: Text("Halaman Publications (Segera Hadir)")),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsList() {
    final dataNews = widget.news;
    if (dataNews.isEmpty) {
      return const Center(
        child: Text("Tidak ada berita ditemukan di kategori ini."),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: dataNews.length,
      itemBuilder: (context, index) {
        final item = dataNews[index];
        return _buildNewsItemCard(item);
      },
    );
  }

  Widget _buildNewsItemCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(newsDetail: item),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item['image']['small'],
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.categoryName,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    item['title'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${formatDateRelative(item['isoDate'])}  •  4 min read',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
