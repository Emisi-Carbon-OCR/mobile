import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbonscan/features/profile/view/profile_page.dart';

void main() {
  testWidgets('ProfilePage bisa ditampilkan', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );

    expect(find.byType(ProfilePage), findsOneWidget);
  });
}
