import 'package:flutter/material.dart';
import 'app.dart';
import 'services/gemma_service.dart';
import 'services/sensor_service.dart';
import 'services/database_service.dart';
import 'services/connectivity_service.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Core Services
  await DatabaseService().init();
  await ConnectivityService().init();
  await SensorService().init();
  await GemmaService().init();
  
  // Start background sync listener
  SyncService();
  
  runApp(const RoadSOSApp());
}