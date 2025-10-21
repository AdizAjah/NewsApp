import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:news_app/models/news_article.dart';
import 'package:news_app/utils/app_colors.dart';

class NewsDetailView extends StatelessWidget {
  final NewsArticle article = Get.arguments as NewsArticle;

  NewsDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: _buildArticleContent(),
          ),
        ],
      ),
      // Tombol 'Baca Selengkapnya' dibuat melayang di bawah
      floatingActionButton: _buildReadMoreButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // SliverAppBar yang dinamis
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: _buildAppBarBackground(),
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: _shareArticle,
          tooltip: 'Bagikan',
        ),
        IconButton(
          icon: const Icon(Icons.open_in_browser_outlined),
          onPressed: _openInBrowser,
          tooltip: 'Buka di Browser',
        ),
      ],
    );
  }

  // Latar belakang untuk AppBar dengan Hero animation dan gradient
  Widget _buildAppBarBackground() {
    return Hero(
      tag: article.url ?? UniqueKey().toString(), // Pastikan tag unik
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (article.urlToImage != null)
            CachedNetworkImage(
              imageUrl: article.urlToImage!,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: AppColors.divider),
              errorWidget: (context, url, error) => _buildImagePlaceholder(),
            )
          else
            _buildImagePlaceholder(),
          // Gradient untuk memastikan ikon terlihat jelas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Placeholder jika gambar tidak ada
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.divider,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 50,
        color: AppColors.textHint,
      ),
    );
  }

  // Konten utama artikel berita
  Widget _buildArticleContent() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100), // Padding bawah untuk FAB
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSourceAndDate(),
          const SizedBox(height: 16),
          if (article.title != null) ...[
            Text(
              article.title!,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (article.content != null) ...[
            Text(
              // Menghapus bagian '[+... chars]' dari konten
              article.content!.split(' [+').first,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.7,
                wordSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  // Widget untuk menampilkan sumber dan tanggal berita
  Widget _buildSourceAndDate() {
    return Row(
      children: [
        if (article.source?.name != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              article.source!.name!,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        if (article.publishedAt != null)
          Expanded(
            child: Text(
              timeago.format(DateTime.parse(article.publishedAt!), locale: 'id'),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  // Tombol "Baca Selengkapnya"
  Widget _buildReadMoreButton() {
    if (article.url == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: ElevatedButton.icon(
        onPressed: _openInBrowser,
        icon: const Icon(Icons.language),
        label: const Text('Baca Selengkapnya'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  void _shareArticle() {
    if (article.url != null) {
      Share.share(
        '${article.title ?? "Lihat berita ini"}\n\n${article.url!}',
        subject: article.title,
      );
    }
  }

  void _openInBrowser() async {
    if (article.url != null) {
      final Uri url = Uri.parse(article.url!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'Gagal',
          'Tidak dapat membuka tautan berita.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
      }
    }
  }
}
