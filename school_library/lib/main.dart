import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';
import 'services/ad_consent_service.dart';

const String kSupabaseUrl = 'https://jmlqmmeadffjyusdwrsq.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_MAWVsgMOFPCEdcoLPWGrRg_0AXIjZZR';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: kSupabaseUrl,
    publishableKey: kSupabasePublishableKey,
  );

  await AdConsentService.initializeConsentAndAds();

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
      home: const SplashScreen(),
    );
  }
}




