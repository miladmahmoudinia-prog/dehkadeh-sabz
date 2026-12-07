import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MashRajabApp());
}

class MashRajabApp extends StatelessWidget {
  const MashRajabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کبابی مَش‌رجب',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [
        Locale('fa', 'IR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Vazirmatn',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6B4A),
          primary: const Color(0xFF1B6B4A),
          secondary: const Color(0xFFC83E2B),
          surface: const Color(0xFFFDF6E9),
        ),
      ),
      home: const GameScreen(),
    );
  }
}
