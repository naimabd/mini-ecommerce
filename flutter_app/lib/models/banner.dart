import 'package:equatable/equatable.dart';

enum BannerLinkType { none, product, category, brand, url }

class Banner extends Equatable {
  final int id;
  final String? title;
  final String? subtitle;
  final String? imageUrl;
  final String? backgroundColor;
  final String? textColor;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const Banner({
    required this.id,
    this.title,
    this.subtitle,
    this.imageUrl,
    this.backgroundColor,
    this.textColor,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] as int,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      imageUrl: json['imageUrl'] as String?,
      backgroundColor: json['backgroundColor'] as String?,
      textColor: json['textColor'] as String?,
      linkType: _parseLinkType(json['linkType'] as String?),
      linkValue: json['linkValue'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
    );
  }

  static BannerLinkType _parseLinkType(String? type) {
    switch (type?.toUpperCase()) {
      case 'PRODUCT':
        return BannerLinkType.product;
      case 'CATEGORY':
        return BannerLinkType.category;
      case 'BRAND':
        return BannerLinkType.brand;
      case 'URL':
        return BannerLinkType.url;
      default:
        return BannerLinkType.none;
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        imageUrl,
        backgroundColor,
        textColor,
        linkType,
        linkValue,
        sortOrder,
        isActive,
        startDate,
        endDate,
      ];
}
