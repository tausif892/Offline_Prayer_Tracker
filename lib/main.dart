import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timer/Screens/homePage.dart';
import 'package:timer/Services/prayer_widget_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  if (Platform.isAndroid) {
    PrayerWidgetService.fetchAndPush().ignore();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prayer Times',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D3B2E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4A843),
          secondary: Color(0xFF2E7D52),
          surface: Color(0xFF122D23),
        ),
        fontFamily: 'sans-serif',
      ),
      home: HomePage(),
    );
  }
}
