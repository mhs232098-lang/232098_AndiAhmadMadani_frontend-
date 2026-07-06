// PATH: test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Pastikan import ini sesuai dengan nama package proyek Anda
import 'package:flutter_application_akhir/main.dart';

void main() {
  testWidgets('Counter value smoke test', (WidgetTester tester) async {
    // PERBAIKAN: Tambahkan parameter isLoggedIn: false di sini
    await tester.pumpWidget(const MyApp(isLoggedIn: false));

    // Logika test bawaan Flutter (bisa dibiarkan atau disesuaikan nanti)
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}