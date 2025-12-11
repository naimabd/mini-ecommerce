import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final int? parentId;
  final int productCount;
  final int? sortOrder;

  const Category({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.parentId,
    this.productCount = 0,
    this.sortOrder,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      parentId: json['parentId'] as int?,
      productCount: json['productCount'] as int? ?? 0,
      sortOrder: json['sortOrder'] as int?,
    );
  }

  @override
  List<Object?> get props => [id, name, description, imageUrl, parentId, productCount, sortOrder];
}
