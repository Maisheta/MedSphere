import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medsphere/translation/translations.dart';
import 'onboarding/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await GetStorage.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final GetStorage _storage = GetStorage();

  @override
  Widget build(BuildContext context) {
    final savedLangCode = _storage.read('lang') ?? 'en';
    final savedLocale = Locale(savedLangCode);

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.white,
        scaffoldBackgroundColor: Colors.white,
      ),
      translations: AppTranslations(),
      locale: savedLocale,
      fallbackLocale: const Locale('en'),
      home: SplashScreen(),
    );
  }
}
