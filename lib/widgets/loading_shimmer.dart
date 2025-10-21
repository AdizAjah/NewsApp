import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart'; // Menggunakan paket shimmer untuk efek yang lebih baik
import 'package:news_app/utils/app_colors.dart';

class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shimmer untuk gambar
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: AppColors.card,
                  ),
                ),
                const SizedBox(height: 12),
                // Shimmer untuk judul
                Container(
                  height: 20,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.card,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 20,
                  width: MediaQuery.of(context).size.width * 0.6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.card,
                  ),
                ),
                const SizedBox(height: 12),
                 // Shimmer untuk sumber berita
                Container(
                  height: 14,
                  width: MediaQuery.of(context).size.width * 0.3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: AppColors.card,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
