import 'package:flutter_test/flutter_test.dart';
import 'package:fuelmate_mobile/features/stations/providers/stations_provider.dart';

void main() {
  test('StationListItem parses json', () {
    final item = StationListItem.fromJson({
      'id': '1',
      'name': 'Test Station',
      'address': 'Test Address',
      'latitude': 40.17,
      'longitude': 44.50,
      'distanceM': 500,
      'avgRating': 4.5,
      'prices': [{'fuelCode': 'AI-95', 'price': 470}],
    });

    expect(item.name, 'Test Station');
    expect(item.prices.first.price, 470);
  });
}
