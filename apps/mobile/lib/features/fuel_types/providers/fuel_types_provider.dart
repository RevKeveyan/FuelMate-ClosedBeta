import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_provider.dart';

class FuelTypeItem {
  FuelTypeItem({required this.id, required this.code, required this.nameEn, required this.unit});

  factory FuelTypeItem.fromJson(Map<String, dynamic> json) {
    return FuelTypeItem(
      id: json['id'] as String,
      code: json['code'] as String,
      nameEn: json['nameEn'] as String,
      unit: json['unit'] as String? ?? 'liter',
    );
  }

  final String id;
  final String code;
  final String nameEn;
  final String unit;
}

final fuelTypesProvider = FutureProvider<List<FuelTypeItem>>((ref) async {
  final response = await ref.read(dioProvider).get('/fuel-types');
  final list = response.data as List<dynamic>;
  return list.map((e) => FuelTypeItem.fromJson(e as Map<String, dynamic>)).toList();
});
