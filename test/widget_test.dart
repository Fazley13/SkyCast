
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/main.dart';

void main() {
  testWidgets('SkyCast app launches with correct configuration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SkyCastApp());

    final app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.title, 'SkyCast');
    expect(app.debugShowCheckedModeBanner, false);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
