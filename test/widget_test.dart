
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kuliner_nusantara/screens/login_screen.dart';

void main() {
  testWidgets(
    'Halaman login Kuliner Nusantara tampil',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(
        find.text('KULINER NUSANTARA'),
        findsOneWidget,
      );

      expect(
        find.text('Katalog Kuliner Khas Riau'),
        findsOneWidget,
      );

      expect(
        find.text('MASUK'),
        findsOneWidget,
      );

      expect(
        find.textContaining('admin@kuliner.id'),
        findsOneWidget,
      );
    },
  );
}
