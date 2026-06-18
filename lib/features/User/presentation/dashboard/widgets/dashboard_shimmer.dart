import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class DashboardShimmer extends StatelessWidget {
  const DashboardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildShimmerCard(height: 140), // Wellness Score
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildShimmerCard(height: 80)), // Mini Stat 1
              const SizedBox(width: 10),
              Expanded(child: _buildShimmerCard(height: 80)), // Mini Stat 2
            ],
          ),
          const SizedBox(height: 16),
          _buildShimmerCard(height: 30, width: 200), // Section Title
          const SizedBox(height: 10),
          ...List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildShimmerCard(height: 100), // Health Overview Cards
          )),
        ],
      ),
    );
  }

  static Widget chartShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildShimmerCard({double? height, double? width}) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
