import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/news_model.dart';
import '../screens/news_detail_screen.dart';

class ArticleListItem extends StatelessWidget {
  final Articles article;

  const ArticleListItem({super.key, required this.article});

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    final parsed = DateTime.tryParse(dateString);
    if (parsed == null) return '';
    return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        Navigator.pushNamed(
          context,
          NewsDetailScreen.routeName,
          arguments: article,
        );
      },
      leading: SizedBox(
        width: 80,
        height: 80,
        child: article.urlToImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image),
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: const Icon(Icons.image_not_supported),
              ),
      ),
      title: Text(
        article.title ?? 'No title',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.source?.name != null)
            Text(
              article.source!.name!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          if (article.publishedAt != null)
            Text(
              _formatDate(article.publishedAt),
              style: const TextStyle(fontSize: 12),
            ),
        ],
      ),
    );
  }
}
