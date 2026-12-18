import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'services/ad_consent_service.dart';

const String kSupabaseUrl = 'https://jmlqmmeadffjyusdwrsq.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_MAWVsgMOFPCEdcoLPWGrRg_0AXIjZZR';

final ValueNotifier<String?> _caughtError = ValueNotifier<String?>(null);
final ValueNotifier<bool> _supabaseReady = ValueNotifier<bool>(false);

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        _caughtError.value =
            'FlutterError: ${details.exceptionAsString()}\n${details.stack ?? ''}';
      };

      ErrorWidget.builder = (FlutterErrorDetails details) {
        return _CrashDisplayScreen(
          errorText: '${details.exceptionAsString()}\n${details.stack ?? ''}',
          onRetry: () {
            _caughtError.value = null;
            unawaited(_initServices());
          },
        );
      };

      runApp(const GalvinsLibraryApp());
      unawaited(_initServices());
    },
    (Object error, StackTrace stack) {
      _caughtError.value = 'Uncaught zone error: $error\n$stack';
    },
  );
}

Future<void> _initServices() async {
  try {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabasePublishableKey,
    );
    _supabaseReady.value = true;
  } catch (e, stack) {
    _supabaseReady.value = false;
    _caughtError.value = 'Supabase init error: $e\n$stack';
    return;
  }

  try {
    await AdConsentService.initializeConsentAndAds();
  } catch (e, stack) {
    // Non-fatal for core app launch: surface diagnostic without aborting Supabase-backed UI.
    _caughtError.value = 'AdConsent init warning: $e\n$stack';
  }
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
      title: 'Crane Vault',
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
          return ValueListenableBuilder<bool>(
            valueListenable: _supabaseReady,
            builder: (context, ready, _) {
              if (!ready && errorText != null) {
                return _CrashDisplayScreen(
                  errorText: errorText,
                  onRetry: () {
                    _caughtError.value = null;
                    unawaited(_initServices());
                  },
                );
              }
              if (!ready) {
                return const Scaffold(
                  backgroundColor: navyBg,
                  body: Center(
                    child: CircularProgressIndicator(color: goldAccent),
                  ),
                );
              }
              return const SplashScreen();
            },
          );
        },
      ),
    );
  }
}

class _CrashDisplayScreen extends StatelessWidget {
  final String errorText;
  final VoidCallback? onRetry;

  const _CrashDisplayScreen({
    required this.errorText,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121622),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    errorText,
                    style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
                  ),
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Retry Initialization'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
