import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../routes/app_pages.dart';

/// Middleware to protect premium routes from unauthorized access
class SubscriptionGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    // Get the subscription controller
    final controller = Get.find<SubscriptionController>();

    // Check if user has active subscription
    if (!controller.hasActiveSubscription) {
      // Redirect to subscription page with a message
      Get.snackbar(
        'Premium Access Required',
        'This content requires a premium subscription. Please upgrade to continue.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.lock, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );

      // Redirect to subscription page
      return const RouteSettings(name: Routes.subscription);
    }

    // User has subscription, allow access
    return null;
  }

  @override
  int? get priority => 1;
}
