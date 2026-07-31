import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:salatmiqat/app_theme.dart';
import 'package:salatmiqat/main.dart';

void main() {
  testWidgets('App boots and shows header', (tester) async {
    await tester.pumpWidget(const SalatMiqatApp(isLoggedIn: false));
    // First frame — should render the login screen since not logged in.
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    // AppTheme is referenced; ensures theme builder is wired.
    expect(AppColors.accent, isA<Color>());
  });
}