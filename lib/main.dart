import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app/routes/app_pages.dart';
import 'app/bindings/subscription_binding.dart';
import 'app/config/config_test.dart';

void main() async {
  // Load environment variables
  await dotenv.load(fileName: 'assets/config.env');

  // Debug: Print loaded configuration
  print('=== Configuration Debug ===');
  print('Android API Key: ${dotenv.env['REVENUECAT_ANDROID_API_KEY']}');
  print('iOS API Key: ${dotenv.env['REVENUECAT_IOS_API_KEY']}');
  print('App Name: ${dotenv.env['APP_NAME']}');
  print('Debug Mode: ${dotenv.env['DEBUG_MODE']}');
  print('==========================');

  // Test configuration
  await ConfigTest.testConfiguration();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RevenueCat Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialBinding: SubscriptionBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
