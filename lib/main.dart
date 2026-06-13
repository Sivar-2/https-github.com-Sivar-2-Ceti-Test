import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart'; // NUEVO: Motor Local
import 'package:firebase_core/firebase_core.dart'; // NUEVO: Motor en la Nube
import 'firebase_options.dart'; // NUEVO: Pasaporte de Firebase

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/cart_provider.dart';
import 'core/providers/inventory_provider.dart';
import 'core/services/sync_service.dart'; // NUEVO: Servicio de Sincronización

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait (Tu código original)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style (Tu código original)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // 1. Inicializar Hive (Base de datos Offline super rápida)
  await Hive.initFlutter( );
  
  SyncService().initialize();

 
  // TODO: Más adelante abriremos las cajas aquí (ej. await Hive.openBox('ventas'))

  // 2. Inicializar Firebase (Tu cerebro en la nube)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        // Por ahora mantenemos el loadMockData(), pronto lo cambiaremos por datos reales de Hive/Firebase
        ChangeNotifierProvider(create: (_) => InventoryProvider()..loadMockData()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const CetiTestApp(),
    ),
  );
}

class CetiTestApp extends StatelessWidget {
  const CetiTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Mantenemos intacto tu enrutador y tu tema premium
    return MaterialApp.router(
      title: 'CETI-Test — Mockup',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
