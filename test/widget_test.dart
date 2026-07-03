// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moj_asystent_zdrowia/main.dart';

void main() {
  testWidgets('Kliknięcie przycisku dodawania leku otwiera okno dialogowe', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Przycisk dodawania leku
    expect(find.byIcon(Icons.add), findsOneWidget);

    // Kliknięcie
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Sprawdzenie, czy pojawiło się okno
    expect(find.text('Dodaj lek'), findsOneWidget);
    expect(find.text('Nazwa leku'), findsOneWidget);
  });
}
