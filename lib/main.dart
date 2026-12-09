import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

void main() => runApp(const SkyVerseApp());

class SkyVerseApp extends StatelessWidget {
  const SkyVerseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SkyVerse',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
      );
}
