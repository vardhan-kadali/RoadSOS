import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'services/connectivity_service.dart';
import 'services/sensor_service.dart';
import 'services/database_service.dart';
import 'services/gemma_service.dart';
import 'services/sync_service.dart';

class RoadSOSApp extends StatefulWidget {
  const RoadSOSApp({super.key});

  @override
  State<RoadSOSApp> createState() => _RoadSOSAppState();
}

class _RoadSOSAppState extends State<RoadSOSApp> {
  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    // 1. Initialize local SQLite database first (other services may depend on it)
    await DatabaseService().init();

    // 2. Start connectivity monitoring; triggers sync when internet is restored
    await ConnectivityService().init();

    // 3. Wire up auto-sync whenever connectivity comes back online
    ConnectivityService().isOnline.listen((online) {
      if (online) {
        SyncService().syncPending();
      }
    });

    // 4. Start phone sensor streams (accelerometer + gyroscope + GPS)
    await SensorService().init();

    // 5. Initialize the on-device Gemma 3 model session (non-blocking)
    //    Model download happens lazily on first use if not already installed
    GemmaService().init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RoadSoS AI',
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}