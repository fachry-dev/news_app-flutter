import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:news_app/Preferences/color.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> newsDetail;
  const DetailScreen({super.key, required this.newsDetail});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isBookmarked = false;

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isBookmarked
              ? 'Berita ditambahkan ke bookmark'
              : 'Berita dihapus dari bookmark',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: MainColor().PrimaryColor,
      ),
    );
  }

  String formatDateStandard(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return 'Invalid date';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _buildArticleContent(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final category =
        (widget.newsDetail['categories'] as List<dynamic>?)?.first ?? 'News';

    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        category,
        style: TextStyle(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
        IconButton(
          onPressed: _toggleBookmark,
          icon: Icon(
            _isBookmarked ? Icons.bookmark : Icons.bookmark_border_outlined,
            color: _isBookmarked
                ? Theme.of(context).primaryColor
                : Theme.of(context).iconTheme.color,
          ),
        ),
      ],
    );
  }

  Widget _buildArticleContent() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      children: [
        SizedBox(height: 8),
        _buildTitle(),
        SizedBox(height: 8),
        _buildSnippet(),
        SizedBox(height: 16),
        _buildArticleImage(),
        SizedBox(height: 16),
        _buildAuthorAndDate(),
        SizedBox(height: 16),
        _buildArticleBody(),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.newsDetail['title'] ?? 'No Title Available',
      style: Theme.of(
        context,
      ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildSnippet() {
    return Text(
      widget.newsDetail['contentSnippet'] ?? 'No description available.',
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600, height: 1.5),
    );
  }

  Widget _buildArticleImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: Image.network(
        widget.newsDetail['image']['large'],
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 200,
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildAuthorAndDate() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Published ${formatDateStandard(widget.newsDetail['isoDate'])}",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade500),
        ),
      ],
    );
  }

  Widget _buildArticleBody() {
    String fullContent =
        "${widget.newsDetail['contentSnippet'] ?? "No content available."}\n\n";

    return Text(
      fullContent,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        height: 1.8,
        fontSize: 16,
        color: Colors.grey.shade800,
      ),
    );
  }
}
