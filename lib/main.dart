import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/routes/app_router.dart';
import 'package:drone/core/services/storage_service.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // SSL sertifika hatalarını yok saymak için (Emulator/Windows hatalarına karşı)
  HttpOverrides.global = MyHttpOverrides();
  
  // 1. Çevre değişkenlerini (.env) yükle
  await dotenv.load(fileName: ".env");

  // 2. Supabase veritabanı bağlantısını kur
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    publishableKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  // 3. Yerel depolama servisini başlat
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const DroneLinkApp(),
    ),
  );
}

class DroneLinkApp extends StatelessWidget {
  const DroneLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Drone Link V2',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
