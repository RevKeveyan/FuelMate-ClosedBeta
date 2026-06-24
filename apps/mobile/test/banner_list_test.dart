import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:carspace_mobile/core/theme/app_theme.dart';
import 'package:carspace_mobile/core/widgets/cs_banner_card.dart';
import 'package:carspace_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('dismisses banner via close button', (tester) async {
    final banners = [
      {'type': 'SAVING_OPPORTUNITY', 'title': 'Savings', 'body': 'Compare stations'},
      {'type': 'BEST_PRICE_NEARBY', 'title': 'Best price', 'body': 'Gulf: 280 AMD'},
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return CsBannerList(
                banners: banners,
                onDismiss: (index) => setState(() => banners.removeAt(index)),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Savings'), findsOneWidget);
    expect(find.text('Best price'), findsOneWidget);

    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();

    expect(find.text('Savings'), findsNothing);
    expect(find.text('Best price'), findsOneWidget);
  });

  testWidgets('dismisses banner via horizontal swipe', (tester) async {
    final banners = [
      {'type': 'SAVING_OPPORTUNITY', 'title': 'Savings', 'body': 'Compare stations'},
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return CsBannerList(
                banners: banners,
                onDismiss: (index) => setState(() => banners.removeAt(index)),
              );
            },
          ),
        ),
      ),
    );

    await tester.drag(find.text('Savings'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Savings'), findsNothing);
  });
}
