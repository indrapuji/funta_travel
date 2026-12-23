import 'package:material_ui/material_ui.dart';
import 'screens/splash_screen.dart';
import 'theme/funta_theme.dart';

void main() {
  runApp(const FuntaApp());
}

class FuntaApp extends StatelessWidget {
  const FuntaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUNTA — Smart Route Optimization',
      debugShowCheckedModeBanner: false,
      theme: FuntaTheme.light(),
      home: const SplashScreen(),
    );
  }
}
