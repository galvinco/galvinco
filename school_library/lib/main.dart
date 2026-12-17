import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'services/ad_consent_service.dart';

const String kSupabaseUrl = 'https://jmlqmmeadffjyusdwrsq.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_MAWVsgMOFPCEdcoLPWGrRg_0AXIjZZR';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? startupError;

  try {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabasePublishableKey,
    );
  } catch (e, stack) {
    startupError = 'Supabase init failed: $e\n$stack';
  }

  if (startupError == null) {
    try {
      await AdConsentService.initializeConsentAndAds();
    } catch (e, stack) {
      startupError = 'Ad/Consent init failed: $e\n$stack';
    }
  }

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  runApp(GalvinsLibraryApp(startupError: startupError));
}

class GalvinsLibraryApp extends StatelessWidget {
  final String? startupError;

  const GalvinsLibraryApp({super.key, this.startupError});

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
      home: startupError != null
          ? StartupErrorScreen(errorText: startupError!)
          : const SplashScreen(),
    );
  }
}

class StartupErrorScreen extends StatelessWidget {
  final String errorText;

  const StartupErrorScreen({super.key, required this.errorText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1220),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: SelectableText(
              errorText,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  }
}



