import 'package:flutter/material.dart'; // Impor ditambahkan di sini
import 'package:get/get.dart';
import 'package:news_app/models/news_article.dart';
import 'package:news_app/services/news_service.dart';
import 'package:news_app/utils/constants.dart';

class NewsController extends GetxController {
  final NewsService _newsService = NewsService();

  // Observable variables
  final _isLoading = false.obs; // Loading awal atau saat refresh/ganti kategori
  final _isLoadingMore = false.obs; // Loading saat fetch halaman berikutnya
  final _articles = <NewsArticle>[].obs;
  final _selectedCategory = 'general'.obs;
  final _error = ''.obs;
  final _currentPage = 1.obs;
  final _pageSize = 10.obs; // Jumlah artikel per halaman
  final _totalResults = 0.obs;
  final _currentQuery = RxnString(); // Menyimpan query pencarian saat ini

  // Getters
  bool get isLoading => _isLoading.value;
  bool get isLoadingMore => _isLoadingMore.value;
  List<NewsArticle> get articles => _articles;
  String get selectedCategory => _selectedCategory.value;
  String get error => _error.value;
  List<String> get categories => Constants.categories;
  int get currentPage => _currentPage.value;
  // Menentukan apakah masih ada artikel berikutnya
  bool get hasMoreArticles => _articles.length < _totalResults.value;
  RxBool get isSearching => RxBool(_currentQuery.value != null);


  @override
  void onInit() {
    super.onInit();
    fetchTopHeadlines(); // Muat berita awal saat controller diinisialisasi
  }

  // Fungsi untuk memuat berita utama (Top Headlines)
  Future<void> fetchTopHeadlines({bool isRefresh = false}) async {
    // Jika refresh, reset halaman dan daftar artikel
    if (isRefresh) {
      _currentPage.value = 1;
      _articles.clear(); // Kosongkan list saat refresh
       _currentQuery.value = null; // Hapus query pencarian saat refresh atau ganti kategori
    }

    // Set loading state sesuai konteks (awal/refresh vs load more)
    if (_currentPage.value == 1) {
      _isLoading.value = true;
    } else {
      _isLoadingMore.value = true;
    }
    _error.value = ''; // Reset error

    try {
      final response = await _newsService.getTopHeadlines(
        category: _selectedCategory.value,
        page: _currentPage.value,
        pageSize: _pageSize.value,
      );

       // Tambahkan artikel baru ke list yang sudah ada jika bukan refresh
      if (isRefresh || _currentPage.value == 1) {
        _articles.value = response.articles;
      } else {
        _articles.addAll(response.articles);
      }
      _totalResults.value = response.totalResults; // Simpan total hasil

    } catch (e) {
      _error.value = e.toString();
      // Tampilkan Snackbar hanya jika error terjadi pada halaman pertama
      if (_currentPage.value == 1) {
        Get.snackbar(
          'Error',
          'Gagal memuat berita: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
           backgroundColor: Colors.red, // Sekarang Colors.red dikenali
           colorText: Colors.white,      // Sekarang Colors.white dikenali
        );
      }
    } finally {
      // Reset loading state
      if (_currentPage.value == 1) {
        _isLoading.value = false;
      } else {
        _isLoadingMore.value = false;
      }
    }
  }

   // Fungsi untuk mencari berita (Everything endpoint)
  Future<void> searchNews(String query, {bool isLoadMore = false}) async {
     // Jika ini pencarian baru (bukan load more), reset state
    if (!isLoadMore) {
      _currentPage.value = 1;
      _articles.clear();
      _currentQuery.value = query; // Simpan query pencarian
      _isLoading.value = true; // Set loading awal untuk pencarian baru
    } else {
      _isLoadingMore.value = true; // Set loading more
    }
     _error.value = '';

    try {
      final response = await _newsService.searchNews(
        query: query,
        page: _currentPage.value,
        pageSize: _pageSize.value,
      );

       // Tambahkan hasil pencarian baru
      if (!isLoadMore) {
        _articles.value = response.articles;
      } else {
        _articles.addAll(response.articles);
      }
       _totalResults.value = response.totalResults;

       // Jika hasil pencarian kosong pada halaman pertama
       if (!isLoadMore && response.articles.isEmpty) {
         // Anda bisa menampilkan pesan khusus di UI nanti
       }

    } catch (e) {
      _error.value = e.toString();
       if (!isLoadMore) {
         Get.snackbar(
           'Error',
           'Gagal mencari berita: ${e.toString()}',
           snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red, // Sekarang Colors.red dikenali
            colorText: Colors.white,      // Sekarang Colors.white dikenali
         );
       }
    } finally {
       if (!isLoadMore) {
         _isLoading.value = false;
       } else {
         _isLoadingMore.value = false;
       }
    }
  }


  // Fungsi untuk memuat halaman berita berikutnya
  Future<void> loadMoreArticles() async {
    if (isLoadingMore || !hasMoreArticles) return; // Jangan load more jika sedang loading atau sudah habis

    _currentPage.value++; // Naikkan nomor halaman

     // Cek apakah sedang dalam mode pencarian atau berita utama
    if (_currentQuery.value != null) {
      await searchNews(_currentQuery.value!, isLoadMore: true);
    } else {
      await fetchTopHeadlines(); // Panggil fetchTopHeadlines (tanpa refresh)
    }
  }

  // Fungsi untuk refresh berita (pull-to-refresh)
  Future<void> refreshNews() async {
     // Jika sedang mencari, refresh hasil pencarian. Jika tidak, refresh berita utama.
    if (_currentQuery.value != null) {
       await searchNews(_currentQuery.value!, isLoadMore: false); // isLoadMore false untuk reset
    } else {
       await fetchTopHeadlines(isRefresh: true);
    }
  }

  // Fungsi untuk memilih kategori berita
  void selectCategory(String category) {
    if (_selectedCategory.value != category) {
      _selectedCategory.value = category;
      // Panggil fetchTopHeadlines dengan isRefresh true untuk mereset
      fetchTopHeadlines(isRefresh: true);
    }
  }
}