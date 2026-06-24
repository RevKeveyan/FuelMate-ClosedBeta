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
    required this.reviewCount,
    required this.brand,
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
      reviewCount: json['reviewCount'] as int? ?? 0,
      brand: json['brand'] as String?,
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
  final int reviewCount;
  final String? brand;
  final List<StationPrice> prices;

  StationPrice? priceForFuel(String fuelCode) {
    for (final price in prices) {
      if (price.fuelCode == fuelCode) return price;
    }
    return null;
  }
}

class StationPrice {
  StationPrice({
    required this.fuelCode,
    required this.price,
    this.reportedAt,
    this.isStale = false,
    this.trustStatus,
    this.freshUntil,
  });

  factory StationPrice.fromJson(Map<String, dynamic> json) {
    DateTime? reportedAt;
    final rawReportedAt = json['reportedAt'];
    if (rawReportedAt is String) {
      reportedAt = DateTime.tryParse(rawReportedAt);
    }
    DateTime? freshUntil;
    final rawFreshUntil = json['freshUntil'];
    if (rawFreshUntil is String) {
      freshUntil = DateTime.tryParse(rawFreshUntil);
    }
    return StationPrice(
      fuelCode: json['fuelCode'] as String,
      price: (json['price'] as num).toDouble(),
      reportedAt: reportedAt,
      isStale: json['isStale'] as bool? ?? false,
      trustStatus: json['trustStatus'] as String?,
      freshUntil: freshUntil,
    );
  }

  final String fuelCode;
  final double price;
  final DateTime? reportedAt;
  final bool isStale;
  final String? trustStatus;
  final DateTime? freshUntil;

  bool get isMissing => trustStatus == 'missing';
  bool get needsUpdate => isStale || trustStatus == 'stale' || trustStatus == 'missing';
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

  Future<void> loadNearby({
    required double lat,
    required double lng,
    String? fuelType,
    String? brand,
    int radius = 5000,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _dio.get('/stations', queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radius,
        if (fuelType != null) 'fuelType': fuelType,
        if (brand != null) 'brand': brand,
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

final selectedFuelTypeProvider = StateProvider<String?>((_) => null);
final selectedBrandProvider = StateProvider<String?>((_) => null);
final stationListPanelOpenProvider = StateProvider<bool>((_) => true);
