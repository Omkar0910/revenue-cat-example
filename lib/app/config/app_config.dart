import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App configuration constants
class AppConfig {
  // App Information
  static String get appName => dotenv.env['APP_NAME'] ?? 'RevenueCat Example';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';

  // RevenueCat Configuration
  // These values are loaded from config.env file
  static String get androidApiKey =>
      dotenv.env['REVENUECAT_ANDROID_API_KEY'] ??
      'goog_VGqYyaGGWzrhEbghCsgnWgePlNO';
  static String get iosApiKey =>
      dotenv.env['REVENUECAT_IOS_API_KEY'] ?? 'your_ios_api_key_here';

  // Platform Configuration
  static String get androidPackageName =>
      dotenv.env['ANDROID_PACKAGE_NAME'] ?? 'com.payment.poc';
  static String get iosBundleId =>
      dotenv.env['IOS_BUNDLE_ID'] ?? 'com.example.revenueCatExample';

  // Entitlement Configuration
  static String get premiumEntitlementId =>
      dotenv.env['PREMIUM_ENTITLEMENT_ID'] ?? 'premium_access';
  static String get mainOfferingId =>
      dotenv.env['MAIN_OFFERING_ID'] ?? 'default';

  // Product IDs (configure these in App Store Connect and Google Play Console)
  static List<String> get productIds => [
    dotenv.env['MONTHLY_PRODUCT_ID'] ?? 'monthly_premium',
    dotenv.env['YEARLY_PRODUCT_ID'] ?? 'yearly_premium',
    dotenv.env['LIFETIME_PRODUCT_ID'] ?? 'lifetime_premium',
  ];

  // Subscription Group IDs
  static String get subscriptionGroupId =>
      dotenv.env['SUBSCRIPTION_GROUP_ID'] ?? 'premium_subscriptions';

  // Debug mode for development
  static bool get debugMode => dotenv.env['DEBUG_MODE'] == 'true';

  // Feature flags
  static const bool enableAnalytics = false;
  static const bool enableCrashReporting = false;

  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
}
