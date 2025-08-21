import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_storage_service.dart';

/// Service for managing user identification and RevenueCat user management
class UserManagementService {
  static const String _currentUserIdKey = 'current_user_id';
  static const String _revenueCatUserIdKey = 'revenue_cat_user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';

  /// Set the current app user ID and sync with RevenueCat
  static Future<void> setCurrentUser({
    required String userId,
    String? email,
    String? name,
  }) async {
    try {
      print('Setting current user: $userId');

      // Store user info in local storage
      await _storeUserInfo(userId: userId, email: email, name: name);

      // Set user ID in RevenueCat
      await _setRevenueCatUserId(userId);

      print('User $userId set successfully in RevenueCat');
    } catch (e) {
      print('Error setting current user: $e');
      rethrow;
    }
  }

  /// Get the current user ID
  static Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  /// Get the RevenueCat user ID
  static Future<String?> getRevenueCatUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_revenueCatUserIdKey);
  }

  /// Get user email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  /// Get user name
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  /// Check if user is logged in
  static Future<bool> isUserLoggedIn() async {
    final userId = await getCurrentUserId();
    return userId != null && userId.isNotEmpty;
  }

  /// Log out current user
  static Future<void> logoutUser() async {
    try {
      print('Logging out current user');

      // Clear user info from local storage
      await _clearUserInfo();

      // Log out from RevenueCat (this will create an anonymous user)
      await Purchases.logOut();

      print('User logged out successfully');
    } catch (e) {
      print('Error logging out user: $e');
      rethrow;
    }
  }

  /// Switch to a different user
  static Future<void> switchUser(
    String newUserId, {
    String? email,
    String? name,
  }) async {
    try {
      print('Switching to user: $newUserId');

      // Log out current user from RevenueCat
      await Purchases.logOut();

      // Set new user
      await setCurrentUser(userId: newUserId, email: email, name: name);

      print('Switched to user $newUserId successfully');
    } catch (e) {
      print('Error switching user: $e');
      rethrow;
    }
  }

  /// Get user summary information
  static Future<Map<String, dynamic>> getUserSummary() async {
    final userId = await getCurrentUserId();
    final revenueCatUserId = await getRevenueCatUserId();
    final email = await getUserEmail();
    final name = await getUserName();
    final isLoggedIn = await isUserLoggedIn();

    return {
      'userId': userId,
      'revenueCatUserId': revenueCatUserId,
      'email': email,
      'name': name,
      'isLoggedIn': isLoggedIn,
    };
  }

  /// Validate user ID format
  static bool isValidUserId(String userId) {
    // Basic validation - you can customize this based on your app's requirements
    return userId.isNotEmpty &&
        userId.length >= 3 &&
        userId.length <= 50 &&
        !userId.contains(' ') &&
        RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(userId);
  }

  /// Generate a unique user ID if needed
  static String generateUserId({String? prefix}) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    final prefixStr = prefix ?? 'user';
    return '${prefixStr}_$timestamp$random';
  }

  /// Store user information in local storage
  static Future<void> _storeUserInfo({
    required String userId,
    String? email,
    String? name,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.setString(_currentUserIdKey, userId),
      if (email != null) prefs.setString(_userEmailKey, email),
      if (name != null) prefs.setString(_userNameKey, name),
    ]);
  }

  /// Clear user information from local storage
  static Future<void> _clearUserInfo() async {
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.remove(_currentUserIdKey),
      prefs.remove(_revenueCatUserIdKey),
      prefs.remove(_userEmailKey),
      prefs.remove(_userNameKey),
    ]);
  }

  /// Set user ID in RevenueCat
  static Future<void> _setRevenueCatUserId(String userId) async {
    try {
      // Check if user ID is valid
      if (!isValidUserId(userId)) {
        throw Exception('Invalid user ID format: $userId');
      }

      // Log in to RevenueCat with the user ID
      final logInResult = await Purchases.logIn(userId);

      // Store the RevenueCat user ID
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _revenueCatUserIdKey,
        logInResult.customerInfo.originalAppUserId,
      );

      print(
        'RevenueCat user ID set: ${logInResult.customerInfo.originalAppUserId}',
      );
      print('App user ID: $userId');

      // Show success message
      Get.snackbar(
        'User Set',
        'User $userId is now connected to RevenueCat',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.person, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      print('Error setting RevenueCat user ID: $e');

      // Show error message
      Get.snackbar(
        'Error',
        'Failed to set user ID: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );

      rethrow;
    }
  }

  /// Get RevenueCat customer info for current user
  static Future<CustomerInfo?> getCurrentCustomerInfo() async {
    try {
      if (!await isUserLoggedIn()) {
        print('No user logged in');
        return null;
      }

      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo;
    } catch (e) {
      print('Error getting customer info: $e');
      return null;
    }
  }

  /// Check if current user has active subscription
  static Future<bool> hasActiveSubscription() async {
    try {
      final customerInfo = await getCurrentCustomerInfo();
      if (customerInfo == null) return false;

      return customerInfo.entitlements.active.isNotEmpty;
    } catch (e) {
      print('Error checking subscription status: $e');
      return false;
    }
  }

  /// Get user's subscription entitlements
  static Future<Map<String, dynamic>> getUserEntitlements() async {
    try {
      final customerInfo = await getCurrentCustomerInfo();
      if (customerInfo == null) return {};

      final entitlements = <String, dynamic>{};

      for (final entry in customerInfo.entitlements.all.entries) {
        final entitlement = entry.value;
        entitlements[entry.key] = {
          'isActive': entitlement.isActive,
          'expirationDate': entitlement.expirationDate,
          'productIdentifier': entitlement.productIdentifier,
          'willRenew': entitlement.willRenew,
        };
      }

      return entitlements;
    } catch (e) {
      print('Error getting user entitlements: $e');
      return {};
    }
  }

  /// Get user's purchase history
  static Future<List<Map<String, dynamic>>> getUserPurchaseHistory() async {
    try {
      final customerInfo = await getCurrentCustomerInfo();
      if (customerInfo == null) return [];

      final purchases = <Map<String, dynamic>>[];

      for (final purchase in customerInfo.allPurchaseDates.entries) {
        purchases.add({
          'productId': purchase.key,
          'purchaseDate': purchase.value.toString(),
        });
      }

      return purchases;
    } catch (e) {
      print('Error getting purchase history: $e');
      return [];
    }
  }

  /// Sync user data with RevenueCat
  static Future<void> syncUserData() async {
    try {
      final userId = await getCurrentUserId();
      if (userId == null) {
        print('No user ID to sync');
        return;
      }

      // Get current customer info
      final customerInfo = await getCurrentCustomerInfo();

      if (customerInfo != null) {
        // Update local storage with latest RevenueCat data
        await _updateLocalStorageWithCustomerInfo(customerInfo);
        print('User data synced successfully');
      } else {
        print('No customer info available for sync');
      }
    } catch (e) {
      print('Error syncing user data: $e');
    }
  }

  /// Update local storage with customer info
  static Future<void> _updateLocalStorageWithCustomerInfo(
    CustomerInfo customerInfo,
  ) async {
    try {
      // Update RevenueCat user ID
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _revenueCatUserIdKey,
        customerInfo.originalAppUserId,
      );

      // Update subscription data if available
      final entitlements = customerInfo.entitlements.active;
      if (entitlements.isNotEmpty) {
        final activeEntitlement = entitlements.values.first;
        if (activeEntitlement.expirationDate != null) {
          final expirationDate = DateTime.parse(
            activeEntitlement.expirationDate!,
          );
          await LocalStorageService.storeSubscriptionExpiration(expirationDate);
          await LocalStorageService.storeSubscriptionProductId(
            activeEntitlement.productIdentifier,
          );
          await LocalStorageService.storeSubscriptionStatus('active');
        }
      }
    } catch (e) {
      print('Error updating local storage with customer info: $e');
    }
  }
}
