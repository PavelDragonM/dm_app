import 'package:flutter/material.dart';
import 'webview_screen.dart'; // или твой WebAppScreen

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Подождать чуть-чуть (имитация загрузки) и перейти в основное приложение
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const WebAppScreen(), // твой главный экран
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          'assets/splash/splash.png', // твой прямоугольный сплэш
          fit: BoxFit.cover,               // во весь экран без полос
        ),
      ),
    );
  }
}
