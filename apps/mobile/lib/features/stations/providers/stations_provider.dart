import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/network/dio_provider.dart';

class StationListItem {
  StationListItem({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceM,
    required this.avgRating,
    required this.prices,
  });

  factory StationListItem.fromJson(Map<String, dynamic> json) {
    return StationListItem(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      distanceM: json['distanceM'] as int? ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0,
      prices: (json['prices'] as List<dynamic>?)
              ?.map((p) => StationPrice.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int distanceM;
  final double avgRating;
  final List<StationPrice> prices;
}

class StationPrice {
  StationPrice({required this.fuelCode, required this.price});

  factory StationPrice.fromJson(Map<String, dynamic> json) {
    return StationPrice(
      fuelCode: json['fuelCode'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  final String fuelCode;
  final double price;
}

class StationsState {
  const StationsState({this.stations = const [], this.isLoading = false, this.error});

  final List<StationListItem> stations;
  final bool isLoading;
  final String? error;

  StationsState copyWith({List<StationListItem>? stations, bool? isLoading, String? error}) {
    return StationsState(
      stations: stations ?? this.stations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class StationsNotifier extends StateNotifier<StationsState> {
  StationsNotifier(this._dio) : super(const StationsState());

  final Dio _dio;

  Future<void> loadNearby({required double lat, required double lng, String? fuelType}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _dio.get('/stations', queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': 5000,
        if (fuelType != null) 'fuelType': fuelType,
      });
      final list = (response.data as List<dynamic>)
          .map((e) => StationListItem.fromJson(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(stations: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final stationsProvider = StateNotifierProvider<StationsNotifier, StationsState>((ref) {
  return StationsNotifier(ref.watch(dioProvider));
});

final selectedFuelTypeProvider = StateProvider<String?>((_) => 'AI-95');
