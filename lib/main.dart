
import 'package:face_match_app/screens/splash_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ChildWatchApp());
}

class ChildWatchApp extends StatelessWidget {
  const ChildWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}