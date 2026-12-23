import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rased/main.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const RasedApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
