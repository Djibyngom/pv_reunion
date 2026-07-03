import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'theme/app_theme.dart';
import 'screens/accueil_screen.dart';
import 'screens/nouvelle_reunion_screen.dart';
import 'screens/seance_screen.dart';
import 'screens/pv_screen.dart';
import 'screens/parametres_screen.dart';
import 'screens/splash_screen.dart';
import 'data/prefs_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PvReunionApp());
}

class PvReunionApp extends StatefulWidget {
  const PvReunionApp({super.key});

  @override
  State<PvReunionApp> createState() => _PvReunionAppState();
}

class _PvReunionAppState extends State<PvReunionApp> {
  ThemeMode _themeMode = ThemeMode.light;
  final _locale = const Locale("fr", "FR");

  @override
  void initState() {
    super.initState();
    _chargerTheme();
  }

  Future<void> _chargerTheme() async {
    final sombre = await PrefService.getThemeSombre();
    setState(() => _themeMode = sombre ? ThemeMode.dark : ThemeMode.light);
  }

  void _changerTheme(bool sombre) {
    setState(() => _themeMode = sombre ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PV Réunion',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale("fr", "FR"),
        Locale("en", "US"),
      ],
      themeMode: _themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/accueil': (context) => const AccueilScreen(),
        '/nouvelle': (context) => const NouvelleReunionScreen(),
        '/parametres': (context) => ParametresScreen(
              onThemeChanged: _changerTheme,
            ),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/seance') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => SeanceScreen(reunionId: id),
          );
        }
        if (settings.name == '/pv') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => PvScreen(reunionId: id),
          );
        }
        return null;
      },
    );
  }
}
