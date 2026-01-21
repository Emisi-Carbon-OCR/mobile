import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:carbonscan/features/auth/view/login_page.dart';

void main() {
  testWidgets('LoginPage tampil dengan benar', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginPage(),
        ),
      ),
    );

    // Cek judul / teks utama
    expect(find.text('Login'), findsOneWidget);

    // Cek input email & password
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
