import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradproject/main.dart';
import 'package:gradproject/screens/login_screen.dart';

void main() {
  testWidgets('Login screen has all required elements', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const HealthCommunicationApp());

    // Verify headline
    expect(find.text('Welcome'), findsOneWidget);

    // Verify subheading
    expect(find.text('LOGIN TO YOUR ACCOUNT'), findsOneWidget);

    // Verify email field
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.text('name@hscs.com'), findsOneWidget);

    // Verify password field
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);

    // Verify FORGOT PASSWORD link
    expect(find.text('FORGOT PASSWORD?'), findsOneWidget);

    // Verify LOGIN button
    expect(find.widgetWithText(ElevatedButton, 'LOGIN'), findsOneWidget);

    // Verify sign up link
    expect(find.text('Don\'t have an account? '), findsOneWidget);
    expect(find.text('Sign up as an authorized member'), findsOneWidget);

    // Verify END-TO-END ENCRYPTED badge
    expect(find.text('END-TO-END ENCRYPTED'), findsOneWidget);
  });

  testWidgets('Email validation shows error for invalid email', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthCommunicationApp());

    // Find the login button
    final loginButton = find.widgetWithText(ElevatedButton, 'LOGIN');

    // Tap login without entering anything
    await tester.tap(loginButton);
    await tester.pump();

    // Should show validation error
    expect(find.text('Please enter your email'), findsOneWidget);
  });

  testWidgets('Password validation shows error for short password', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthCommunicationApp());

    // Enter invalid email format
    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'test@test.com');

    // Enter short password
    await tester.enterText(find.widgetWithText(TextField, 'Password'), '123');

    // Tap login
    final loginButton = find.widgetWithText(ElevatedButton, 'LOGIN');
    await tester.tap(loginButton);
    await tester.pump();

    // Should show password validation error
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });
}