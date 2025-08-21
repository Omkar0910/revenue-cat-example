import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'subscription_view.dart';
import '../controllers/subscription_controller.dart';

/// A simple widget to launch the paywall from anywhere in the app
class PaywallLauncher extends StatelessWidget {
  final String? title;
  final String? message;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final VoidCallback? onSuccess;

  const PaywallLauncher({
    super.key,
    this.title,
    this.message,
    this.showCloseButton = true,
    this.onClose,
    this.onSuccess,
  });

  /// Show the paywall as a modal
  static Future<void> show({
    String? title,
    String? message,
    bool showCloseButton = true,
    VoidCallback? onClose,
    VoidCallback? onSuccess,
  }) async {
    await Get.to(
      () => PaywallLauncher(
        title: title,
        message: message,
        showCloseButton: showCloseButton,
        onClose: onClose,
        onSuccess: onSuccess,
      ),
      fullscreenDialog: true,
      transition: Transition.fadeIn,
    );
  }

  /// Show the paywall as a bottom sheet
  static Future<void> showBottomSheet({
    String? title,
    String? message,
    bool showCloseButton = true,
    VoidCallback? onClose,
    VoidCallback? onSuccess,
  }) async {
    await Get.bottomSheet(
      PaywallLauncher(
        title: title,
        message: message,
        showCloseButton: showCloseButton,
        onClose: onClose,
        onSuccess: onSuccess,
      ),
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      init: SubscriptionController(),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            onClose?.call();
            return true;
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: SafeArea(
              child: Column(
                children: [
                  // Custom Header
                  if (title != null || message != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primaryContainer,
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          if (showCloseButton)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    onClose?.call();
                                    Get.back();
                                  },
                                ),
                              ],
                            ),
                          if (title != null) ...[
                            Text(
                              title!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (message != null)
                            Text(
                              message!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),

                  // Subscription View
                  Expanded(child: SubscriptionView()),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A simple button widget to launch the paywall
class PaywallButton extends StatelessWidget {
  final String text;
  final String? title;
  final String? message;
  final bool showAsBottomSheet;
  final VoidCallback? onClose;
  final VoidCallback? onSuccess;
  final ButtonStyle? style;
  final Widget? icon;

  const PaywallButton({
    super.key,
    required this.text,
    this.title,
    this.message,
    this.showAsBottomSheet = false,
    this.onClose,
    this.onSuccess,
    this.style,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        if (showAsBottomSheet) {
          PaywallLauncher.showBottomSheet(
            title: title,
            message: message,
            onClose: onClose,
            onSuccess: onSuccess,
          );
        } else {
          PaywallLauncher.show(
            title: title,
            message: message,
            onClose: onClose,
            onSuccess: onSuccess,
          );
        }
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

/// A floating action button to launch the paywall
class PaywallFAB extends StatelessWidget {
  final String? title;
  final String? message;
  final bool showAsBottomSheet;
  final VoidCallback? onClose;
  final VoidCallback? onSuccess;
  final Widget? icon;
  final String? tooltip;

  const PaywallFAB({
    super.key,
    this.title,
    this.message,
    this.showAsBottomSheet = false,
    this.onClose,
    this.onSuccess,
    this.icon,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        if (showAsBottomSheet) {
          PaywallLauncher.showBottomSheet(
            title: title,
            message: message,
            onClose: onClose,
            onSuccess: onSuccess,
          );
        } else {
          PaywallLauncher.show(
            title: title,
            message: message,
            onClose: onClose,
            onSuccess: onSuccess,
          );
        }
      },
      icon: icon ?? const Icon(Icons.star),
      label: const Text('Premium'),
      tooltip: tooltip ?? 'Upgrade to Premium',
    );
  }
}
