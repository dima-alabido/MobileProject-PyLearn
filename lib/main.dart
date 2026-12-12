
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

  static const Color primaryBlue = Color(0xFF3989E8);

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF79A9FF),
      onPrimary: const Color(0xFF102B50),
      secondary: const Color(0xFF9CBFFF),
      surface: const Color(0xFF1D2733),
      onSurface: const Color(0xFFF1F5FA),
      surfaceContainerLowest: const Color(0xFF121820),
      surfaceContainerLow: const Color(0xFF1D2733),
      surfaceContainer: const Color(0xFF222E3B),
      surfaceContainerHigh: const Color(0xFF293746),
      surfaceContainerHighest: const Color(0xFF344252),
      onSurfaceVariant: const Color(0xFFC2CCD8),
      outline: const Color(0xFF647487),
      outlineVariant: const Color(0xFF3B4A5B),
    );

    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: lightScheme,
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      cardColor: Colors.white,
      canvasColor: const Color(0xFFF7F9FC),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F9FC),
        foregroundColor: Color(0xFF1D3557),
        iconTheme: IconThemeData(
          color: Color(0xFF1D3557),
        ),
        elevation: 0,
      ),
      fontFamily: 'Roboto',
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: darkScheme,
      scaffoldBackgroundColor: const Color(0xFF121820),
      cardColor: const Color(0xFF1D2733),
      canvasColor: const Color(0xFF121820),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121820),
        foregroundColor: Color(0xFFF1F5FA),
        iconTheme: IconThemeData(
          color: Color(0xFFF1F5FA),
        ),
        elevation: 0,
      ),
      iconTheme: const IconThemeData(
        color: Color(0xFFF1F5FA),
      ),
      fontFamily: 'Roboto',
    );

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PyLearn',
          themeMode: themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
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
