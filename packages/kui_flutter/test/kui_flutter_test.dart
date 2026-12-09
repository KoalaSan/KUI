import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kui_flutter/kui_flutter.dart';

void main() {
  test('KUI metrics are stable per style', () {
    expect(kuiMetrics(KuiStyle.minimal).radius, 12);
    expect(kuiMetrics(KuiStyle.egirl).radius, 8);
    expect(kuiMetrics(KuiStyle.kawaii).radius, 24);
    expect(kuiMetrics(KuiStyle.kawaii).motionScale, 0.85);
  });

  test('KUI light and dark schemes use the style seed', () {
    final light = kuiLightScheme(style: KuiStyle.egirl);
    expect(light.brightness, Brightness.light);
    expect(light.primary, const Color(0xFF7A2C91));
    final dark = kuiDarkScheme(style: KuiStyle.kawaii);
    expect(dark.brightness, Brightness.dark);
    expect(dark.primary, const Color(0xFFFFB0CF));
  });

  test('KUI theme builds a Material 3 theme', () {
    final theme = kuiThemeData(style: KuiStyle.minimal, dark: false);
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, const Color(0xFF315C55));
  });

  testWidgets('KUI color picker renders and opens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KuiColorPicker(
            initialColor: const Color(0xFF7A2C91),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Color de acento'), findsOneWidget);
  });
}