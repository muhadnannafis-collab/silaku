import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'beranda.dart';
import 'beranda_admin.dart';
import 'login.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  // Kalau sesi login masih tersimpan, langsung masuk ke beranda yang sesuai.
  Widget halamanAwal = const LoginPage();
  try {
    final user = await AuthService.currentUser();
    if (user != null) {
      halamanAwal = user.isAdmin ? const BerandaAdminPage() : const BerandaPage();
    }
  } catch (_) {
    // Tidak ada internet / gagal memuat profil: mulai dari halaman login.
  }
  runApp(MyApp(halamanAwal: halamanAwal));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.halamanAwal});

  final Widget halamanAwal;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Temu Barang',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          onSurface: AppColors.text,
        ),
      ),
      home: halamanAwal,
    );
  }
}