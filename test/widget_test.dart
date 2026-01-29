// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eco_congo_app/main.dart';
import 'package:eco_congo_app/providers/index.dart';

void main() {
  testWidgets('ECO CONGO app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => SignalementProvider()),
          ChangeNotifierProvider(create: (_) => EducationProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ],
        child: const EcoCongoApp(),
      ),
    );

    // Verify that splash screen is displayed
    expect(find.text('ECO CONGO'), findsOneWidget);
    
    // Wait for navigation to auth screen
    await tester.pumpAndSettle();
    
    // Verify that auth screen is displayed
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Inscription'), findsOneWidget);
  });
}
