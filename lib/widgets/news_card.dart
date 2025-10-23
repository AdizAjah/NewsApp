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
    // Mengatur locale timeago ke Indonesia jika belum diatur di main
    try {
      timeago.setLocaleMessages('id', timeago.IdMessages());
    } catch (_) {
      // Locale might already be set
    }


    return InkWell( // Menggunakan InkWell untuk efek ripple
      onTap: onTap,
      borderRadius: BorderRadius.circular(16), // Sesuaikan radius dengan container
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16), // Radius sudut lebih smooth
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withOpacity(0.4), // Shadow lebih lembut
              blurRadius: 10, // Blur radius sedikit dikurangi
              offset: const Offset(0, 4), // Offset shadow disesuaikan
            )
          ],
        ),
         clipBehavior: Clip.antiAlias, // Penting untuk memastikan gambar ter-clip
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
      tag: article.url ?? UniqueKey().toString(), // Pastikan tag unik
      child: CachedNetworkImage(
        imageUrl: article.urlToImage ?? '',
        height: 250, // Tinggi gambar sedikit dikurangi
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 250,
          color: AppColors.divider,
          child: const Center(
              child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            strokeWidth: 3, // Stroke lebih tipis
          )),
        ),
        errorWidget: (context, url, error) => Container(
          height: 250,
          color: AppColors.divider,
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined, // Icon placeholder lebih sesuai
              size: 40,
              color: AppColors.textHint,
            ),
          ),
        ),
        // Efek fade in untuk gambar
        fadeInDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  Widget _buildTextContent() {
    // Parsing tanggal dengan penanganan error
    DateTime? publishedDate;
    if (article.publishedAt != null) {
      try {
        publishedDate = DateTime.parse(article.publishedAt!);
      } catch (e) {
        // Handle error parsing date if necessary
        // print("Error parsing date: $e");
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16), // Padding konsisten
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul Berita
          if (article.title != null && article.title!.isNotEmpty)
            Text(
              article.title!,
              style: const TextStyle(
                fontSize: 16.5, // Ukuran font judul sedikit disesuaikan
                fontWeight: FontWeight.w600, // Sedikit lebih tebal
                color: AppColors.textPrimary,
                height: 1.35, // Line height
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 8),

          // Deskripsi singkat
          if (article.description != null && article.description!.isNotEmpty)
            Text(
              article.description!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5, // Ukuran font deskripsi
                height: 1.5, // Line height
              ),
              maxLines: 3, // Tetap 3 baris
              overflow: TextOverflow.ellipsis,
            ),
           const SizedBox(height: 12), // Jarak sebelum source/date

          // Source dan Waktu Publish
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (article.source?.name != null && article.source!.name!.isNotEmpty)
                Flexible( // Gunakan Flexible agar tidak overflow
                  child: Text(
                    article.source!.name!,
                    style: const TextStyle(
                      color: AppColors.textHint, // Warna lebih soft
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8), // Jarak antara source dan date
              if (publishedDate != null)
                Text(
                  timeago.format(publishedDate, locale: 'id'),
                  style: const TextStyle(
                    color: AppColors.textHint, // Warna lebih soft
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
