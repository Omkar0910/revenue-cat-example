import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing local storage of subscription data
class LocalStorageService {
  static const String _subscriptionExpirationKey = 'subscription_expiration';
  static const String _subscriptionProductIdKey = 'subscription_product_id';
  static const String _subscriptionEntitlementIdKey =
      'subscription_entitlement_id';
  static const String _subscriptionPurchaseDateKey =
      'subscription_purchase_date';
  static const String _subscriptionStatusKey = 'subscription_status';

  /// Store subscription expiration date
  static Future<void> storeSubscriptionExpiration(
    DateTime expirationDate,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _subscriptionExpirationKey,
      expirationDate.toIso8601String(),
    );
  }

  /// Get stored subscription expiration date
  static Future<DateTime?> getSubscriptionExpiration() async {
    final prefs = await SharedPreferences.getInstance();
    final expirationString = prefs.getString(_subscriptionExpirationKey);
    if (expirationString != null) {
      try {
        return DateTime.parse(expirationString);
      } catch (e) {
        print('Error parsing expiration date: $e');
        return null;
      }
    }
    return null;
  }

  /// Store subscription product ID
  static Future<void> storeSubscriptionProductId(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subscriptionProductIdKey, productId);
  }

  /// Get stored subscription product ID
  static Future<String?> getSubscriptionProductId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_subscriptionProductIdKey);
  }

  /// Store subscription entitlement ID
  static Future<void> storeSubscriptionEntitlementId(
    String entitlementId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subscriptionEntitlementIdKey, entitlementId);
  }

  /// Get stored subscription entitlement ID
  static Future<String?> getSubscriptionEntitlementId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_subscriptionEntitlementIdKey);
  }

  /// Store subscription purchase date
  static Future<void> storeSubscriptionPurchaseDate(
    DateTime purchaseDate,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _subscriptionPurchaseDateKey,
      purchaseDate.toIso8601String(),
    );
  }

  /// Get stored subscription purchase date
  static Future<DateTime?> getSubscriptionPurchaseDate() async {
    final prefs = await SharedPreferences.getInstance();
    final purchaseString = prefs.getString(_subscriptionPurchaseDateKey);
    if (purchaseString != null) {
      try {
        return DateTime.parse(purchaseString);
      } catch (e) {
        print('Error parsing purchase date: $e');
        return null;
      }
    }
    return null;
  }

  /// Store subscription status
  static Future<void> storeSubscriptionStatus(String status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subscriptionStatusKey, status);
  }

  /// Get stored subscription status
  static Future<String?> getSubscriptionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_subscriptionStatusKey);
  }

  /// Store complete subscription data
  static Future<void> storeSubscriptionData({
    required DateTime expirationDate,
    required String productId,
    required String entitlementId,
    required DateTime purchaseDate,
    required String status,
  }) async {
    await Future.wait([
      storeSubscriptionExpiration(expirationDate),
      storeSubscriptionProductId(productId),
      storeSubscriptionEntitlementId(entitlementId),
      storeSubscriptionPurchaseDate(purchaseDate),
      storeSubscriptionStatus(status),
    ]);
  }

  /// Clear all subscription data
  static Future<void> clearSubscriptionData() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_subscriptionExpirationKey),
      prefs.remove(_subscriptionProductIdKey),
      prefs.remove(_subscriptionEntitlementIdKey),
      prefs.remove(_subscriptionPurchaseDateKey),
      prefs.remove(_subscriptionStatusKey),
    ]);
  }

  /// Check if subscription is expired based on local storage
  static Future<bool> isSubscriptionExpired() async {
    final expirationDate = await getSubscriptionExpiration();
    if (expirationDate == null) return true;

    return DateTime.now().isAfter(expirationDate);
  }

  /// Check if user has a valid subscription based on local storage
  static Future<bool> hasValidLocalSubscription() async {
    final expirationDate = await getSubscriptionExpiration();
    if (expirationDate == null) return false;

    return DateTime.now().isBefore(expirationDate);
  }

  /// Get remaining subscription days
  static Future<int?> getRemainingDays() async {
    final expirationDate = await getSubscriptionExpiration();
    if (expirationDate == null) return null;

    final now = DateTime.now();
    if (now.isAfter(expirationDate)) return 0;

    return expirationDate.difference(now).inDays;
  }

  /// Validate if user can subscribe again (check for active subscription)
  static Future<bool> canSubscribeAgain() async {
    final hasValid = await hasValidLocalSubscription();
    return !hasValid;
  }

  /// Get subscription summary for display
  static Future<Map<String, dynamic>> getSubscriptionSummary() async {
    final expirationDate = await getSubscriptionExpiration();
    final productId = await getSubscriptionProductId();
    final entitlementId = await getSubscriptionEntitlementId();
    final purchaseDate = await getSubscriptionPurchaseDate();
    final status = await getSubscriptionStatus();
    final isExpired = await isSubscriptionExpired();
    final remainingDays = await getRemainingDays();

    return {
      'expirationDate': expirationDate,
      'productId': productId,
      'entitlementId': entitlementId,
      'purchaseDate': purchaseDate,
      'status': status,
      'isExpired': isExpired,
      'remainingDays': remainingDays,
      'hasValidSubscription': !isExpired,
    };
  }

  /// Check if subscription is about to expire (within 7 days)
  static Future<bool> isSubscriptionExpiringSoon() async {
    final remainingDays = await getRemainingDays();
    return remainingDays != null && remainingDays <= 7 && remainingDays > 0;
  }

  /// Check if subscription expired recently (within last 30 days)
  static Future<bool> isSubscriptionExpiredRecently() async {
    final expirationDate = await getSubscriptionExpiration();
    if (expirationDate == null) return false;

    final now = DateTime.now();
    final daysSinceExpiration = now.difference(expirationDate).inDays;

    return daysSinceExpiration <= 30 && daysSinceExpiration >= 0;
  }
}
