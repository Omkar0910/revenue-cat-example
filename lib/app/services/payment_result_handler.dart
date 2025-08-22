import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../controllers/subscription_controller.dart';
import 'local_storage_service.dart';

/// Service to handle different payment result statuses from RevenueCat paywall
class PaymentResultHandler {
  static const String _purchasedStatus = 'purchased';
  static const String _cancelledStatus = 'cancelled';
  static const String _errorStatus = 'error';

  /// Process payment result and handle different statuses
  static Future<void> handlePaymentResult(
    dynamic paywallResult,
    SubscriptionController controller,
  ) async {
    try {
      print('Processing payment result: $paywallResult');

      // Extract status from paywall result
      final status = _extractStatus(paywallResult);
      print('Extracted status: $status');

      switch (status) {
        case _purchasedStatus:
          await _handlePurchasedStatus(paywallResult, controller);
          break;
        case _cancelledStatus:
          await _handleCancelledStatus(controller);
          break;
        case _errorStatus:
          await _handleErrorStatus(paywallResult, controller);
          break;
        default:
          await _handleUnknownStatus(paywallResult, controller);
          break;
      }
    } catch (e) {
      print('Error handling payment result: $e');
      await _handleErrorStatus(
        'Error processing payment result: $e',
        controller,
      );
    }
  }

  /// Handle successful purchase
  static Future<void> _handlePurchasedStatus(
    dynamic paywallResult,
    SubscriptionController controller,
  ) async {
    try {
      print('Processing successful purchase...');

      // Show loading state
      controller.isLoading.value = true;

      // Refresh subscription data from RevenueCat
      await controller.refresh();

      // Check if subscription is now active
      if (controller.hasActiveSubscription) {
        print('Subscription confirmed active, storing data...');

        // Store subscription data in local storage
        await _storeSubscriptionData(controller);

        // Show success message
        _showSuccessMessage();

        // Call success callback if available
        // This will be handled by the paywall launcher

        print('Purchase processed successfully!');
      } else {
        print('Subscription not active after purchase, showing error...');
        _showPurchaseError(
          'Purchase completed but subscription not activated. Please contact support.',
        );

        // Reset to initial status since purchase didn't work
        controller.resetToInitialStatus();
      }
    } catch (e) {
      print('Error processing purchase: $e');
      _showPurchaseError('Error processing purchase: $e');

      // Reset to initial status on error
      controller.resetToInitialStatus();
    } finally {
      controller.isLoading.value = false;
    }
  }

  /// Handle cancelled purchase
  static Future<void> _handleCancelledStatus(
    SubscriptionController controller,
  ) async {
    print('Purchase was cancelled by user');

    // Reset to initial subscription status and stop all loaders
    controller.resetToInitialStatus();
    controller.isLoading.value = false;

    Get.snackbar(
      'Purchase Cancelled',
      'You cancelled the purchase. You can try again anytime.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.cancel, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Handle purchase error
  static Future<void> _handleErrorStatus(
    dynamic paywallResult,
    SubscriptionController controller,
  ) async {
    print('Purchase error occurred: $paywallResult');

    // Reset to initial subscription status and stop all loaders
    controller.resetToInitialStatus();
    controller.isLoading.value = false;

    String errorMessage = 'An error occurred during purchase.';

    // Try to extract more specific error information
    if (paywallResult is String) {
      if (paywallResult.contains('network') ||
          paywallResult.contains('connection')) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else if (paywallResult.contains('payment') ||
          paywallResult.contains('card')) {
        errorMessage =
            'Payment error. Please check your payment method and try again.';
      } else if (paywallResult.contains('cancelled')) {
        errorMessage = 'Purchase was cancelled.';
      }
    }

    _showPurchaseError(errorMessage);
  }

  /// Handle unknown status
  static Future<void> _handleUnknownStatus(
    dynamic paywallResult,
    SubscriptionController controller,
  ) async {
    print('Unknown payment status: $paywallResult');

    // Try to refresh subscription status to see if it worked
    await controller.refresh();

    if (controller.hasActiveSubscription && controller.hasStatusChanged) {
      // Subscription is active and status changed, treat as success
      await _storeSubscriptionData(controller);
      _showSuccessMessage();
    } else {
      // No status change or subscription not active, preserve initial status
      controller.resetToInitialStatus();
      controller.isLoading.value = false;

      // Show generic completion message
      Get.snackbar(
        'Payment Completed',
        'Thank you for your purchase! Please wait while we process your subscription.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.info, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  /// Store subscription data in local storage
  static Future<void> _storeSubscriptionData(
    SubscriptionController controller,
  ) async {
    try {
      final expirationDate = controller.subscriptionExpirationDate;
      final productId = controller.currentProductId;

      if (expirationDate != null && productId != null) {
        await LocalStorageService.storeSubscriptionData(
          expirationDate: expirationDate,
          productId: productId,
          entitlementId:
              controller.subscriptionStatus.value?.entitlementId ??
              'premium_access',
          purchaseDate: DateTime.now(),
          status: 'active',
        );

        print('Subscription data stored successfully in local storage');
      } else {
        print('Warning: Missing subscription data for local storage');
      }
    } catch (e) {
      print('Error storing subscription data: $e');
    }
  }

  /// Extract status from paywall result
  static String _extractStatus(dynamic paywallResult) {
    if (paywallResult == null) return 'unknown';

    try {
      // Handle different result types
      if (paywallResult is String) {
        final lowerResult = paywallResult.toLowerCase();
        if (lowerResult.contains('purchased') ||
            lowerResult.contains('success')) {
          return _purchasedStatus;
        } else if (lowerResult.contains('cancelled') ||
            lowerResult.contains('cancel')) {
          return _cancelledStatus;
        } else if (lowerResult.contains('error') ||
            lowerResult.contains('fail')) {
          return _errorStatus;
        }
      } else if (paywallResult is Map) {
        // Check for status field
        final status = paywallResult['status']?.toString().toLowerCase();
        if (status != null) {
          if (status.contains('purchased') || status.contains('success')) {
            return _purchasedStatus;
          } else if (status.contains('cancelled') ||
              status.contains('cancel')) {
            return _cancelledStatus;
          } else if (status.contains('error') || status.contains('fail')) {
            return _errorStatus;
          }
        }

        // Check for other indicators
        if (paywallResult.containsKey('purchased') ||
            paywallResult.containsKey('success')) {
          return _purchasedStatus;
        } else if (paywallResult.containsKey('cancelled') ||
            paywallResult.containsKey('cancel')) {
          return _cancelledStatus;
        } else if (paywallResult.containsKey('error') ||
            paywallResult.containsKey('fail')) {
          return _errorStatus;
        }
      }

      // Default to unknown if we can't determine status
      return 'unknown';
    } catch (e) {
      print('Error extracting status: $e');
      return 'unknown';
    }
  }

  /// Show success message
  static void _showSuccessMessage() {
    Get.snackbar(
      '🎉 Premium Unlocked!',
      'Welcome to premium! Your subscription is now active.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.check_circle, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Show purchase error message
  static void _showPurchaseError(String message) {
    Get.snackbar(
      'Purchase Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.error, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Validate if user can subscribe again
  static Future<bool> canSubscribeAgain() async {
    try {
      // Check local storage first
      final canSubscribe = await LocalStorageService.canSubscribeAgain();

      if (!canSubscribe) {
        // Check if subscription is expiring soon
        final isExpiringSoon =
            await LocalStorageService.isSubscriptionExpiringSoon();
        if (isExpiringSoon) {
          return true; // Allow renewal if expiring soon
        }

        // Check if subscription expired recently
        final expiredRecently =
            await LocalStorageService.isSubscriptionExpiredRecently();
        if (expiredRecently) {
          return true; // Allow resubscription if expired recently
        }
      }

      return canSubscribe;
    } catch (e) {
      print('Error checking subscription eligibility: $e');
      return true; // Default to allowing subscription if there's an error
    }
  }

  /// Get subscription validation message
  static Future<String> getSubscriptionValidationMessage() async {
    try {
      final summary = await LocalStorageService.getSubscriptionSummary();
      final hasValid = summary['hasValidSubscription'] as bool? ?? false;
      final remainingDays = summary['remainingDays'] as int?;
      final isExpiringSoon =
          await LocalStorageService.isSubscriptionExpiringSoon();

      if (hasValid) {
        if (isExpiringSoon && remainingDays != null) {
          return 'Your subscription expires in $remainingDays days. You can renew now or wait until expiration.';
        } else {
          return 'You already have an active subscription.';
        }
      } else {
        final expiredRecently =
            await LocalStorageService.isSubscriptionExpiredRecently();
        if (expiredRecently) {
          return 'Your previous subscription has expired. You can subscribe again to regain access.';
        } else {
          return 'You can subscribe to premium features.';
        }
      }
    } catch (e) {
      print('Error getting validation message: $e');
      return 'You can subscribe to premium features.';
    }
  }
}
