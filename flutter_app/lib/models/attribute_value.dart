import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class AttributeValue extends Equatable {
  final int id;
  final int attributeTypeId;
  final String? attributeTypeName;
  final String? attributeTypeDisplayName;
  final String value;
  final String displayValue;
  final String? colorCode;
  final int sortOrder;
  final bool isActive;

  const AttributeValue({
    required this.id,
    required this.attributeTypeId,
    this.attributeTypeName,
    this.attributeTypeDisplayName,
    required this.value,
    required this.displayValue,
    this.colorCode,
    this.sortOrder = 0,
    this.isActive = true,
  });

  /// Returns a Color object if colorCode is valid
  Color? get color {
    if (colorCode == null || colorCode!.isEmpty) return null;
    try {
      String hex = colorCode!.replaceFirst('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
    } catch (_) {}
    return null;
  }

  /// Check if this is a color attribute (has valid colorCode)
  bool get isColorAttribute => color != null;

  factory AttributeValue.fromJson(Map<String, dynamic> json) {
    return AttributeValue(
      id: json['id'] as int,
      attributeTypeId: json['attributeTypeId'] as int,
      attributeTypeName: json['attributeTypeName'] as String?,
      attributeTypeDisplayName: json['attributeTypeDisplayName'] as String?,
      value: json['value'] as String,
      displayValue: json['displayValue'] as String,
      colorCode: json['colorCode'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attributeTypeId': attributeTypeId,
      'attributeTypeName': attributeTypeName,
      'attributeTypeDisplayName': attributeTypeDisplayName,
      'value': value,
      'displayValue': displayValue,
      'colorCode': colorCode,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
        id,
        attributeTypeId,
        attributeTypeName,
        attributeTypeDisplayName,
        value,
        displayValue,
        colorCode,
        sortOrder,
        isActive,
      ];
}
