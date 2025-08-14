// test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_flutter/main.dart';
import 'package:weather_app_flutter/screens/splash_screen.dart';
import 'package:weather_app_flutter/screens/login_screen.dart';

void main() {
  testWidgets('Aplikasi dimulai dengan Splash Screen', (WidgetTester tester) async {
    // Bangun aplikasi dan picu bingkai.
    await tester.pumpWidget(const MyApp());

    // Verifikasi bahwa Splash Screen ditampilkan.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Weather App'), findsOneWidget);
  });

  testWidgets('Splash Screen menavigasi ke Login Screen', (WidgetTester tester) async {
    // Bangun aplikasi dan picu bingkai.
    await tester.pumpWidget(const MyApp());

    // Tunggu durasi splash screen selesai (3 detik).
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verifikasi bahwa Splash Screen tidak lagi ditampilkan.
    expect(find.byType(SplashScreen), findsNothing);
    // Verifikasi bahwa Login Screen ditampilkan.
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}