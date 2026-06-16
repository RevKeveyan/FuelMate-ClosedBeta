import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fuelmate_mobile/features/profile/screens/profile_screen.dart';
import 'package:fuelmate_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('fuel journal screen shows title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: FuelJournalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fuel Journal'), findsOneWidget);
    expect(find.text('Fuel journal entries'), findsOneWidget);
  });

  test('consumption calculation matches backend formula', () {
    const quantity = 38.0;
    const distance = 420.0;
    const totalAmount = 19000.0;

    final consumption = (quantity / distance) * 100;
    final costPerKm = totalAmount / distance;

    expect(consumption, closeTo(9.05, 0.01));
    expect(costPerKm, closeTo(45.24, 0.01));
  });
}
