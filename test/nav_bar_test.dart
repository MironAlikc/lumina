import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/core/constants/app_tabs.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/theme/lumina_theme.dart';
import 'package:lumina/core/widgets/lumina_nav_bar_widget.dart';
import 'package:lumina/l10n/app_localizations.dart';

void main() {
  testWidgets('icons have no captions but keep names for screen readers',
      (tester) async {
    final semantics = tester.ensureSemantics();
    AppTab? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: LuminaTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LuminaNavBarWidget(
            activeTab: AppTab.dashboard,
            onTabSelected: (tab) => selected = tab,
            onAddPressed: () {},
          ),
        ),
      ),
    );

    expect(find.byType(Text), findsNothing);
    await tester.tap(find.bySemanticsLabel('History'));
    expect(selected, AppTab.history);
    semantics.dispose();
  });

  testWidgets('the bar stays clear of system navigation', (tester) async {
    Future<double> gap(double inset) async {
      late double result;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(padding: EdgeInsets.only(bottom: inset)),
          child: Builder(
            builder: (context) {
              result = LuminaDimensions.navBarGap(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    expect(await gap(0), 16, reason: 'phone with a home button');
    expect(await gap(24), 16, reason: 'Android gestures');
    expect(await gap(34), 20, reason: 'iPhone home indicator');
    expect(await gap(48), greaterThan(48), reason: 'Android buttons');
  });
}
