import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'data/festivals_data.dart';
import 'screens/splash_screen.dart';
import 'services/destination_coordinate_registry.dart';
import 'theme/funta_theme.dart';
import 'utils/debug_screen_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    DestinationCoordinateRegistry.preloadFromAsset(),
    preloadFuntaFestivalsFromAsset(),
  ]);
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
      navigatorObservers: [
        if (kDebugMode) DebugScreenObserver(),
      ],
      home: const SplashScreen(),
    );
  }
}
