import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/attribute_type.dart';
import '../models/attribute_value.dart';
import 'api_service.dart';

class AttributeRepository {
  final ApiService _apiService;

  AttributeRepository(this._apiService);

  // ============== Attribute Types ==============

  Future<List<AttributeType>> getAttributeTypes() async {
    try {
      final response = await _apiService.get(ApiConfig.attributeTypes);
      return (response.data as List)
          .map((e) => AttributeType.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeType> getAttributeType(int id) async {
    try {
      final response = await _apiService.get('${ApiConfig.attributeTypes}/$id');
      return AttributeType.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeType> createAttributeType({
    required String name,
    required String displayName,
    int sortOrder = 0,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.attributeTypes,
        data: {
          'name': name,
          'displayName': displayName,
          'sortOrder': sortOrder,
          'isActive': true,
        },
      );
      return AttributeType.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeType> updateAttributeType({
    required int id,
    required String name,
    required String displayName,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.attributeTypes}/$id',
        data: {
          'name': name,
          'displayName': displayName,
          'sortOrder': sortOrder,
          'isActive': isActive,
        },
      );
      return AttributeType.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAttributeType(int id) async {
    try {
      await _apiService.delete('${ApiConfig.attributeTypes}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============== Attribute Values ==============

  Future<List<AttributeValue>> getValuesByType(int typeId) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.attributeTypes}/$typeId/values',
      );
      return (response.data as List)
          .map((e) => AttributeValue.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeValue> getAttributeValue(int id) async {
    try {
      final response = await _apiService.get('${ApiConfig.attributeValues}/$id');
      return AttributeValue.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeValue> createAttributeValue({
    required int attributeTypeId,
    required String value,
    required String displayValue,
    String? colorCode,
    int sortOrder = 0,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.attributeValues,
        data: {
          'attributeTypeId': attributeTypeId,
          'value': value,
          'displayValue': displayValue,
          'colorCode': colorCode,
          'sortOrder': sortOrder,
          'isActive': true,
        },
      );
      return AttributeValue.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<AttributeValue>> createAttributeValuesBulk({
    required int typeId,
    required List<Map<String, dynamic>> values,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConfig.attributeTypes}/$typeId/values/bulk',
        data: values,
      );
      return (response.data as List)
          .map((e) => AttributeValue.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AttributeValue> updateAttributeValue({
    required int id,
    required int attributeTypeId,
    required String value,
    required String displayValue,
    String? colorCode,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.attributeValues}/$id',
        data: {
          'attributeTypeId': attributeTypeId,
          'value': value,
          'displayValue': displayValue,
          'colorCode': colorCode,
          'sortOrder': sortOrder,
          'isActive': isActive,
        },
      );
      return AttributeValue.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAttributeValue(int id) async {
    try {
      await _apiService.delete('${ApiConfig.attributeValues}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
    }
    return 'Failed to load attributes';
  }
}
