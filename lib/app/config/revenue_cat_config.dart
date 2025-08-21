import 'app_config.dart';

class RevenueCatConfig {
  // RevenueCat API Keys
  // These values are loaded from config.env file via AppConfig
  static String get androidApiKey => AppConfig.androidApiKey;
  static String get iosApiKey => AppConfig.iosApiKey;

  // App Store and Google Play Configuration
  static String get appStoreId => AppConfig.iosBundleId;
  static String get googlePlayPackageName => AppConfig.androidPackageName;

  // Entitlement IDs (configure these in RevenueCat dashboard)
  static String get premiumEntitlementId => AppConfig.premiumEntitlementId;

  // Offering IDs (configure these in RevenueCat dashboard)
  static String get mainOfferingId => AppConfig.mainOfferingId;

  // Product IDs (configure these in App Store Connect and Google Play Console)
  static List<String> get productIds => AppConfig.productIds;

  // Subscription Group IDs
  static String get subscriptionGroupId => AppConfig.subscriptionGroupId;

  // Debug mode for development
  static bool get debugMode => AppConfig.debugMode;
}
