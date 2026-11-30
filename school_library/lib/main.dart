import 'package:material_ui/material_ui.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GalvinsLibraryApp());
}

class GalvinsLibraryApp extends StatelessWidget {
  const GalvinsLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navyBg = Color(0xFF121622);
    const goldAccent = Color(0xFFD99B26);

    return MaterialApp(
      title: "Galvin's-Library",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navyBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: goldAccent,
          brightness: Brightness.dark,
          surface: navyBg,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
