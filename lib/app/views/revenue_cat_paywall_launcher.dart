import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../services/payment_result_handler.dart';
import '../services/creator_context_service.dart';

/// Simple launcher for RevenueCat's "Default Plan" paywall
class RevenueCatPaywallLauncher extends StatefulWidget {
  final String? title;
  final String? message;
  final VoidCallback? onSuccess;
  final VoidCallback? onClose;

  const RevenueCatPaywallLauncher({
    super.key,
    this.title,
    this.message,
    this.onSuccess,
    this.onClose,
  });

  /// Show the RevenueCat paywall as a modal
  static Future<void> show({
    String? title,
    String? message,
    VoidCallback? onSuccess,
    VoidCallback? onClose,
  }) async {
    await Get.to(
      () => RevenueCatPaywallLauncher(
        title: title,
        message: message,
        onSuccess: onSuccess,
        onClose: onClose,
      ),
      fullscreenDialog: true,
      transition: Transition.fadeIn,
    );
  }

  @override
  State<RevenueCatPaywallLauncher> createState() =>
      _RevenueCatPaywallLauncherState();
}

class _RevenueCatPaywallLauncherState extends State<RevenueCatPaywallLauncher> {
  dynamic _lastPaywallResult;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      init: SubscriptionController(),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            widget.onClose?.call();
            return true;
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            appBar: AppBar(
              title: Text(widget.title ?? 'Upgrade to Premium'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  widget.onClose?.call();
                  Get.back();
                },
              ),
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Header
                    Icon(
                      Icons.star,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.title ?? 'Unlock Premium Features',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.message ??
                          'Get unlimited access to all premium content and features with your RevenueCat subscription plan.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Current Offering Info
                    // if (controller.offeringId.isNotEmpty)
                    //   Container(
                    //     padding: const EdgeInsets.all(16),
                    //     decoration: BoxDecoration(
                    //       color: Theme.of(
                    //         context,
                    //       ).colorScheme.primaryContainer.withOpacity(0.1),
                    //       borderRadius: BorderRadius.circular(12),
                    //       border: Border.all(
                    //         color: Theme.of(
                    //           context,
                    //         ).colorScheme.primaryContainer.withOpacity(0.3),
                    //       ),
                    //     ),
                    //     child: Column(
                    //       children: [
                    //         Text(
                    //           'Current Plan Available',
                    //           style: Theme.of(context).textTheme.titleMedium
                    //               ?.copyWith(fontWeight: FontWeight.w600),
                    //         ),
                    //         const SizedBox(height: 8),
                    //         Text(
                    //           controller.offeringId,
                    //           style: Theme.of(context).textTheme.bodyMedium
                    //               ?.copyWith(
                    //                 color: Theme.of(
                    //                   context,
                    //                 ).colorScheme.primary,
                    //                 fontWeight: FontWeight.w500,
                    //               ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    const SizedBox(height: 32),

                    // Creator Context Display
                    FutureBuilder<Map<String, String?>>(
                      future: CreatorContextService.getCurrentCreatorContext(),
                      builder: (context, snapshot) {
                        final creatorContext = snapshot.data;
                        final hasContext =
                            creatorContext != null &&
                            creatorContext['creatorId'] != null;

                        if (!hasContext) return const SizedBox.shrink();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.person,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Subscribing to Creator',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                creatorContext!['creatorName'] ??
                                    'Unknown Creator',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (creatorContext['category'] != null)
                                Text(
                                  'Category: ${creatorContext['category']}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              if (creatorContext['subscriptionType'] != null)
                                Text(
                                  'Type: ${creatorContext['subscriptionType']}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Launch Paywall Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () async {
                                try {
                                  // Check if user can subscribe again
                                  final canSubscribe =
                                      await PaymentResultHandler.canSubscribeAgain();
                                  if (!canSubscribe) {
                                    final message =
                                        await PaymentResultHandler.getSubscriptionValidationMessage();
                                    Get.snackbar(
                                      'Subscription Active',
                                      message,
                                      snackPosition: SnackPosition.TOP,
                                      backgroundColor: Colors.orange,
                                      colorText: Colors.white,
                                      duration: const Duration(seconds: 4),
                                      icon: const Icon(
                                        Icons.info,
                                        color: Colors.white,
                                      ),
                                      margin: const EdgeInsets.all(16),
                                      borderRadius: 12,
                                    );
                                    return;
                                  }

                                  // Use RevenueCat's built-in paywall
                                  PaywallResult result =
                                      await RevenueCatUI.presentPaywall(
                                        offering:
                                            controller.currentOfferingValue,
                                      );

                                  // Store the result for display
                                  setState(() {
                                    _lastPaywallResult = result;
                                  });

                                  print('Paywall result: $result');
                                  print(
                                    'Paywall closed, processing payment result...',
                                  );

                                  // Handle the paywall result in the controller
                                  await controller.handlePaywallResult(result);

                                  // Process the payment result with our handler for UI feedback
                                  await PaymentResultHandler.handlePaymentResult(
                                    result,
                                    controller,
                                  );

                                  // Check if subscription status actually changed (purchased)
                                  if (controller.hasStatusChanged &&
                                      controller.hasActiveSubscription) {
                                    print('User now has active subscription!');
                                    // Show success state and close after delay
                                    _showSuccessState();
                                  } else {
                                    print(
                                      'Subscription status unchanged or not active',
                                    );
                                    // Show completion message but preserve initial status
                                    _showCompletionMessage();
                                  }
                                } catch (e) {
                                  print('Failed to present paywall: $e');
                                  Get.snackbar(
                                    'Error',
                                    'Failed to show subscription plans. Please try again.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor:
                                        Get.theme.colorScheme.error,
                                    colorText: Get.theme.colorScheme.onError,
                                  );
                                  // Fallback to subscription view
                                  await Get.toNamed('/subscription');
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'View Subscription Plans',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // User Management Row
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => _restorePurchases(controller),
                            icon: const Icon(Icons.restore),
                            label: const Text('Restore Purchases'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => _showUserManagement(),
                            icon: const Icon(Icons.person),
                            label: const Text('Change User'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Paywall Result Display
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.code,
                                color: Colors.grey[600],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Paywall Result',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This shows the result from the RevenueCat paywall after payment completion.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            height: 120,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.5),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: SelectableText(
                                _formatPaywallResult(_lastPaywallResult),
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _lastPaywallResult == null
                                      ? null
                                      : () {
                                          // Copy result to clipboard
                                          Clipboard.setData(
                                            ClipboardData(
                                              text: _formatPaywallResult(
                                                _lastPaywallResult,
                                              ),
                                            ),
                                          );
                                          Get.snackbar(
                                            'Copied!',
                                            'Paywall result copied to clipboard',
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.green,
                                            colorText: Colors.white,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          );
                                        },
                                  icon: const Icon(Icons.copy, size: 16),
                                  label: const Text('Copy Result'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    minimumSize: const Size(0, 36),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    _lastPaywallResult = null;
                                  },
                                  icon: const Icon(Icons.clear, size: 16),
                                  label: const Text('Clear'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    minimumSize: const Size(0, 36),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Info Text
                    Text(
                      'Your subscription will be managed through RevenueCat and can be cancelled anytime in your device settings.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSuccessState() {
    // Show success snackbar
    Get.snackbar(
      '🎉 Payment Successful!',
      'Welcome to Premium! Your subscription is now active.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );

    // Call success callback
    widget.onSuccess?.call();

    // Close the launcher after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      Get.back();
    });
  }

  void _showCompletionMessage() {
    // Show completion message
    Get.snackbar(
      'Payment Completed',
      'Thank you for your purchase! Please wait while we process your subscription.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.info, color: Colors.white),
    );

    // Close the launcher after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      Get.back();
    });
  }

  String _formatPaywallResult(dynamic result) {
    if (result == null) {
      return 'No paywall result available yet.\n\nComplete a payment to see the result here.';
    }

    try {
      // Try to convert to JSON-like string
      if (result is Map) {
        return _mapToJsonString(result);
      } else if (result is List) {
        return _listToJsonString(result);
      } else {
        return result.toString();
      }
    } catch (e) {
      return 'Error formatting result: $e\n\nRaw result: $result';
    }
  }

  String _mapToJsonString(Map map) {
    final buffer = StringBuffer();
    buffer.writeln('{');

    map.forEach((key, value) {
      final formattedValue = _formatValue(value);
      buffer.writeln('  "$key": $formattedValue,');
    });

    // Remove last comma and newline
    final result = buffer.toString();
    if (result.endsWith(',\n')) {
      return result.substring(0, result.length - 2) + '\n}';
    }
    return result + '}';
  }

  String _listToJsonString(List list) {
    final buffer = StringBuffer();
    buffer.writeln('[');

    for (final item in list) {
      final formattedItem = _formatValue(item);
      buffer.writeln('  $formattedItem,');
    }

    // Remove last comma and newline
    final result = buffer.toString();
    if (result.endsWith(',\n')) {
      return result.substring(0, result.length - 2) + '\n]';
    }
    return result + ']';
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'null';
    if (value is String) return '"$value"';
    if (value is num || value is bool) return value.toString();
    if (value is Map) return _mapToJsonString(value);
    if (value is List) return _listToJsonString(value);
    return '"${value.toString()}"';
  }

  void _showUserManagement() {
    // Navigate to user management view
    Get.toNamed('/user-management');
  }

  void _restorePurchases(SubscriptionController controller) async {
    try {
      await controller.restorePurchases();

      // Check if restore was successful and status changed
      if (controller.hasStatusChanged && controller.hasActiveSubscription) {
        widget.onSuccess?.call();
        Get.back(); // Close the launcher
      } else {
        // No status change, show message but preserve initial status
        Get.snackbar(
          'No Changes',
          'No new purchases were found to restore.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.info, color: Colors.white),
        );
      }
    } catch (e) {
      print('Failed to restore purchases: $e');
      // Reset to initial status on error
      controller.resetToInitialStatus();
    }
  }
}

/// Simple button to launch the RevenueCat paywall
class RevenueCatPaywallButton extends StatelessWidget {
  final String text;
  final String? title;
  final String? message;
  final VoidCallback? onSuccess;
  final VoidCallback? onClose;
  final ButtonStyle? style;
  final Widget? icon;

  const RevenueCatPaywallButton({
    super.key,
    required this.text,
    this.title,
    this.message,
    this.onSuccess,
    this.onClose,
    this.style,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        RevenueCatPaywallLauncher.show(
          title: title,
          message: message,
          onSuccess: onSuccess,
          onClose: onClose,
        );
      },
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Text(text),
        ],
      ),
    );
  }
}

/// Floating action button to launch the RevenueCat paywall
class RevenueCatPaywallFAB extends StatelessWidget {
  final String? title;
  final String? message;
  final VoidCallback? onSuccess;
  final VoidCallback? onClose;
  final Widget? icon;
  final String? tooltip;

  const RevenueCatPaywallFAB({
    super.key,
    this.title,
    this.message,
    this.onSuccess,
    this.onClose,
    this.icon,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        RevenueCatPaywallLauncher.show(
          title: title,
          message: message,
          onSuccess: onSuccess,
          onClose: onClose,
        );
      },
      icon: icon ?? const Icon(Icons.star),
      label: const Text('Premium'),
      tooltip: tooltip ?? 'Upgrade to Premium',
    );
  }
}
