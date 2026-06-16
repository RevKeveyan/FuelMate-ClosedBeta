import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fuelmate_mobile/features/stations/widgets/station_list_tile.dart';
import 'package:fuelmate_mobile/features/stations/providers/stations_provider.dart';

void main() {
  testWidgets('station list tile shows station name', (tester) async {
    final station = StationListItem(
      id: '1',
      name: 'Yerevan Center Fuel 1',
      address: 'Amiryan 1',
      latitude: 40.17,
      longitude: 44.50,
      distanceM: 1200,
      avgRating: 4.2,
      prices: [StationPrice(fuelCode: 'AI-95', price: 475)],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StationListTile(station: station, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Yerevan Center Fuel 1'), findsOneWidget);
    expect(find.textContaining('AI-95'), findsOneWidget);
  });
}
