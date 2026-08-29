import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env before anything accesses AppConfig
  await dotenv.load(fileName: '.env');

  // Wire up all dependencies
  await setupServiceLocator();

  // Lock to portrait (optional — remove for tablet landscape support)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Premium status bar appearance
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:            Colors.transparent,
    statusBarBrightness:       Brightness.light,
    statusBarIconBrightness:   Brightness.dark,
  ));

  runApp(const MarqueeApp());
}
