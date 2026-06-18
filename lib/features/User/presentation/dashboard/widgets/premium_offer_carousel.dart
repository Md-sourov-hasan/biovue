// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
// import 'package:biovue/core/common/widgets/shimmer.dart';
// import 'package:biovue/core/utils/constants/colors.dart';
// import 'package:biovue/core/utils/device/device_utility.dart';
// import 'package:biovue/features/User/controllers/dashboard/user_dashboard_controller.dart';
// import 'package:biovue/features/User/presentation/dashboard/models/premium_offer_banner_model.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class PremiumOfferCarousel extends StatelessWidget {
//   const PremiumOfferCarousel({
//     super.key,
//     this.imageUrls,
//     this.imageUrlsFuture,
//   });

//   final List<PremiumOfferBannerModel>? imageUrls;
//   final Future<List<PremiumOfferBannerModel>>? imageUrlsFuture;

//   bool _isNetworkImage(String value) {
//     final String normalized = value.trim().toLowerCase();
//     return normalized.startsWith('http://') ||
//         normalized.startsWith('https://');
//   }

//   Widget _buildCarouselImage(PremiumOfferBannerModel banner) {
//     final String imagePath = banner.imageUrl;
//     if (_isNetworkImage(imagePath)) {
//       return SizedBox.expand(
//         child: AppCachedNetworkImage(
//           imageUrl: imagePath,
//           fit: BoxFit.cover,
//           placeholder: (_, __) => const _PremiumOfferShimmerCard(),
//           errorWidget: (_, __, ___) =>
//               Container(color: const Color(0xFF10131A)),
//         ),
//       );
//     }

//     return SizedBox.expand(
//       child: Image.asset(
//         imagePath,
//         fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => Container(color: const Color(0xFF10131A)),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<UserDashboardController>();
//     controller.configurePremiumOfferCarousel(
//       imageUrls: imageUrls,
//       imageUrlsFuture: imageUrlsFuture,
//     );

//     return SizedBox(
//       child: Obx(() {
//         final images = controller.premiumOfferBanners;
//         final currentPage = controller.premiumOfferCurrentPage.value;
//         final isLoading = controller.isPremiumOfferLoading.value;

//         if (isLoading) {
//           return const _PremiumOfferShimmerCard();
//         }

//         if (images.isEmpty) {
//           return const SizedBox.shrink();
//         }

//         return SizedBox(
//           height: 190,
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(14),
//             child: Stack(
//               children: [
//                 CarouselSlider.builder(
//                   itemCount: images.length,
//                   itemBuilder: (context, index, realIndex) {
//                     final PremiumOfferBannerModel banner = images[index];
//                     return GestureDetector(
//                       onTap: banner.hasRedirectUrl
//                           ? () => AppDeviceUtility.launchUrl(banner.redirectUrl)
//                           : null,
//                       child: Stack(
//                         fit: StackFit.expand,
//                         children: [
//                           _buildCarouselImage(banner),
//                           if (banner.title.isNotEmpty)
//                             const DecoratedBox(
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   begin: Alignment.topCenter,
//                                   end: Alignment.bottomCenter,
//                                   colors: [
//                                     Color(0x00000000),
//                                     Color(0x26000000),
//                                     Color(0x8A000000),
//                                   ],
//                                   stops: [0.0, 0.55, 1.0],
//                                 ),
//                               ),
//                             ),
//                           if (banner.title.isNotEmpty)
//                             Positioned(
//                               left: 14,
//                               right: 14,
//                               top: 40,
//                               child: Text(
//                                 banner.title,
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: TextStyle(),
//                               ),
//                             ),
//                         ],
//                       ),
//                     );
//                   },
//                   options: CarouselOptions(
//                     height: 190,
//                     viewportFraction: 1,
//                     padEnds: true,
//                     autoPlay: images.length > 1,
//                     autoPlayInterval: const Duration(seconds: 5),
//                     autoPlayAnimationDuration:
//                         const Duration(milliseconds: 1100),
//                     autoPlayCurve: Curves.easeInOutCubic,
//                     enlargeCenterPage: false,
//                     enableInfiniteScroll: images.length > 1,
//                     onPageChanged: (index, reason) {
//                       controller.updatePremiumOfferCurrentPage(index);
//                     },
//                   ),
//                 ),
//                 Positioned(
//                   left: 0,
//                   right: 0,
//                   bottom: 14,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(images.length, (index) {
//                       final selected = index == currentPage;
//                       return AnimatedContainer(
//                         duration: const Duration(milliseconds: 250),
//                         margin: const EdgeInsets.symmetric(horizontal: 3),
//                         width: selected ? 26 : 8,
//                         height: 8,
//                         decoration: BoxDecoration(
//                           color:
//                               selected ? Colors.white : const Color(0xFFD7DBE3),
//                           borderRadius: BorderRadius.circular(99),
//                         ),
//                       );
//                     }),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       }),
//     );
//   }
// }

// class _PremiumOfferShimmerCard extends StatelessWidget {
//   const _PremiumOfferShimmerCard();

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 190,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(14),
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             AppShimmer(
//               child: Container(
//                 color: AppColors.shimmerBase,
//               ),
//             ),
//             Positioned(
//               left: 14,
//               top: 14,
//               child: AppShimmer(
//                 child: Container(
//                   width: 108,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: AppColors.shimmerBase,
//                     borderRadius: BorderRadius.circular(99),
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               left: 14,
//               right: 14,
//               bottom: 18,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   AppShimmer(
//                     widthFactor: 0.46,
//                     alignment: Alignment.centerLeft,
//                     child: Container(
//                       height: 14,
//                       decoration: BoxDecoration(
//                         color: AppColors.shimmerBase,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   AppShimmer(
//                     widthFactor: 0.7,
//                     alignment: Alignment.centerLeft,
//                     child: Container(
//                       height: 12,
//                       decoration: BoxDecoration(
//                         color: AppColors.shimmerBase,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/utils/device/device_utility.dart';
import 'package:biovue/features/User/controllers/dashboard/user_dashboard_controller.dart';
import 'package:biovue/features/User/presentation/dashboard/models/premium_offer_banner_model.dart';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  PremiumOfferCarousel
// ─────────────────────────────────────────────────────────────────────────────

class PremiumOfferCarousel extends StatelessWidget {
  const PremiumOfferCarousel({
    super.key,
    this.imageUrls,
    this.imageUrlsFuture,
  });

  final List<PremiumOfferBannerModel>? imageUrls;
  final Future<List<PremiumOfferBannerModel>>? imageUrlsFuture;

  bool _isNetworkImage(String value) {
    final String normalized = value.trim().toLowerCase();
    return normalized.startsWith('http://') ||
        normalized.startsWith('https://');
  }

  Widget _buildCarouselImage(PremiumOfferBannerModel banner) {
    final String imagePath = banner.imageUrl;
    if (_isNetworkImage(imagePath)) {
      return SizedBox.expand(
        child: AppCachedNetworkImage(
          imageUrl: imagePath,
          fit: BoxFit.cover,
          placeholder: (_, __) => const _PremiumOfferShimmerCard(),
          errorWidget: (_, __, ___) =>
              Container(color: const Color(0xFF10131A)),
        ),
      );
    }
    return SizedBox.expand(
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Container(color: const Color(0xFF10131A)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserDashboardController>();
    controller.configurePremiumOfferCarousel(
      imageUrls: imageUrls,
      imageUrlsFuture: imageUrlsFuture,
    );

    return Obx(() {
      final images = controller.premiumOfferBanners;
      final currentPage = controller.premiumOfferCurrentPage.value;
      final isLoading = controller.isPremiumOfferLoading.value;

      if (isLoading) return const _PremiumOfferShimmerCard();
      if (images.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // ── Carousel ─────────────────────────────────────────────
              CarouselSlider.builder(
                itemCount: images.length,
                itemBuilder: (context, index, realIndex) {
                  final banner = images[index];
                  return _CarouselSlide(
                    banner: banner,
                    buildImage: _buildCarouselImage,
                  );
                },
                options: CarouselOptions(
                  height: 200,
                  viewportFraction: 1,
                  padEnds: false,
                  autoPlay: images.length > 1,
                  autoPlayInterval: const Duration(seconds: 5),
                  autoPlayAnimationDuration:
                      const Duration(milliseconds: 1100),
                  autoPlayCurve: Curves.easeInOutCubic,
                  enlargeCenterPage: false,
                  enableInfiniteScroll: images.length > 1,
                  onPageChanged: (index, _) =>
                      controller.updatePremiumOfferCurrentPage(index),
                ),
              ),

              // ── Dot indicators (top-right) ───────────────────────────
              if (images.length > 1)
                Positioned(
                  top: 14,
                  right: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(images.length, (index) {
                      final selected = index == currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(left: 4),
                        width: selected ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white
                              : Colors.white.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _CarouselSlide  — extracted so each slide is self-contained
// ─────────────────────────────────────────────────────────────────────────────

class _CarouselSlide extends StatelessWidget {
  const _CarouselSlide({
    required this.banner,
    required this.buildImage,
  });

  final PremiumOfferBannerModel banner;
  final Widget Function(PremiumOfferBannerModel) buildImage;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: banner.hasRedirectUrl
          ? () => AppDeviceUtility.launchUrl(banner.redirectUrl)
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          buildImage(banner),

          // Gradient overlay — strong at bottom for readability
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00000000),
                  Color(0x1A000000),
                  Color(0xD9000000), // ~85% opacity
                ],
                stops: [0.0, 0.40, 1.0],
              ),
            ),
          ),

          // Eyebrow tag (top-left, optional)
          // if (banner.tag.isNotEmpty)
          //   Positioned(
          //     top: 16,
          //     left: 16,
          //     child: _OfferTag(label: banner.tag),
          //   ),

          // Bottom content: subtitle + title + CTA
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Text block — expands to fill available width
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // if (banner.subtitle.isNotEmpty) ...[
                      //   Text(
                      //     banner.subtitle,
                      //     maxLines: 1,
                      //     overflow: TextOverflow.ellipsis,
                      //     style: TextStyle(
                      //       fontSize: 11,
                      //       fontWeight: FontWeight.w500,
                      //       color: Colors.white.withOpacity(0.55),
                      //       letterSpacing: 0.04,
                      //     ),
                      //   ),
                      //   const SizedBox(height: 2),
                      // ],
                      if (banner.title.isNotEmpty)
                        Text(
                          banner.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            color: Colors.white,
                            height: 1.15,
                            letterSpacing: 0.01,
                            shadows: const [
                              Shadow(
                                color: Color(0x60000000),
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // CTA button (right-aligned, only when redirect URL exists)
                if (banner.hasRedirectUrl) ...[
                  const SizedBox(width: 12),
                  _BuyOfferButton(
                    onTap: () =>
                        AppDeviceUtility.launchUrl(banner.redirectUrl),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _OfferTag  — eyebrow badge (e.g. "LIMITED TIME", "NEW FEATURE")
// ─────────────────────────────────────────────────────────────────────────────

class _OfferTag extends StatelessWidget {
  const _OfferTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFFFFD700),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFFFFD700),
              letterSpacing: 0.07,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _BuyOfferButton  — gold gradient CTA with press animation
// ─────────────────────────────────────────────────────────────────────────────

class _BuyOfferButton extends StatefulWidget {
  const _BuyOfferButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_BuyOfferButton> createState() => _BuyOfferButtonState();
}

class _BuyOfferButtonState extends State<_BuyOfferButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.bolt_rounded, size: 13, color: Color(0xFF1A1200)),
              SizedBox(width: 5),
              Text(
                'Buy Offer',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1200),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _PremiumOfferShimmerCard  — loading skeleton
// ─────────────────────────────────────────────────────────────────────────────

class _PremiumOfferShimmerCard extends StatelessWidget {
  const _PremiumOfferShimmerCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppShimmer(child: Container(color: AppColors.shimmerBase)),

            // Tag placeholder (top-left)
            Positioned(
              left: 16,
              top: 16,
              child: AppShimmer(
                child: Container(
                  width: 100,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),

            // Bottom content placeholders
            Positioned(
              left: 16,
              right: 110,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Subtitle
                  AppShimmer(
                    child: Container(
                      width: 72,
                      height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Title line 1
                  AppShimmer(
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Title line 2
                  AppShimmer(
                    widthFactor: 0.6,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Button placeholder (bottom-right)
            Positioned(
              right: 16,
              bottom: 16,
              child: AppShimmer(
                child: Container(
                  width: 90,
                  height: 37,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            // Dot indicators placeholder (top-right)
            Positioned(
              right: 16,
              top: 14,
              child: Row(
                children: List.generate(3, (i) {
                  return AppShimmer(
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      width: i == 0 ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}