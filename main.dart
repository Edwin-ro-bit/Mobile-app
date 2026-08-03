import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'src/core/app_theme.dart';
import 'src/core/app_strings.dart';
import 'src/data/local/hive_service.dart';
import 'src/data/services/database_service.dart';
import 'src/presentation/providers/auth_provider.dart';
import 'src/presentation/providers/theme_provider.dart';
import 'src/presentation/providers/locale_provider.dart';
import 'src/presentation/providers/admin_provider.dart';
import 'src/presentation/providers/dashboard_provider.dart';
import 'src/presentation/providers/admin_nav_provider.dart';
import 'src/presentation/pages/shell/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Disable app verification for development/testing
    await firebase_auth.FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );

    // Initialize Firestore database
    await DatabaseService.initializeDatabase();
  } catch (_) {
    // Firebase initialization error is ignored during startup.
  }

  HiveService? hiveService;
  LocaleProvider? localeProvider;

  try {
    // Initialize Hive (skip on web for now)
    if (!kIsWeb) {
      await Hive.initFlutter();
      hiveService = HiveService();
      await hiveService.init();

      // Initialize LocaleProvider
      localeProvider = LocaleProvider(hiveService: hiveService);
      await localeProvider.initialize();
    } else {
      // Web doesn't support Hive file system yet
      hiveService = HiveService();
      localeProvider = LocaleProvider(hiveService: hiveService);
    }
  } catch (_) {
    // Hive/LocaleProvider initialization error is ignored during startup.
    hiveService ??= HiveService();
    localeProvider ??= LocaleProvider(hiveService: hiveService);
  }

  runApp(MyApp(hiveService: hiveService, localeProvider: localeProvider));
}

class MyApp extends StatelessWidget {
  final HiveService hiveService;
  final LocaleProvider localeProvider;

  const MyApp({
    super.key,
    required this.hiveService,
    required this.localeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => AdminNavProvider()),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, _) {
          return MaterialApp(
            title: AppStrings.text(context, 'appTitle'),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: localeProvider.locale,
            supportedLocales: const [Locale('en'), Locale('sw')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomeShell(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
