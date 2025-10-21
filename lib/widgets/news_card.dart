import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:news_app/models/news_article.dart';
import 'package:news_app/utils/app_colors.dart';

class NewsCard extends StatelessWidget {
  final NewsArticle article;
  final VoidCallback onTap;

  const NewsCard({Key? key, required this.article, required this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mengatur locale timeago ke Indonesia
    timeago.setLocaleMessages('id', timeago.IdMessages());

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar dengan Hero Animation
            _buildImageWithHero(),

            // Konten teks di bawah gambar
            _buildTextContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageWithHero() {
    return Hero(
      // Pastikan tag unik untuk setiap artikel, gunakan URL atau ID unik
      tag: article.url ?? UniqueKey().toString(),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            // Gambar artikel
            CachedNetworkImage(
              imageUrl: article.urlToImage ?? '',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 200,
                color: AppColors.divider,
                child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary)),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                color: AppColors.divider,
                child: const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 40,
                    color: AppColors.textHint,
                  ),
                ),
              ),
            ),
            // Gradient agar teks sumber terbaca
            Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            // Teks sumber dan waktu
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (article.source?.name != null)
                    Expanded(
                      child: Text(
                        article.source!.name!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (article.publishedAt != null)
                    Text(
                      timeago.format(DateTime.parse(article.publishedAt!), locale: 'id'),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul Berita
          if (article.title != null)
            Text(
              article.title!,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 8),

          // Deskripsi singkat
          if (article.description != null)
            Text(
              article.description!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}