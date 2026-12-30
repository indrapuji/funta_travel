import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'data/festivals_data.dart';
import 'screens/splash_screen.dart';
import 'services/active_trip_progress_service.dart';
import 'services/destination_coordinate_registry.dart';
import 'services/session_service.dart';
import 'theme/funta_theme.dart';
import 'utils/debug_screen_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    DestinationCoordinateRegistry.preloadFromAsset(),
    preloadFuntaFestivalsFromAsset(),
    ActiveTripProgressService.instance.restoreFromDisk(),
  ]);
  await FuntaSessionService.instance.restoreFromDisk();
  runApp(const FuntaApp());
}

class FuntaApp extends StatefulWidget {
  const FuntaApp({super.key});

  @override
  State<FuntaApp> createState() => _FuntaAppState();
}

class _FuntaAppState extends State<FuntaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ActiveTripProgressService.instance.onAppResumed());
    }
  }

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
