import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../../l10n/app_localizations.dart';

import 'core/constants/app_theme.dart';
import 'core/services/alarm_service.dart';
import 'core/services/tts_service.dart';
import 'features/elderly_home/elderly_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Terus paparkan UI serta-merta tanpa menunggu servis suara/penggera
  runApp(const MedPassApp());

  // Mulakan perkhidmatan penggera & suara di latar belakang dengan selamat
  _initServicesInBackground();
}

Future<void> _initServicesInBackground() async {
  try {
    await AlarmService.instance.init();
  } catch (e) {
    debugPrint('AlarmService init error: $e');
  }

  try {
    await TtsService.instance.init();
  } catch (e) {
    debugPrint('TtsService init error: $e');
  }
}

class MedPassApp extends StatelessWidget {
  const MedPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MedPass',
      theme: AppTheme.highContrastTheme,

      // Sokongan Bahasa Telefon Pengguna Global (BM, EN, AR + fallback EN)
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ms'),
        Locale('ar'),
      ],

      home: const ElderlyHomeScreen(),
    );
  }
}
