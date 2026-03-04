import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zen_buzzer_app/core/theme/app_theme.dart';
import 'package:zen_buzzer_app/features/admin/presentation/pages/admin_dashboard_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0C10),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const ProviderScope(child: ZenBuzzerApp()));
}

class ZenBuzzerApp extends StatelessWidget {
  const ZenBuzzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZenBuzzer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AdminDashboardPage(),
    );
  }
}
