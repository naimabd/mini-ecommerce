import 'package:flutter/foundation.dart';
import '../models/attribute_type.dart';
import '../models/attribute_value.dart';
import '../repositories/attribute_repository.dart';

class AttributeProvider extends ChangeNotifier {
  final AttributeRepository _attributeRepository;

  List<AttributeType> _attributeTypes = [];
  Map<int, List<AttributeValue>> _valuesByType = {};
  bool _isLoading = false;
  String? _error;

  AttributeProvider(this._attributeRepository);

  List<AttributeType> get attributeTypes => List.unmodifiable(_attributeTypes);
  Map<int, List<AttributeValue>> get valuesByType => Map.unmodifiable(_valuesByType);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get values for a specific attribute type
  List<AttributeValue> getValuesForType(int typeId) {
    return _valuesByType[typeId] ?? [];
  }

  /// Load all attribute types
  Future<void> loadAttributeTypes({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && _attributeTypes.isNotEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _attributeTypes = await _attributeRepository.getAttributeTypes();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load values for a specific attribute type
  Future<void> loadValuesForType(int typeId, {bool refresh = false}) async {
    if (!refresh && _valuesByType.containsKey(typeId)) return;

    try {
      final values = await _attributeRepository.getValuesByType(typeId);
      _valuesByType[typeId] = values;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load values for all attribute types
  Future<void> loadAllValues() async {
    for (final type in _attributeTypes) {
      await loadValuesForType(type.id);
    }
  }

  // ============== Attribute Type CRUD ==============

  Future<AttributeType?> createAttributeType({
    required String name,
    required String displayName,
    int sortOrder = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attributeType = await _attributeRepository.createAttributeType(
        name: name,
        displayName: displayName,
        sortOrder: sortOrder,
      );
      _attributeTypes.add(attributeType);
      _isLoading = false;
      notifyListeners();
      return attributeType;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<AttributeType?> updateAttributeType({
    required int id,
    required String name,
    required String displayName,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attributeType = await _attributeRepository.updateAttributeType(
        id: id,
        name: name,
        displayName: displayName,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      final index = _attributeTypes.indexWhere((t) => t.id == id);
      if (index != -1) {
        _attributeTypes[index] = attributeType;
      }
      _isLoading = false;
      notifyListeners();
      return attributeType;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteAttributeType(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _attributeRepository.deleteAttributeType(id);
      _attributeTypes.removeWhere((t) => t.id == id);
      _valuesByType.remove(id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============== Attribute Value CRUD ==============

  Future<AttributeValue?> createAttributeValue({
    required int attributeTypeId,
    required String value,
    required String displayValue,
    String? colorCode,
    int sortOrder = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attributeValue = await _attributeRepository.createAttributeValue(
        attributeTypeId: attributeTypeId,
        value: value,
        displayValue: displayValue,
        colorCode: colorCode,
        sortOrder: sortOrder,
      );

      // Add to cache
      if (_valuesByType.containsKey(attributeTypeId)) {
        _valuesByType[attributeTypeId]!.add(attributeValue);
      } else {
        _valuesByType[attributeTypeId] = [attributeValue];
      }

      _isLoading = false;
      notifyListeners();
      return attributeValue;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<List<AttributeValue>?> createAttributeValuesBulk({
    required int typeId,
    required List<Map<String, dynamic>> values,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attributeValues = await _attributeRepository.createAttributeValuesBulk(
        typeId: typeId,
        values: values,
      );

      // Add to cache
      if (_valuesByType.containsKey(typeId)) {
        _valuesByType[typeId]!.addAll(attributeValues);
      } else {
        _valuesByType[typeId] = attributeValues;
      }

      _isLoading = false;
      notifyListeners();
      return attributeValues;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<AttributeValue?> updateAttributeValue({
    required int id,
    required int attributeTypeId,
    required String value,
    required String displayValue,
    String? colorCode,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attributeValue = await _attributeRepository.updateAttributeValue(
        id: id,
        attributeTypeId: attributeTypeId,
        value: value,
        displayValue: displayValue,
        colorCode: colorCode,
        sortOrder: sortOrder,
        isActive: isActive,
      );

      // Update cache
      if (_valuesByType.containsKey(attributeTypeId)) {
        final index = _valuesByType[attributeTypeId]!.indexWhere((v) => v.id == id);
        if (index != -1) {
          _valuesByType[attributeTypeId]![index] = attributeValue;
        }
      }

      _isLoading = false;
      notifyListeners();
      return attributeValue;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteAttributeValue(int id, int attributeTypeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _attributeRepository.deleteAttributeValue(id);

      // Remove from cache
      if (_valuesByType.containsKey(attributeTypeId)) {
        _valuesByType[attributeTypeId]!.removeWhere((v) => v.id == id);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
