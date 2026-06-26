import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'l10n/app_strings.dart';
import 'providers/auth_provider.dart';
import 'providers/consultation_provider.dart';
import 'providers/event_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/room_provider.dart';
import 'providers/schedule_provider.dart';
import 'package:go_router/go_router.dart';
import 'router/app_router.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('▶ [main] WidgetsFlutterBinding initialized');

  try {
    debugPrint('▶ [main] Firebase.initializeApp starting...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✓ [main] Firebase initialized successfully');
  } catch (e, stack) {
    debugPrint('✗ [main] Firebase init FAILED: $e');
    debugPrint(stack.toString());
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Firebase initialization failed:\n$e',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      ),
    ));
    return;
  }

  try {
    await initializeDateFormatting('mk', null);
    await initializeDateFormatting('en', null);
    debugPrint('✓ [main] Date formatting initialized');
  } catch (e) {
    debugPrint('✗ [main] Date formatting failed (non-fatal): $e');
  }

  debugPrint('▶ [main] Calling runApp()...');
  runApp(const SmartCampusApp());
  debugPrint('✓ [main] runApp() called');
}

class SmartCampusApp extends StatefulWidget {
  const SmartCampusApp({super.key});

  @override
  State<SmartCampusApp> createState() => _SmartCampusAppState();
}

class _SmartCampusAppState extends State<SmartCampusApp> {
  // Created once in initState — never recreated on rebuild.
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    debugPrint('▶ [SmartCampusApp] initState() — creating AuthProvider and router');
    _authProvider = AuthProvider();
    _router = createRouter(_authProvider);
    debugPrint('✓ [SmartCampusApp] AuthProvider and router created');
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('▶ [SmartCampusApp] build()');
    return MultiProvider(
      providers: [
        // Use .value so the already-created instance is provided (not re-created).
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => ConsultationProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          debugPrint('▶ [Consumer<LocaleProvider>] locale: ${localeProvider.locale}');
          return MaterialApp.router(
            title: 'Smart Campus - ФИНКИ',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.theme,
            routerConfig: _router,
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppStrings.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('mk'),
              Locale('en'),
            ],
          );
        },
      ),
    );
  }
}
