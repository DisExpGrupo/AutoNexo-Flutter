import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:autonexoowner/main.dart' as app;

class TestHelper {
  static Future<void> setupApp() async {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  }

  static Future<void> launchApp(WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }

  static Future<void> login(WidgetTester tester, {String email = 'owner@gmail.com', String password = 'Password123!'}) async {
    await launchApp(tester);
    
    // Check if we are on the login page by looking for the "Login" text or email field
    final emailField = find.byType(TextFormField).first;
    if (emailField.evaluate().isNotEmpty) {
      final passwordField = find.byType(TextFormField).last;
      
      await tester.enterText(emailField, email);
      await tester.pumpAndSettle();
      
      await tester.enterText(passwordField, password);
      await tester.pumpAndSettle();
      
      // Tap the login button, which is usually an ElevatedButton containing 'Login'
      final loginBtn = find.widgetWithText(ElevatedButton, 'Login');
      if (loginBtn.evaluate().isNotEmpty) {
        await tester.tap(loginBtn.first);
        await tester.pumpAndSettle(const Duration(seconds: 5)); // Wait for API response and navigation
      }
    }
  }

  static Future<void> navigateToBottomTab(WidgetTester tester, int index) async {
    // Usually BottomNavigationBar or NavigationBar is used
    final bottomNav = find.byType(BottomNavigationBar);
    if (bottomNav.evaluate().isNotEmpty) {
      final icons = find.descendant(of: bottomNav, matching: find.byType(Icon));
      if (icons.evaluate().length > index) {
        await tester.tap(icons.at(index));
        await tester.pumpAndSettle();
      }
    }
  }
}
