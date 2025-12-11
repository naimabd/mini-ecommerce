import 'package:equatable/equatable.dart';
import 'attribute_value.dart';

class AttributeType extends Equatable {
  final int id;
  final String name;
  final String displayName;
  final int sortOrder;
  final bool isActive;
  final List<AttributeValue> values;

  const AttributeType({
    required this.id,
    required this.name,
    required this.displayName,
    this.sortOrder = 0,
    this.isActive = true,
    this.values = const [],
  });

  factory AttributeType.fromJson(Map<String, dynamic> json) {
    return AttributeType(
      id: json['id'] as int,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      values: json['values'] != null
          ? (json['values'] as List)
              .map((v) => AttributeValue.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'values': values.map((v) => v.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [id, name, displayName, sortOrder, isActive, values];
}
