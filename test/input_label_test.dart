import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/core/theme/lumina_theme.dart';

void main() {
  for (final theme in [LuminaTheme.lightTheme, LuminaTheme.darkTheme]) {
    testWidgets('field label stays inside, ${theme.brightness.name}',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Center(
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Amount',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      final field = tester.getRect(find.byType(TextField));
      final label = tester.getRect(find.text('Amount'));
      expect(label.top, greaterThan(field.top));
    });
  }
}
