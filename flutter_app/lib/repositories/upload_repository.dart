import 'dart:io';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'api_service.dart';

enum UploadType { product, category, brand, variant, banner }

class UploadRepository {
  final ApiService _apiService;

  UploadRepository(this._apiService);

  String _getEndpoint(UploadType type) {
    switch (type) {
      case UploadType.product:
        return ApiConfig.uploadProduct;
      case UploadType.category:
        return ApiConfig.uploadCategory;
      case UploadType.brand:
        return ApiConfig.uploadBrand;
      case UploadType.variant:
        return ApiConfig.uploadVariant;
      case UploadType.banner:
        return ApiConfig.uploadBanner;
    }
  }

  Future<String> uploadImage(File file, UploadType type) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      });

      final endpoint = _getEndpoint(type);
      final response = await _apiService.uploadFile(endpoint, formData);

      if (response.data != null && response.data['url'] != null) {
        return response.data['url'] as String;
      }

      throw Exception('Upload failed: No URL returned');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['error'] != null) {
        throw Exception(data['error']);
      }
      throw Exception('Failed to upload image: ${e.message}');
    }
  }

  Future<void> deleteImage(String url) async {
    try {
      await _apiService.delete('${ApiConfig.uploadDelete}?url=$url');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['error'] != null) {
        throw Exception(data['error']);
      }
      throw Exception('Failed to delete image: ${e.message}');
    }
  }
}
