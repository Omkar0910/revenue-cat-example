import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../routes/app_pages.dart';
import 'revenue_cat_paywall_launcher.dart';

/// Home view showing subscription status and navigation
class HomeView extends GetView<SubscriptionController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RevenueCat Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Configuration Error',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: controller.clearError,
                      child: const Text('Clear Error'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: controller.refreshConfiguration,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      child: const Text('Refresh Config'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (controller.isConfigurationValid == false) ...[
                  Text(
                    'Configuration Status:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ...controller.getConfigurationStatus().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            entry.value.toString().contains('Configured')
                                ? Icons.check_circle
                                : Icons.error,
                            size: 16,
                            color: entry.value.toString().contains('Configured')
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text('${entry.key}: ${entry.value}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Configuration Debug Card (only show in debug mode)
              if (controller.isConfigurationValid == false) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.orange.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning, color: Colors.orange, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'Configuration Issues Detected',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Some configuration values are missing or invalid. This may cause paywall functionality to fail.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: controller.refreshConfiguration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Fix Configuration'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Subscription Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: controller.hasActiveSubscription
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              controller.hasActiveSubscription
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: controller.hasActiveSubscription
                                  ? Colors.green
                                  : Colors.red,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Subscription Status',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  controller.hasActiveSubscription
                                      ? 'Active'
                                      : 'Inactive',
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: controller.hasActiveSubscription
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (controller.hasActiveSubscription) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.withOpacity(0.1),
                                Colors.green.withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.celebration,
                                    color: Colors.green,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Premium Active!',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (controller.subscriptionExpirationDate != null)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule,
                                      color: Colors.green.withOpacity(0.7),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Expires: ${_formatDate(controller.subscriptionExpirationDate!)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Colors.green.withOpacity(
                                              0.8,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              if (controller.currentProductId != null) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      color: Colors.green.withOpacity(0.7),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Plan: ${controller.currentProductId}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Colors.green.withOpacity(
                                              0.8,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.hasActiveSubscription
                          ? null
                          : () => Get.toNamed(Routes.subscription),
                      icon: Icon(
                        controller.hasActiveSubscription
                            ? Icons.check_circle
                            : Icons.subscriptions,
                      ),
                      label: Text(
                        controller.hasActiveSubscription
                            ? 'Subscription Active'
                            : 'View Plans',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: controller.hasActiveSubscription
                            ? Colors.green.withOpacity(0.1)
                            : Theme.of(context).colorScheme.secondary,
                        foregroundColor: controller.hasActiveSubscription
                            ? Colors.green
                            : Theme.of(context).colorScheme.onSecondary,
                        disabledBackgroundColor: Colors.green.withOpacity(0.1),
                        disabledForegroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Get.toNamed(Routes.premiumContent),
                      icon: Icon(
                        controller.hasActiveSubscription
                            ? Icons.star
                            : Icons.lock,
                        color: controller.hasActiveSubscription
                            ? Colors.green
                            : Colors.orange,
                      ),
                      label: Text(
                        controller.hasActiveSubscription
                            ? 'Premium Content'
                            : 'Locked Content',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: controller.hasActiveSubscription
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        foregroundColor: controller.hasActiveSubscription
                            ? Colors.green
                            : Colors.orange,
                        side: BorderSide(
                          color: controller.hasActiveSubscription
                              ? Colors.green.withOpacity(0.3)
                              : Colors.orange.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // RevenueCat Paywall Button
              if (!controller.hasActiveSubscription)
                FutureBuilder<bool>(
                  future: controller.canSubscribeAgain(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final canSubscribe = snapshot.data!;

                      if (canSubscribe) {
                        return RevenueCatPaywallButton(
                          text: 'Upgrade to Premium',
                          title: 'Unlock Premium Features',
                          message:
                              'Get unlimited access to all premium content using your RevenueCat subscription plan',
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                          ),
                          icon: const Icon(Icons.star),
                          onSuccess: () {
                            // Show enhanced success message
                            Get.snackbar(
                              '🎉 Welcome to Premium!',
                              'Your subscription is now active. Enjoy all premium features!',
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 5),
                              icon: const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                              ),
                              margin: const EdgeInsets.all(16),
                              borderRadius: 12,
                            );

                            // Refresh the controller to update UI
                            controller.refresh();
                          },
                        );
                      } else {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.orange,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'You have already subscribed to this plan. Please wait for the current subscription to expire before subscribing again.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.orange.shade800),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                ),

              const SizedBox(height: 24),

              // Features Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.featured_play_list,
                            color: Theme.of(context).colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'App Features',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildFeatureBadge(Icons.payment, 'RevenueCat'),
                          _buildFeatureBadge(Icons.storage, 'GetX'),
                          _buildFeatureBadge(
                            Icons.phone_android,
                            'Cross-Platform',
                          ),
                          _buildFeatureBadge(
                            Icons.subscriptions,
                            'Subscriptions',
                          ),
                          _buildFeatureBadge(Icons.star, 'Premium Content'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'About RevenueCat',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'This app uses RevenueCat to manage subscriptions. Your "Default Plan" paywall is configured in the RevenueCat dashboard.',
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Features:\n• RevenueCat integration\n• GetX state management\n• Platform-specific billing\n• Subscription management\n• RevenueCat "Default Plan" paywall',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: controller.hasActiveSubscription
          ? null
          : RevenueCatPaywallFAB(
              title: 'Quick Upgrade',
              message:
                  'Get premium access using your RevenueCat subscription plan',
              onSuccess: () {
                // Show enhanced success message
                Get.snackbar(
                  '🎉 Premium Activated!',
                  'Welcome to the premium experience! Your subscription is now active.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 5),
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );

                // Refresh the controller to update UI
                controller.refresh();
              },
            ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildFeatureBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: Theme.of(Get.context!).textTheme.bodySmall?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
