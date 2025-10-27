import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App Web',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const NewsListPage(),
    );
  }
}

class NewsListPage extends StatefulWidget {
  const NewsListPage({super.key});

  @override
  State<NewsListPage> createState() => _NewsListPageState();
}

class _NewsListPageState extends State<NewsListPage> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;
  bool _loading = false;
  List<dynamic> _articles = [];

  @override
  void initState() {
    super.initState();
    _fetchTopHeadlines();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset > 400 && !_showBackToTop) {
      setState(() => _showBackToTop = true);
    } else if (_scrollController.offset <= 400 && _showBackToTop) {
      setState(() => _showBackToTop = false);
    }
  }

  Future<void> _fetchTopHeadlines() async {
    setState(() => _loading = true);
    try {
      // Ubah baseUrl jika proxy dijalankan di port lain
      final baseUrl = kIsWeb ? 'http://localhost:8080' : 'https://newsapi.org/v2';
      // Untuk web kita menggunakan proxy di localhost:8080 
      final url = Uri.parse('$baseUrl/top-headlines?country=us&pageSize=30');

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body);
        setState(() {
          _articles = jsonBody['articles'] ?? [];
        });
      } else {
        // jika gagal, tampilkan pesan sederhana
        _showError('Gagal mengambil berita: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _onRefresh() async {
    await _fetchTopHeadlines();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildArticleCard(dynamic a) {
    final title = a['title'] ?? 'No title';
    final description = a['description'] ?? '';
    final urlToImage = a['urlToImage'];
    final sourceName = a['source']?['name'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: InkWell(
        onTap: () {
          // Untuk demo: tampilkan dialog dengan detail
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(title),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (urlToImage != null)
                      Image.network(urlToImage, errorBuilder: (c, e, s) => const SizedBox()),
                    const SizedBox(height: 8),
                    Text(description),
                    const SizedBox(height: 8),
                    Text('Source: $sourceName', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
              ],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (urlToImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    urlToImage,
                    width: 110,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 110,
                      height: 70,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                )
              else
                Container(
                  width: 110,
                  height: 70,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image, size: 36),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Text(sourceName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fab = _showBackToTop
        ? FloatingActionButton(
            onPressed: _scrollToTop,
            child: const Icon(Icons.arrow_upward),
            tooltip: 'Kembali ke atas',
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita Terkini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchTopHeadlines,
            tooltip: 'Muat ulang',
          )
        ],
      ),
      floatingActionButton: fab,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: _loading && _articles.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _articles.isEmpty
                ? ListView(
                    // supaya RefreshIndicator bisa di-pull walau kosong kita gunakan ListView kosong
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text('Tidak ada berita. Tarik ke bawah untuk memuat ulang.')),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: _articles.length,
                    itemBuilder: (context, index) {
                      final a = _articles[index];
                      return _buildArticleCard(a);
                    },
                  ),
      ),
    );
  }
}
