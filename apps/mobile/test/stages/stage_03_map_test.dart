import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuelmate_mobile/features/stations/providers/stations_provider.dart';
import '../helpers/mock_dio.dart';

void main() {
  test('StationsNotifier loads nearby stations from API', () async {
    final dio = createMockDio({
      'GET /stations': (options) async => jsonResponse(options, [
        {
          'id': 'station-1',
          'name': 'Yerevan Center Fuel 1',
          'address': 'Amiryan 1',
          'latitude': 40.1772,
          'longitude': 44.5035,
          'distanceM': 100,
          'avgRating': 4.5,
          'prices': [{'fuelCode': 'AI-95', 'price': 470}],
        },
      ]),
    });

    final notifier = StationsNotifier(dio);
    await notifier.loadNearby(lat: 40.1772, lng: 44.5035, fuelType: 'AI-95');

    expect(notifier.state.isLoading, false);
    expect(notifier.state.stations.length, 1);
    expect(notifier.state.stations.first.name, 'Yerevan Center Fuel 1');
    expect(notifier.state.stations.first.prices.first.fuelCode, 'AI-95');
  });

  test('StationsNotifier shows loading then error on failure', () async {
    final dio = createMockDio({});
    final notifier = StationsNotifier(dio);
    await notifier.loadNearby(lat: 40.1772, lng: 44.5035);

    expect(notifier.state.isLoading, false);
    expect(notifier.state.error, isNotNull);
    expect(notifier.state.stations, isEmpty);
  });

  test('filter chip fuel type is passed to API query', () async {
    String? capturedFuelType;
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api/v1'));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        capturedFuelType = options.queryParameters['fuelType'] as String?;
        handler.resolve(Response(
          requestOptions: options,
          data: [],
        ));
      },
    ));

    final notifier = StationsNotifier(dio);
    await notifier.loadNearby(lat: 40.1772, lng: 44.5035, fuelType: 'DIESEL');

    expect(capturedFuelType, 'DIESEL');
    expect(notifier.state.stations, isEmpty);
  });
}
