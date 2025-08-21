import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../services/revenue_cat_service.dart';
import '../services/local_storage_service.dart';
import '../services/user_management_service.dart';
import '../models/subscription_models.dart';

/// GetX controller for managing subscription state and operations
class SubscriptionController extends GetxController {
  final RevenueCatService _revenueCatService = RevenueCatService();

  // Observable variables
  final RxBool isLoading = false.obs;
  final RxBool isInitialized = false.obs;
  final Rx<Offering?> currentOffering = Rx<Offering?>(null);
  final RxList<SubscriptionPackage> availablePackages =
      <SubscriptionPackage>[].obs;
  final Rx<SubscriptionStatus?> subscriptionStatus = Rx<SubscriptionStatus?>(
    null,
  );
  final RxString errorMessage = ''.obs;
  final RxBool isTrialEligible = false.obs;
  final RxList<String> purchaseHistory = <String>[].obs;
  final RxString currentOfferingId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initializeRevenueCat();
  }

  /// Initialize RevenueCat service
  Future<void> initializeRevenueCat() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Check configuration before initializing
      if (!_revenueCatService.isConfigurationValid()) {
        final configStatus = _revenueCatService.getConfigurationStatus();
        final missingConfigs = <String>[];

        configStatus.forEach((key, value) {
          if (value.toString().contains('Missing') ||
              value.toString().contains('Placeholder')) {
            missingConfigs.add(key);
          }
        });

        if (missingConfigs.isNotEmpty) {
          errorMessage.value =
              'Configuration issue: Missing or invalid configuration for: ${missingConfigs.join(', ')}. Please check your config.env file.';
          return;
        }
      }

      await _revenueCatService.initialize();
      isInitialized.value = true;

      // Load initial data
      await loadSubscriptionData();
    } catch (e) {
      String errorMsg = 'Failed to initialize: $e';

      // Provide more specific error messages for common configuration issues
      if (e.toString().contains('Configuration validation failed')) {
        errorMsg =
            'There was an issue with configuration. Please check your config.env file and ensure all required values are set.';
      } else if (e.toString().contains('Invalid API key')) {
        errorMsg =
            'Invalid API key configuration. Please verify your RevenueCat API keys in the config.env file.';
      } else if (e.toString().contains('Configuration not loaded')) {
        errorMsg =
            'Configuration not loaded. Please ensure the config.env file is properly configured and accessible.';
      }

      errorMessage.value = errorMsg;
      print('Initialization error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load subscription data (offerings and customer info)
  Future<void> loadSubscriptionData() async {
    if (!isInitialized.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Load offerings and customer info concurrently
      await Future.wait([
        loadOfferings(),
        loadCustomerInfo(),
        loadPurchaseHistory(),
      ]);

      // Sync with local storage after loading data
      await syncLocalStorage();
    } catch (e) {
      errorMessage.value = 'Failed to load subscription data: $e';
      print('Load data error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load available offerings
  Future<void> loadOfferings() async {
    try {
      final offering = await _revenueCatService.getOfferings();
      currentOffering.value = offering;
      if (offering != null) {
        availablePackages.value = _revenueCatService.getAvailablePackages();

        // Store the current offering ID (your "Default Plan")
        currentOfferingId.value = offering.identifier;

        // Check trial eligibility for available packages
        await checkTrialEligibility();
      }
    } catch (e) {
      print('Failed to load offerings: $e');
      rethrow;
    }
  }

  /// Load offerings only (without other data)
  Future<void> loadOfferingsOnly() async {
    try {
      final offering = await _revenueCatService.getOfferings();
      currentOffering.value = offering;
      if (offering != null) {
        currentOfferingId.value = offering.identifier;
      }
    } catch (e) {
      print('Failed to load offerings: $e');
      rethrow;
    }
  }

  /// Load customer information
  Future<void> loadCustomerInfo() async {
    try {
      final result = await _revenueCatService.getCustomerInfo();
      subscriptionStatus.value = _revenueCatService.getSubscriptionStatus();
    } catch (e) {
      print('Failed to load customer info: $e');
      rethrow;
    }
  }

  /// Load purchase history
  Future<void> loadPurchaseHistory() async {
    try {
      final history = await _revenueCatService.getPurchaseHistory();
      purchaseHistory.value = history;
    } catch (e) {
      print('Failed to load purchase history: $e');
      rethrow;
    }
  }

  /// Check trial eligibility for available packages
  Future<void> checkTrialEligibility() async {
    try {
      for (final package in availablePackages) {
        if (package.hasTrial) {
          final eligible = await _revenueCatService.isEligibleForTrial(
            package.package.storeProduct.identifier,
          );
          if (eligible) {
            isTrialEligible.value = true;
            break;
          }
        }
      }
    } catch (e) {
      print('Failed to check trial eligibility: $e');
    }
  }

  /// Present RevenueCat paywall (your "Default Plan")
  Future<void> presentRevenueCatPaywall() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // This will use your existing RevenueCat "Default Plan" paywall
      await _revenueCatService.presentPaywall();

      // After presenting the paywall, refresh subscription status
      await loadCustomerInfo();
    } catch (e) {
      errorMessage.value = 'Failed to present paywall: $e';
      print('Present paywall error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Purchase a subscription package
  Future<void> purchasePackage(SubscriptionPackage subscriptionPackage) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Check if user is eligible for trial
      if (subscriptionPackage.hasTrial) {
        final eligible = await _revenueCatService.isEligibleForTrial(
          subscriptionPackage.package.storeProduct.identifier,
        );
        if (!eligible) {
          Get.snackbar(
            'Trial Not Available',
            'You are not eligible for a free trial on this plan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Get.theme.colorScheme.error,
            colorText: Get.theme.colorScheme.onError,
          );
          return;
        }
      }

      await _revenueCatService.purchasePackage(subscriptionPackage.package);

      // Refresh subscription status and purchase history
      await Future.wait([loadCustomerInfo(), loadPurchaseHistory()]);

      Get.snackbar(
        'Success',
        subscriptionPackage.hasTrial
            ? 'Free trial started successfully!'
            : 'Subscription purchased successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
        duration: const Duration(seconds: 3),
      );

      // Close the paywall if purchase was successful
      if (hasActiveSubscription) {
        Get.back();
      }
    } catch (e) {
      errorMessage.value = 'Purchase failed: $e';
      print('Purchase error: $e');

      String userErrorMessage = 'Failed to purchase subscription';
      if (e.toString().contains('cancelled')) {
        userErrorMessage = 'Purchase was cancelled';
      } else if (e.toString().contains('network')) {
        userErrorMessage = 'Network error. Please check your connection.';
      } else if (e.toString().contains('payment')) {
        userErrorMessage = 'Payment error. Please try again.';
      }

      Get.snackbar(
        'Error',
        userErrorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Restore purchases
  Future<void> restorePurchases() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _revenueCatService.restorePurchases();

      // Refresh subscription status and purchase history
      await Future.wait([loadCustomerInfo(), loadPurchaseHistory()]);

      if (hasActiveSubscription) {
        Get.snackbar(
          'Success',
          'Purchases restored successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
        );

        // Close the paywall if user has active subscription
        Get.back();
      } else {
        Get.snackbar(
          'No Purchases Found',
          'No previous purchases were found to restore.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.secondary,
          colorText: Get.theme.colorScheme.onSecondary,
        );
      }
    } catch (e) {
      errorMessage.value = 'Restore failed: $e';
      print('Restore error: $e');

      Get.snackbar(
        'Error',
        'Failed to restore purchases: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if user has active subscription
  bool get hasActiveSubscription {
    return subscriptionStatus.value?.isActive ?? false;
  }

  /// Get subscription expiration date
  DateTime? get subscriptionExpirationDate {
    return subscriptionStatus.value?.expirationDate;
  }

  /// Get current product ID
  String? get currentProductId {
    return subscriptionStatus.value?.productId;
  }

  /// Get trial eligibility status
  bool get canStartTrial => isTrialEligible.value;

  /// Get purchase history
  List<String> get userPurchaseHistory => purchaseHistory;

  /// Get current offering ID (your "Default Plan")
  String get offeringId => currentOfferingId.value;

  /// Get current offering
  Offering? get currentOfferingValue => currentOffering.value;

  /// Clear error message
  void clearError() {
    errorMessage.value = '';
  }

  /// Refresh all data
  Future<void> refresh() async {
    await loadSubscriptionData();
  }

  /// Refresh configuration and reinitialize
  Future<void> refreshConfiguration() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Reset initialization state
      isInitialized.value = false;

      // Reinitialize with fresh configuration
      await initializeRevenueCat();

      if (isInitialized.value) {
        Get.snackbar(
          'Success',
          'Configuration refreshed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
        );
      }
    } catch (e) {
      errorMessage.value = 'Failed to refresh configuration: $e';
      print('Configuration refresh error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get configuration status for debugging
  Map<String, dynamic> getConfigurationStatus() {
    return _revenueCatService.getConfigurationStatus();
  }

  /// Check if configuration is valid
  bool get isConfigurationValid => _revenueCatService.isConfigurationValid();

  /// Check if a specific package has introductory pricing
  bool hasIntroductoryPricing(SubscriptionPackage package) {
    return _revenueCatService.hasIntroductoryPricing(package.package);
  }

  /// Get introductory price for a package
  String? getIntroductoryPrice(SubscriptionPackage package) {
    return _revenueCatService.getIntroductoryPrice(package.package);
  }

  /// Check if user can subscribe again based on local storage
  Future<bool> canSubscribeAgain() async {
    return await LocalStorageService.canSubscribeAgain();
  }

  /// Get subscription validation message
  Future<String> getSubscriptionValidationMessage() async {
    return await LocalStorageService.getSubscriptionSummary().then((summary) {
      final hasValid = summary['hasValidSubscription'] as bool? ?? false;
      final remainingDays = summary['remainingDays'] as int?;
      final isExpired = summary['isExpired'] as bool? ?? true;

      if (hasValid) {
        if (remainingDays != null && remainingDays <= 7) {
          return 'Your subscription expires in $remainingDays days. You can renew now or wait until expiration.';
        } else {
          return 'You already have an active subscription.';
        }
      } else if (isExpired) {
        return 'Your previous subscription has expired. You can subscribe again to regain access.';
      } else {
        return 'You can subscribe to premium features.';
      }
    });
  }

  /// Get local storage subscription summary
  Future<Map<String, dynamic>> getLocalSubscriptionSummary() async {
    return await LocalStorageService.getSubscriptionSummary();
  }

  /// Check if subscription is expiring soon
  Future<bool> isSubscriptionExpiringSoon() async {
    return await LocalStorageService.isSubscriptionExpiringSoon();
  }

  /// Check if subscription expired recently
  Future<bool> isSubscriptionExpiredRecently() async {
    return await LocalStorageService.isSubscriptionExpiredRecently();
  }

  /// Get remaining subscription days
  Future<int?> getRemainingDays() async {
    return await LocalStorageService.getRemainingDays();
  }

  /// Sync local storage with current subscription status
  Future<void> syncLocalStorage() async {
    try {
      if (hasActiveSubscription) {
        final expirationDate = subscriptionExpirationDate;
        final productId = currentProductId;

        if (expirationDate != null && productId != null) {
          await LocalStorageService.storeSubscriptionData(
            expirationDate: expirationDate,
            productId: productId,
            entitlementId:
                subscriptionStatus.value?.entitlementId ?? 'premium_access',
            purchaseDate: DateTime.now(),
            status: 'active',
          );
          print('Local storage synced with current subscription');
        }
      } else {
        // Clear local storage if no active subscription
        await LocalStorageService.clearSubscriptionData();
        print('Local storage cleared - no active subscription');
      }
    } catch (e) {
      print('Error syncing local storage: $e');
    }
  }
}
