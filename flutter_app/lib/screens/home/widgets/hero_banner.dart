import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/product_provider.dart';
import '../../../models/banner.dart' as models;
import '../../../widgets/network_image_or_svg.dart';

/// Hero banner carousel widget for the home screen
class HeroBanner extends StatefulWidget {
  const HeroBanner({super.key});

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  int _currentBanner = 0;

  Color _parseColor(String? colorStr, Color defaultColor) {
    if (colorStr == null || !colorStr.startsWith('#')) return defaultColor;
    try {
      final hex = colorStr.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (e) {
      return defaultColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final banners = provider.banners;

        if (banners.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            CarouselSlider.builder(
              itemCount: banners.length,
              options: CarouselOptions(
                height: 180,
                viewportFraction: 0.92,
                enlargeCenterPage: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 5),
                onPageChanged: (index, reason) {
                  setState(() => _currentBanner = index);
                },
              ),
              itemBuilder: (context, index, realIndex) {
                final banner = banners[index];
                return _buildBannerItem(banner);
              },
            ),
            const SizedBox(height: 12),
            // Dots indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _currentBanner == index ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentBanner == index
                        ? AppColors.accent
                        : AppColors.accent.withAlpha(77),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBannerItem(models.Banner banner) {
    final bgColor = _parseColor(banner.backgroundColor, AppColors.accent);
    final textColor = _parseColor(banner.textColor, Colors.white);

    void handleBannerTap() {
      final provider = context.read<ProductProvider>();
      if (banner.linkType == models.BannerLinkType.category) {
        if (banner.linkValue != null) {
          final categoryId = int.tryParse(banner.linkValue!);
          if (categoryId != null) {
            provider.setCategoryById(categoryId);
          }
        }
        context.go('/categories');
      } else if (banner.linkType == models.BannerLinkType.brand) {
        if (banner.linkValue != null) {
          final brandId = int.tryParse(banner.linkValue!);
          if (brandId != null) {
            provider.setBrandById(brandId);
          }
        }
        context.go('/categories');
      } else if (banner.linkType == models.BannerLinkType.product && banner.linkValue != null) {
        context.go('/product/${banner.linkValue}');
      }
    }

    return GestureDetector(
      onTap: banner.linkType != models.BannerLinkType.none ? handleBannerTap : null,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgColor, bgColor.withAlpha(180)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Stack(
          children: [
            if (banner.imageUrl != null)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: NetworkImageOrSvg(
                    url: banner.imageUrl!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                Icons.shopping_bag_rounded,
                size: 150,
                color: Colors.white.withAlpha(26),
              ),
            ),
            // Gradient shadow overlay for text readability
            if (banner.title != null || banner.subtitle != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 120,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(AppRadius.lg),
                      bottomRight: Radius.circular(AppRadius.lg),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withAlpha(150),
                      ],
                    ),
                  ),
                ),
              ),
            // Text overlay
            if (banner.title != null || banner.subtitle != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    if (banner.title != null)
                      Text(
                        banner.title!,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  offset: const Offset(0, 2),
                                  blurRadius: 6,
                                  color: bgColor.withAlpha(180),
                                ),
                                Shadow(
                                  offset: const Offset(0, 1),
                                  blurRadius: 3,
                                  color: Colors.black.withAlpha(60),
                                ),
                              ],
                            ),
                      ),
                    if (banner.subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        banner.subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: textColor.withAlpha(230),
                              shadows: [
                                Shadow(
                                  offset: const Offset(0, 1),
                                  blurRadius: 4,
                                  color: bgColor.withAlpha(150),
                                ),
                                Shadow(
                                  offset: const Offset(0, 1),
                                  blurRadius: 2,
                                  color: Colors.black.withAlpha(40),
                                ),
                              ],
                            ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
