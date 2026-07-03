import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moj_asystent_zdrowia/main.dart';

void main() {
  //test do przycisku dodawania leku
  testWidgets('Kliknięcie przycisku dodawania leku otwiera okno dialogowe', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    //przycisk dodawania leku
    expect(find.byIcon(Icons.add), findsOneWidget);

    //symulacja kliknięcia
    await tester.tap(find.byIcon(Icons.add));
    //czekanie aż okno zostanie całkowicie wyświetlone
    await tester.pumpAndSettle();

    //sprawdzenie, czy pojawiło się okno
    expect(find.text('Dodaj lek'), findsOneWidget);
    expect(find.text('Nazwa leku'), findsOneWidget);
  });
}
