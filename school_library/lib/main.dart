import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'services/ad_consent_service.dart';
import 'services/usage_tracker.dart';

const String kSupabaseUrl = 'https://jmlqmmeadffjyusdwrsq.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_MAWVsgMOFPCEdcoLPWGrRg_0AXIjZZR';

final ValueNotifier<String?> _caughtError = ValueNotifier<String?>(null);
final ValueNotifier<bool> _supabaseReady = ValueNotifier<bool>(false);
bool _supabaseInitialized = false;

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
  if (!_supabaseInitialized) {
    try {
      await Supabase.initialize(
        url: kSupabaseUrl,
        publishableKey: kSupabasePublishableKey,
      ).timeout(const Duration(seconds: 10));
      _supabaseInitialized = true;
      _supabaseReady.value = true;
      unawaited(UsageTracker.instance.startSession(appVersion: '1.0.0+1'));
    } catch (e, stack) {
      // Allow UI to proceed offline/degraded instead of trapping on splash.
      _supabaseReady.value = true;
      _caughtError.value = 'Supabase init warning: $e\n$stack';
    }
  } else {
    _supabaseReady.value = true;
  }

  try {
    await AdConsentService.initializeConsentAndAds()
        .timeout(const Duration(seconds: 8));
  } catch (e, stack) {
    // Non-fatal for core app launch.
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
      home: ValueListenableBuilder<bool>(
        valueListenable: _supabaseReady,
        builder: (context, ready, _) {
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
