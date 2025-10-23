import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import paket animasi
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/routes/app_pages.dart';
import 'package:news_app/utils/app_colors.dart';
import 'package:news_app/widgets/news_card.dart';
import 'package:news_app/widgets/category_chip.dart';
import 'package:news_app/widgets/loading_shimmer.dart';

// Ubah menjadi StatefulWidget
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // Pindahkan controller GetX ke sini
  final NewsController controller = Get.find<NewsController>();

  // Deklarasikan ScrollController dan FocusNode di sini
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode(); // Buat FocusNode di sini

  @override
  void initState() {
    super.initState();
    // Tambahkan listener ke ScrollController (bisa digunakan untuk hal lain jika perlu)
    // _scrollController.addListener(() {
      // Logika pemuatan otomatis dihapus/dikomentari
      // if (_scrollController.position.pixels >=
      //         _scrollController.position.maxScrollExtent - 200 &&
      //     !controller.isLoadingMore &&
      //     controller.hasMoreArticles) {
      //   controller.loadMoreArticles();
      // }
    // });
  }

  @override
  void dispose() {
    // Dispose ScrollController dan FocusNode saat widget dihancurkan
    _scrollController.dispose();
    _searchFocusNode.dispose(); // Dispose FocusNode di sini
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dan Search Bar
            _buildHeader(context),

            // Judul "Kategori"
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Kategori',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // Daftar Kategori
            _buildCategoryList(),

            // Judul "Berita Utama"
            const Padding(
              padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
              child: Text(
                'Berita Utama',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // Daftar Berita
            Expanded(
              child: Obx(() {
                if (controller.isLoading && controller.currentPage == 1) {
                  return const LoadingShimmer();
                }

                if (controller.error.isNotEmpty && controller.articles.isEmpty) {
                  return _buildErrorWidget();
                }

                if (controller.articles.isEmpty && !controller.isLoading) {
                  return _buildEmptyWidget();
                }

                return RefreshIndicator(
                  onRefresh: controller.refreshNews,
                  color: AppColors.primary,
                  child: AnimationLimiter(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      // itemCount diubah sedikit logikanya
                      itemCount: controller.articles.length +
                          (controller.hasMoreArticles ? 1 : 0),
                      itemBuilder: (context, index) {
                         // Cek jika ini adalah item terakhir DAN masih ada artikel
                        if (index == controller.articles.length && controller.hasMoreArticles) {
                          return _buildLoadMoreIndicator(); // Tampilkan tombol/loading
                        }
                         // Jika bukan item terakhir atau tidak ada artikel lagi, tampilkan NewsCard
                        if (index < controller.articles.length) {
                            final article = controller.articles[index];
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 20),
                                    child: NewsCard(
                                      article: article,
                                      onTap: () => Get.toNamed(Routes.NEWS_DETAIL,
                                          arguments: article),
                                    ),
                                  ),
                                ),
                              ),
                            );
                        }
                        // Fallback jika terjadi kondisi aneh (seharusnya tidak terjadi)
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk header
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'News App Gendeng', // Sesuaikan nama jika perlu
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Berita Baru',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          // Tombol search dengan desain baru
          GestureDetector(
            onTap: () => _showSearchDialog(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: const Icon(
                Icons.search,
                color: AppColors.primary,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk daftar kategori
  Widget _buildCategoryList() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          return Obx(
            () => CategoryChip(
              label: category.capitalize ?? category,
              isSelected: controller.selectedCategory == category,
              onTap: () => controller.selectCategory(category),
            ),
          );
        },
      ),
    );
  }

    // Widget indikator loading atau tombol "Tampilkan Lebih Banyak"
  Widget _buildLoadMoreIndicator() {
     // Gunakan Obx agar widget ini rebuild saat isLoadingMore berubah
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Center(
        child: controller.isLoadingMore // Akses getter bool langsung di dalam Obx
            ? const CircularProgressIndicator( // Tampilkan loading jika sedang memuat
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              )
            : ElevatedButton( // Tampilkan tombol jika tidak sedang memuat
                onPressed: controller.loadMoreArticles, // Panggil fungsi load more saat ditekan
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                   shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Membuat tombol lebih bulat
                  ),
                ),
                child: const Text('Tampilkan Lebih Banyak'),
              ),
      ),
    ));
  }

  // Widget untuk tampilan error
  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          const Text(
            'Gagal Memuat Berita',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Silakan periksa koneksi internet Anda.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: controller.refreshNews,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  // Widget untuk tampilan kosong
  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.article_outlined,
              size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text(
            'Tidak Ada Berita',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.isSearching.value
              ? 'Tidak ada hasil pencarian ditemukan.'
              : 'Tidak ada berita yang tersedia untuk kategori ini.',
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Dialog untuk fitur pencarian
  void _showSearchDialog(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    // Tidak perlu membuat FocusNode baru di sini, gunakan _searchFocusNode

    showDialog(
      context: context,
      builder: (context) {
        // Minta fokus saat dialog muncul
        WidgetsBinding.instance.addPostFrameCallback((_) {
            // Gunakan FocusNode yang sudah ada
            FocusScope.of(context).requestFocus(_searchFocusNode);
        });

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Cari Berita'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: TextField(
              controller: searchController,
              focusNode: _searchFocusNode, // Gunakan FocusNode dari state
              // autofocus: true, // Tidak perlu lagi karena kita request focus manual
              decoration: InputDecoration(
                hintText: 'Masukkan kata kunci...',
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  controller.searchNews(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                if (searchController.text.isNotEmpty) {
                  controller.searchNews(searchController.text);
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Cari'),
            ),
          ],
        );
      }
    );
    // Tidak perlu .then() untuk dispose di sini
  }
}

