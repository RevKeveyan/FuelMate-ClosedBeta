import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:carspace_mobile/features/stations/widgets/station_list_tile.dart';
import 'package:carspace_mobile/features/stations/providers/stations_provider.dart';
import 'package:carspace_mobile/l10n/app_localizations.dart';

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
      reviewCount: 12,
      brand: 'CarSpace',
      prices: [
        StationPrice(
          fuelCode: 'AI-95',
          price: 475,
          reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StationListTile(
            station: station,
            selectedFuelType: 'AI-95',
            selectedBrand: null,
            onTap: () {},
            onOpenDetail: () {},
          ),
        ),
      ),
    );

    expect(find.text('Yerevan Center Fuel 1'), findsOneWidget);
    expect(find.textContaining('475'), findsOneWidget);
  });

  testWidgets('station list tile hides price when fuel not selected', (tester) async {
    final station = StationListItem(
      id: '1',
      name: 'Gulf Yerevan Central',
      address: 'Tigran Mets 15',
      latitude: 40.17,
      longitude: 44.50,
      distanceM: 1200,
      avgRating: 4.2,
      reviewCount: 5,
      brand: 'Gulf',
      prices: [StationPrice(fuelCode: 'LPG', price: 280)],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StationListTile(
            station: station,
            selectedFuelType: null,
            selectedBrand: null,
            onTap: () {},
            onOpenDetail: () {},
          ),
        ),
      ),
    );

    expect(find.text('Gulf Yerevan Central'), findsOneWidget);
    expect(find.textContaining('280'), findsNothing);
  });
}
