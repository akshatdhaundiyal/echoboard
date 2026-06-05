import 'package:flutter/material.dart';
import 'package:echoboard/core/theme/app_theme.dart';
import 'package:echoboard/features/soundboard/presentation/views/home_page.dart';

class EchoBoardApp extends StatelessWidget {
  const EchoBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EchoBoard',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}
