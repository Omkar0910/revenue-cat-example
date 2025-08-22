import 'dart:io';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../config/revenue_cat_config.dart';
import '../models/subscription_models.dart';
import 'user_management_service.dart';

/// Service class for handling RevenueCat operations
class RevenueCatService {
  static final RevenueCatService _instance = RevenueCatService._internal();
  factory RevenueCatService() => _instance;
  RevenueCatService._internal();

  bool _isInitialized = false;
  CustomerInfo? _customerInfo;
  Offering? _currentOffering;

  /// Initialize RevenueCat with platform-specific API key
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set debug logs for development
      if (RevenueCatConfig.debugMode) {
        Purchases.setLogLevel(LogLevel.debug);
      }

      // Validate configuration before proceeding
      await _validateConfiguration();

      // Get platform-specific API key
      String apiKey;
      if (Platform.isAndroid) {
        apiKey = RevenueCatConfig.androidApiKey;
      } else if (Platform.isIOS) {
        apiKey = RevenueCatConfig.iosApiKey;
      } else {
        throw Exception('Unsupported platform');
      }

      // Validate API key format
      if (apiKey.isEmpty || apiKey == 'your_ios_api_key_here') {
        throw Exception(
          'Invalid API key configuration. Please check your config.env file.',
        );
      }

      // Configure RevenueCat
      PurchasesConfiguration configuration = PurchasesConfiguration(apiKey)
        ..appUserID = "f_1234567890";
      await Purchases.configure(configuration);
      await Purchases.logOut();
      await Purchases.logIn("f_1234567890");

      configuration = PurchasesConfiguration(apiKey)
        ..appUserID = "f_1234567890";
      await Purchases.configure(configuration);

      // Check if user is already logged in
      final currentUserId = await UserManagementService.getCurrentUserId();
      if (currentUserId != null) {
        // User is already set, sync with RevenueCat
        await UserManagementService.syncUserData();
        print('User $currentUserId synced with RevenueCat');
      } else {
        print('No user ID set - RevenueCat will use anonymous user');
      }

      _isInitialized = true;
      print('RevenueCat initialized successfully');
    } catch (e) {
      print('Failed to initialize RevenueCat: $e');
      rethrow;
    }
  }

  /// Check if configuration is properly loaded
  bool isConfigurationValid() {
    try {
      return RevenueCatConfig.androidApiKey.isNotEmpty &&
          RevenueCatConfig.iosApiKey.isNotEmpty &&
          RevenueCatConfig.iosApiKey != 'your_ios_api_key_here' &&
          RevenueCatConfig.premiumEntitlementId.isNotEmpty &&
          RevenueCatConfig.mainOfferingId.isNotEmpty &&
          RevenueCatConfig.productIds.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get configuration status for debugging
  Map<String, dynamic> getConfigurationStatus() {
    return {
      'androidApiKey': RevenueCatConfig.androidApiKey.isNotEmpty
          ? 'Configured'
          : 'Missing',
      'iosApiKey':
          RevenueCatConfig.iosApiKey.isNotEmpty &&
              RevenueCatConfig.iosApiKey != 'your_ios_api_key_here'
          ? 'Configured'
          : 'Missing or Placeholder',
      'premiumEntitlementId': RevenueCatConfig.premiumEntitlementId.isNotEmpty
          ? 'Configured'
          : 'Missing',
      'mainOfferingId': RevenueCatConfig.mainOfferingId.isNotEmpty
          ? 'Configured'
          : 'Missing',
      'productIds': RevenueCatConfig.productIds.isNotEmpty
          ? 'Configured (${RevenueCatConfig.productIds.length})'
          : 'Missing',
      'debugMode': RevenueCatConfig.debugMode,
      'isInitialized': _isInitialized,
    };
  }

  /// Validate RevenueCat configuration
  Future<void> _validateConfiguration() async {
    try {
      // Check if environment variables are loaded
      if (RevenueCatConfig.androidApiKey.isEmpty ||
          RevenueCatConfig.iosApiKey.isEmpty) {
        throw Exception(
          'Configuration not loaded. Please ensure config.env file is properly configured.',
        );
      }

      // Check for placeholder values
      if (RevenueCatConfig.iosApiKey == 'your_ios_api_key_here') {
        throw Exception(
          'iOS API key not configured. Please update your config.env file with the actual iOS API key.',
        );
      }

      // Validate other configuration values
      if (RevenueCatConfig.premiumEntitlementId.isEmpty) {
        throw Exception('Premium entitlement ID not configured.');
      }

      if (RevenueCatConfig.mainOfferingId.isEmpty) {
        throw Exception('Main offering ID not configured.');
      }

      if (RevenueCatConfig.productIds.isEmpty) {
        throw Exception('Product IDs not configured.');
      }

      print('Configuration validation passed');
    } catch (e) {
      throw Exception('Configuration validation failed: $e');
    }
  }

  /// Present RevenueCat's built-in paywall
  /// Note: RevenueCat Flutter SDK doesn't have a built-in paywall presenter
  /// This method will navigate to the subscription view instead
  Future<void> presentPaywall() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      // Get the current offering (which should contain your "Default Plan")
      final offering = await getOfferings();
      if (offering != null) {
        // Since RevenueCat Flutter SDK doesn't have a built-in paywall presenter,
        // we'll use the existing subscription view which will show your "Default Plan"
        // You can customize this to navigate to your preferred paywall view
        print('RevenueCat paywall requested - use your existing paywall UI');
      } else {
        throw Exception('No offerings available');
      }
    } catch (e) {
      print('Failed to present paywall: $e');
      rethrow;
    }
  }

  /// Get the current offering ID (your "Default Plan")
  Future<String?> getCurrentOfferingId() async {
    if (!_isInitialized) return null;

    try {
      final offering = await getOfferings();
      return offering?.identifier;
    } catch (e) {
      print('Failed to get current offering ID: $e');
      return null;
    }
  }

  /// Get current customer info
  Future<CustomerInfo> getCustomerInfo() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      _customerInfo = await Purchases.getCustomerInfo();
      return _customerInfo!;
    } catch (e) {
      print('Failed to get customer info: $e');
      rethrow;
    }
  }

  /// Set user ID for RevenueCat tracking
  Future<void> setUserId(String userId, {String? email, String? name}) async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      await UserManagementService.setCurrentUser(
        userId: userId,
        email: email,
        name: name,
      );

      // Refresh customer info after setting user
      await getCustomerInfo();

      print('User ID set successfully: $userId');
    } catch (e) {
      print('Failed to set user ID: $e');
      rethrow;
    }
  }

  /// Get current user ID
  Future<String?> getCurrentUserId() async {
    return await UserManagementService.getCurrentUserId();
  }

  /// Check if user is logged in
  Future<bool> isUserLoggedIn() async {
    return await UserManagementService.isUserLoggedIn();
  }

  /// Log out current user
  Future<void> logoutUser() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      await UserManagementService.logoutUser();

      // Refresh customer info after logout
      await getCustomerInfo();

      print('User logged out successfully');
    } catch (e) {
      print('Failed to logout user: $e');
      rethrow;
    }
  }

  /// Switch to a different user
  Future<void> switchUser(
    String newUserId, {
    String? email,
    String? name,
  }) async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      await UserManagementService.switchUser(
        newUserId,
        email: email,
        name: name,
      );

      // Refresh customer info after switching user
      await getCustomerInfo();

      print('Switched to user: $newUserId');
    } catch (e) {
      print('Failed to switch user: $e');
      rethrow;
    }
  }

  /// Get user summary information
  Future<Map<String, dynamic>> getUserSummary() async {
    return await UserManagementService.getUserSummary();
  }

  /// Get user's subscription entitlements
  Future<Map<String, dynamic>> getUserEntitlements() async {
    return await UserManagementService.getUserEntitlements();
  }

  /// Get user's purchase history
  Future<List<Map<String, dynamic>>> getUserPurchaseHistory() async {
    return await UserManagementService.getUserPurchaseHistory();
  }

  /// Get available offerings
  Future<Offering?> getOfferings() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      Offerings offerings = await Purchases.getOfferings();
      _currentOffering = offerings.current;
      return _currentOffering;
    } catch (e) {
      print('Failed to get offerings: $e');
      rethrow;
    }
  }

  /// Purchase a package
  Future<CustomerInfo> purchasePackage(Package package) async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      PurchaseResult purchaseResult = await Purchases.purchasePackage(package);
      CustomerInfo customerInfo = purchaseResult.customerInfo;
      _customerInfo = customerInfo;
      return customerInfo;
    } catch (e) {
      print('Failed to purchase package: $e');
      rethrow;
    }
  }

  /// Restore purchases
  Future<CustomerInfo> restorePurchases() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized');
    }

    try {
      CustomerInfo customerInfo = await Purchases.restorePurchases();
      _customerInfo = customerInfo;
      return customerInfo;
    } catch (e) {
      print('Failed to restore purchases: $e');
      rethrow;
    }
  }

  /// Check if user has active subscription
  bool hasActiveSubscription() {
    if (_customerInfo == null) return false;

    final entitlements = _customerInfo!.entitlements.active;
    return entitlements.isNotEmpty;
  }

  /// Get subscription status
  SubscriptionStatus getSubscriptionStatus() {
    if (_customerInfo == null) {
      return SubscriptionStatus(isActive: false);
    }

    return SubscriptionStatus.fromCustomerInfo(_customerInfo!);
  }

  /// Get available packages from current offering
  List<SubscriptionPackage> getAvailablePackages() {
    if (_currentOffering == null) return [];

    return _currentOffering!.availablePackages
        .map((package) => SubscriptionPackage.fromPackage(package))
        .toList();
  }

  /// Check if user is eligible for trial
  Future<bool> isEligibleForTrial(String productId) async {
    if (!_isInitialized) return false;

    try {
      final customerInfo = await getCustomerInfo();
      final nonSubscriptionPurchases = customerInfo.nonSubscriptionTransactions;

      // Check if user has ever purchased this product
      for (final transaction in nonSubscriptionPurchases) {
        if (transaction.productIdentifier == productId) {
          return false; // User has purchased before, not eligible for trial
        }
      }

      // Check subscription purchases
      final allPurchases = customerInfo.allPurchaseDates;
      if (allPurchases.containsKey(productId)) {
        return false; // User has subscribed before, not eligible for trial
      }

      return true;
    } catch (e) {
      print('Failed to check trial eligibility: $e');
      return false;
    }
  }

  /// Get introductory price for a package
  String? getIntroductoryPrice(Package package) {
    final introPrice = package.storeProduct.introductoryPrice;
    if (introPrice != null) {
      return introPrice.priceString;
    }
    return null;
  }

  /// Check if package has introductory pricing
  bool hasIntroductoryPricing(Package package) {
    return package.storeProduct.introductoryPrice != null;
  }

  /// Get customer's purchase history
  Future<List<String>> getPurchaseHistory() async {
    if (!_isInitialized) return [];

    try {
      final customerInfo = await getCustomerInfo();
      final allPurchases = customerInfo.allPurchaseDates;
      return allPurchases.keys.toList();
    } catch (e) {
      print('Failed to get purchase history: $e');
      return [];
    }
  }

  /// Check if RevenueCat is initialized
  bool get isInitialized => _isInitialized;

  /// Get current customer info
  CustomerInfo? get customerInfo => _customerInfo;

  /// Get current offering
  Offering? get currentOffering => _currentOffering;

  /// Get detailed subscription status for debugging
  Future<Map<String, dynamic>> getDetailedSubscriptionStatus() async {
    if (!_isInitialized) {
      return {'error': 'RevenueCat not initialized'};
    }

    try {
      final customerInfo = await getCustomerInfo();
      final activeEntitlements = customerInfo.entitlements.active;

      return {
        'hasActiveSubscription': activeEntitlements.isNotEmpty,
        'activeEntitlements': activeEntitlements.map(
          (key, value) => MapEntry(key, {
            'isActive': value.isActive,
            'expirationDate': value.expirationDate,
            'productIdentifier': value.productIdentifier,
            'willRenew': value.willRenew,
          }),
        ),
        'latestExpirationDate': customerInfo.latestExpirationDate,
        'firstSeen': customerInfo.firstSeen,
        'originalAppUserId': customerInfo.originalAppUserId,
        'requestDate': customerInfo.requestDate,
      };
    } catch (e) {
      return {'error': 'Failed to get subscription status: $e'};
    }
  }
}
