import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/news_model.dart';

class NewsDetailScreen extends StatelessWidget {
  static const String routeName = '/news-detail';

  const NewsDetailScreen({super.key});

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    final parsed = DateTime.tryParse(dateString);
    if (parsed == null) return '';
    return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final Articles article =
        ModalRoute.of(context)!.settings.arguments as Articles;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          article.source?.name ?? 'News Detail',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.urlToImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage!,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image, size: 48),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              article.title ?? '',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (article.source?.name != null)
                  Text(
                    article.source!.name!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                const SizedBox(width: 8),
                if (article.publishedAt != null)
                  Text(
                    _formatDate(article.publishedAt),
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (article.description != null)
              Text(
                article.description!,
                style: const TextStyle(fontSize: 16),
              ),
            const SizedBox(height: 16),
            if (article.content != null)
              Text(
                article.content!,
                style: const TextStyle(fontSize: 15),
              ),
          ],
        ),
      ),
    );
  }
}
