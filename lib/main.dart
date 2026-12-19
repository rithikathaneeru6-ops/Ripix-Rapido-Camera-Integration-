import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'screens/photographer_dashboard.dart';
import 'services/app_session.dart';
import 'utils/app_navigator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? true; // Default to dark for premium feel
  final roleStr = prefs.getString('role');
  
  AppSession.instance.themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  AppSession.instance.role = roleStr;

  runApp(RipixApp(initialDark: isDark, initialRole: roleStr));
}

class RipixApp extends StatefulWidget {
  final bool initialDark;
  final String? initialRole;
  
  const RipixApp({super.key, required this.initialDark, this.initialRole});

  static _RipixAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_RipixAppState>();

  @override
  State<RipixApp> createState() => _RipixAppState();
}

class _RipixAppState extends State<RipixApp> {
  @override
  void initState() {
    super.initState();
    AppSession.instance.themeNotifier.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    AppSession.instance.themeNotifier.removeListener(_onThemeChanged);
    super.dispose();
  }

  Future<void> _onThemeChanged() async {
    setState(() {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', AppSession.instance.isDark);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSession.instance.themeNotifier,
      builder: (context, _) {
        return MaterialApp(
          title: 'Ripix',
          debugShowCheckedModeBanner: false,
          themeMode: AppSession.instance.themeNotifier.value,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          home: _getInitialRoute(),
        );
      },
    );
  }

  Widget _getInitialRoute() {
    final role = AppSession.instance.role;
    if (role == 'photographer') return const PhotographerDashboard();
    if (role == 'customer') return const HomeScreen();
    return const LoginScreen();
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black,
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.black,
        error: Colors.red,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      colorScheme: const ColorScheme.dark(
        primary: Colors.white,
        secondary: Colors.white,
        surface: Colors.black,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
        error: Colors.redAccent,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
