import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app_config.dart';
import 'revenue_cat_config.dart';

/// Test configuration loading and validation
class ConfigTest {
  static Future<void> testConfiguration() async {
    print('\n=== Configuration Test ===');

    try {
      // Test environment variables
      print('Environment Variables:');
      print(
        '  REVENUECAT_ANDROID_API_KEY: ${dotenv.env['REVENUECAT_ANDROID_API_KEY']}',
      );
      print(
        '  REVENUECAT_IOS_API_KEY: ${dotenv.env['REVENUECAT_IOS_API_KEY']}',
      );
      print('  APP_NAME: ${dotenv.env['APP_NAME']}');
      print('  DEBUG_MODE: ${dotenv.env['DEBUG_MODE']}');

      // Test AppConfig
      print('\nAppConfig:');
      print('  appName: ${AppConfig.appName}');
      print('  androidApiKey: ${AppConfig.androidApiKey}');
      print('  iosApiKey: ${AppConfig.iosApiKey}');
      print('  debugMode: ${AppConfig.debugMode}');

      // Test RevenueCatConfig
      print('\nRevenueCatConfig:');
      print('  androidApiKey: ${RevenueCatConfig.androidApiKey}');
      print('  iosApiKey: ${RevenueCatConfig.iosApiKey}');
      print('  debugMode: ${RevenueCatConfig.debugMode}');

      // Test validation
      print('\nValidation:');
      print(
        '  Android API Key Valid: ${AppConfig.androidApiKey.isNotEmpty && AppConfig.androidApiKey != 'your_android_api_key_here'}',
      );
      print(
        '  iOS API Key Valid: ${AppConfig.iosApiKey.isNotEmpty && AppConfig.iosApiKey != 'your_ios_api_key_here'}',
      );
      print('  Product IDs Count: ${AppConfig.productIds.length}');

      print('\n=== Configuration Test Complete ===\n');
    } catch (e) {
      print('Configuration test failed: $e');
    }
  }
}
