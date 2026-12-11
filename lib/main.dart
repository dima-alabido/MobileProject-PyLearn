

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'app_theme.dart';
import 'auth/welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await AppTheme.load();

  runApp(const PyLearnApp());
}

class PyLearnApp extends StatelessWidget {
  const PyLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PyLearn',
          themeMode: themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F9FC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF3989E8),
              primary: const Color(0xFF3989E8),
              brightness: Brightness.light,
            ),
            fontFamily: 'Roboto',
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121820),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF3989E8),
              primary: const Color(0xFF3989E8),
              brightness: Brightness.dark,
              surface: const Color(0xFF1D2733),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF121820),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            fontFamily: 'Roboto',
          ),
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
          home: const WelcomePage(),
        );
      },
    );
  }
}


