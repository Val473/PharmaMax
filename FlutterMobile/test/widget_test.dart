import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_1/main.dart';

void main() {
  testWidgets('Test app PharmaMax', (WidgetTester tester) async {
    await tester.pumpWidget(PharmaMaxApp());

    expect(find.text('PharmaMax'), findsOneWidget);
  });
}