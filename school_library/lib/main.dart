import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'services/ad_consent_service.dart';

const String kSupabaseUrl = 'https://jmlqmmeadffjyusdwrsq.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_MAWVsgMOFPCEdcoLPWGrRg_0AXIjZZR';

final ValueNotifier<String?> _caughtError = ValueNotifier<String?>(null);

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        _caughtError.value = '${details.exceptionAsString()}\n${details.stack ?? ''}';
      };

      ErrorWidget.builder = (FlutterErrorDetails details) {
        return _CrashDisplayScreen(
          errorText: '${details.exceptionAsString()}\n${details.stack ?? ''}',
        );
      };

      _initServicesAndRun();
    },
    (Object error, StackTrace stack) {
      _caughtError.value = '$error\n$stack';
    },
  );
}

Future<void> _initServicesAndRun() async {
  try {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabasePublishableKey,
    );
  } catch (e, stack) {
    _caughtError.value = 'Supabase init error: $e\n$stack';
  }

  try {
    await AdConsentService.initializeConsentAndAds();
  } catch (e, stack) {
    _caughtError.value = 'AdConsent init error: $e\n$stack';
  }

  runApp(const GalvinsLibraryApp());
}

class GalvinsLibraryApp extends StatelessWidget {
  const GalvinsLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navyBg = Color(0xFF0A1220);
    const cardBg = Color(0xFF111C2E);
    const goldAccent = Color(0xFFD4AF37);

    final baseScheme = ColorScheme.fromSeed(
      seedColor: goldAccent,
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: "Crane Vault",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navyBg,
        colorScheme: baseScheme.copyWith(
          primary: goldAccent,
          secondary: goldAccent,
          surface: cardBg,
        ),
        useMaterial3: true,
      ),
      home: ValueListenableBuilder<String?>(
        valueListenable: _caughtError,
        builder: (context, errorText, _) {
          if (errorText != null) {
            return _CrashDisplayScreen(errorText: errorText);
          }
          return const SplashScreen();
        },
      ),
    );
  }
}

class _CrashDisplayScreen extends StatelessWidget {
  final String errorText;

  const _CrashDisplayScreen({required this.errorText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121622),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Text(
              errorText,
              style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}
