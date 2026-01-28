import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:carbonscan/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Alur aplikasi berjalan dengan baik', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Pastikan aplikasi berhasil dijalankan
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
