import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:local_bus_finder/firebase_options.dart';
import 'package:local_bus_finder/core/theme/app_theme.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.info('App starting...');
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    AppLogger.info('Firebase initialized successfully');
  } catch (e, st) {
    AppLogger.error('Firebase initialization FAILED', error: e, stackTrace: st);
  }
  runApp(const ProviderScope(child: DhakaBusApp()));
}

class DhakaBusApp extends StatelessWidget {
  const DhakaBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dhaka Bus Finder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
