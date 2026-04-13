import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab5/main.dart'; // Переконайтеся, що шлях до вашого файлу вірний

void main() {
  // --- Група 1: Юніт-тести для логіки валідації ---
  group('Validation Logic Tests', () {
    test('validates correct email format', () {
      expect(validateEmail('test@example.com'), true);
      expect(validateEmail('wrong@'), false);
    });

    test('validates password length', () {
      expect(validatePassword('123456'), true);
      expect(validatePassword('123'), false);
    });
  });

  // --- Група 2: Віджет-тести для UI ---
  testWidgets('Login Screen UI Test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final emailField = find.byType(TextField).at(0);
    final passwordField = find.byType(TextField).at(1);
    final loginButton = find.byType(ElevatedButton);

    await tester.enterText(emailField, 'invalid-email');
    await tester.tap(loginButton);
    await tester.pump(); 
    expect(find.text('Invalid email format'), findsOneWidget);

    await tester.enterText(emailField, 'test@mail.com');
    await tester.enterText(passwordField, '12345');
    await tester.tap(loginButton);
    await tester.pump();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    await tester.enterText(emailField, 'test@mail.com');
    await tester.enterText(passwordField, '123456');
    await tester.tap(loginButton);
    await tester.pump();
    expect(find.text('Login successful!'), findsOneWidget);

    await tester.drag(find.byType(Slider), const Offset(100.0, 0.0));
    await tester.pump();
  });
}