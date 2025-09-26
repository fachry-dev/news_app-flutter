import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:news_app/Screens/allnews_screen.dart';
import 'package:news_app/api/api.dart';
import 'detail_screen.dart';

class ApiScreen extends StatefulWidget {
  const ApiScreen({super.key});

  @override
  State<ApiScreen> createState() => _ApiScreenState();
}

class _ApiScreenState extends State<ApiScreen> {
  final Api c = Get.put(Api());
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _allNews = [];
  List<Map<String, dynamic>> _filteredNews = [];
  bool _isLoading = true;
  String _selectedCategory = "all";

  final List<Map<String, String>> _categories = [
    {"display": "All", "value": "all"},
    {"display": "Nasional", "value": "nasional"},
    {"display": "Internasional", "value": "internasional"},
    {"display": "Olahraga", "value": "olahraga"},
    {"display": "Gaya Hidup", "value": "gaya-hidup"},
    {"display": "Teknologi", "value": "teknologi"},
  ];

  @override
  void initState() {
    super.initState();
    fetchNewsByCategory(_selectedCategory);
    _searchController.addListener(() {
      _applySearch(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchNewsByCategory(String category) async {
    if (_allNews.isEmpty) {
      setState(() => _isLoading = true);
    }

    try {
      final data = await Api().getAPi(
        category: category == "all" ? "" : category,
      );
      if (mounted) {
        setState(() {
          _allNews = data;

          _filteredNews = data;
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applySearch(String query) {
    List<Map<String, dynamic>> results = [];
    if (query.isEmpty) {
      results = _allNews;
    } else {
      results = _allNews
          .where(
            (item) => item['title'].toString().toLowerCase().contains(
              query.toLowerCase(),
            ),
          )
          .toList();
    }
    setState(() {
      _filteredNews = results;
    });
  }

  String formatDateStandard(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : RefreshIndicator(
              onRefresh: () => fetchNewsByCategory(_selectedCategory),
              child: ListView(
                padding: EdgeInsets.all(16.0),
                children: [
                  _buildSearchBar(),
                  SizedBox(height: 16),
                  _buildCategoryChips(),
                  SizedBox(height: 24),
                  _buildSectionHeader(
                    "Featured News",
                    showViewMore: false,
                    newsData: _allNews,
                  ),
                  SizedBox(height: 16),
                  if (_allNews.isNotEmpty) _buildFeaturedNewsCarousel(),
                  SizedBox(height: 24),
                  _buildSectionHeader(
                    _searchController.text.isEmpty
                        ? "Latest News"
                        : "Search Results",
                    showViewMore: _searchController.text.isEmpty,
                    newsData: _filteredNews,
                  ),
                  SizedBox(height: 16),
                  if (_filteredNews.isNotEmpty) _buildLatestNewsList(),
                ],
              ),
            ),
    );
  }

  // --- WIDGETS ---
  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(
              'https://media.licdn.com/dms/image/v2/D5603AQGCa1vcfB-jrw/profile-displayphoto-scale_200_200/B56ZlVZoesHMAY-/0/1758074408920?e=1761782400&v=beta&t=Fsnlmes03aCkrHdWVKlEP87MCgksF3xFO1WNvhiprB0',
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome Back,",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                "Fachry Wardana",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: Badge(
            backgroundColor: Colors.red,
            child: Icon(
              Icons.notifications_outlined,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari Berita...',
        prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
        suffixIcon: Obx(
          () => IconButton(
            icon: c.isChange.value
                ? Icon(Icons.dark_mode, color: Colors.grey.shade600)
                : const Icon(Icons.light_mode),
            onPressed: () {
              c.changeTheme();
            },
          ),
        ),
        filled: true,
        fillColor: Theme.of(context).splashColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final bool isSelected = _selectedCategory == category['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(category['display']!),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category['value']!;
                    _searchController.clear();
                  });
                  fetchNewsByCategory(_selectedCategory);
                }
              },
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w600,
              ),
              selectedColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(
    String title, {
    bool showViewMore = true,
    required List newsData,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        if (showViewMore)
          TextButton(
            onPressed: () {
              Get.to(
                AllNewsScreen(
                  categoryName: _categories.firstWhere(
                    (cat) => cat['value'] == _selectedCategory,
                  )['display']!,
                  categoryValue: _selectedCategory,
                  news: newsData,
                ),
              );
            },
            child: const Text("See All"),
          ),
      ],
    );
  }

  Widget _buildFeaturedNewsCarousel() {
    final featuredNews = _allNews.take(3).toList();
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.85),
        itemCount: featuredNews.length,
        itemBuilder: (context, index) {
          final item = featuredNews[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailScreen(newsDetail: item),
                ),
              );
            },
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(right: 12),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      item['image']['large'],
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Text(
                      item['title'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'poppins',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLatestNewsList() {
    final latestNews = _filteredNews.take(5).toList();

    if (latestNews.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            "Tidak ada berita yang cocok dengan pencarian Anda.",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: latestNews.length,
      itemBuilder: (context, index) {
        final item = latestNews[index];
        final category =
            (item['categories'] as List<dynamic>?)?.first ?? 'General';

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(newsDetail: item),
              ),
            );
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 2,
            shadowColor: Colors.black.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              formatDateStandard(item['isoDate']),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontFamily: 'poppins',
                                    fontSize: 10,
                                    color: Color(0xff1d1d1d),
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                category,
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['title'],
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontFamily: 'poppins',
                                height: 1.3,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['contentSnippet'] ?? 'No description available.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontFamily: 'poppins',
                                color: Color(0xffC2BDBD),
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['image']['small'],
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
