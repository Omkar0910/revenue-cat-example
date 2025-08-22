import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../services/user_management_service.dart';
import '../services/creator_context_service.dart';
import 'revenue_cat_paywall_launcher.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      init: SubscriptionController(),
      builder: (controller) {
        // Preserve initial subscription status on page load
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.onPageNavigation();
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('RevenueCat Example'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subscription Status Display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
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
                              controller.hasActiveSubscription
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: controller.hasActiveSubscription
                                  ? Colors.green
                                  : Colors.red,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Subscription Status',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildStatusRow(
                          'Current Status:',
                          controller.hasActiveSubscription
                              ? 'Active'
                              : 'Inactive',
                        ),
                        _buildStatusRow(
                          'Initial Status:',
                          controller.initialSubscriptionStatus?.isActive == true
                              ? 'Active'
                              : 'Inactive',
                        ),
                        _buildStatusRow(
                          'Status Changed:',
                          controller.hasStatusChanged ? 'Yes' : 'No',
                        ),
                        if (controller.hasActiveSubscription) ...[
                          _buildStatusRow(
                            'Expires:',
                            controller.subscriptionExpirationDate
                                    ?.toString()
                                    .split(' ')[0] ??
                                'Unknown',
                          ),
                          _buildStatusRow(
                            'Product ID:',
                            controller.currentProductId ?? 'Unknown',
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // User ID Display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.secondaryContainer.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.secondary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Current User',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FutureBuilder<String?>(
                          future: UserManagementService.getCurrentUserId(),
                          builder: (context, snapshot) {
                            final userId = snapshot.data;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStatusRow(
                                  'User ID:',
                                  userId ?? 'Not Set',
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            Get.toNamed('/user-management'),
                                        icon: const Icon(Icons.manage_accounts),
                                        label: const Text('Manage User'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.all(12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _generateNewUserId(),
                                        icon: const Icon(Icons.auto_awesome),
                                        label: const Text('Generate ID'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.all(12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Creator Context Display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.tertiaryContainer.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.tertiaryContainer.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.people,
                              color: Theme.of(context).colorScheme.tertiary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Creator Context',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FutureBuilder<Map<String, String?>>(
                          future:
                              CreatorContextService.getCurrentCreatorContext(),
                          builder: (context, snapshot) {
                            final creatorContext = snapshot.data;
                            final hasContext =
                                creatorContext != null &&
                                creatorContext['creatorId'] != null;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStatusRow(
                                  'Current Creator:',
                                  hasContext
                                      ? (creatorContext!['creatorName'] ??
                                            'Unknown')
                                      : 'Not Set',
                                ),
                                if (hasContext) ...[
                                  _buildStatusRow(
                                    'Creator ID:',
                                    creatorContext!['creatorId'] ?? 'Unknown',
                                  ),
                                  if (creatorContext['category'] != null)
                                    _buildStatusRow(
                                      'Category:',
                                      creatorContext['category']!,
                                    ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            Get.toNamed('/creator-context'),
                                        icon: const Icon(Icons.people),
                                        label: const Text('Manage Creators'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(
                                            context,
                                          ).colorScheme.tertiary,
                                          foregroundColor: Theme.of(
                                            context,
                                          ).colorScheme.onTertiary,
                                          padding: const EdgeInsets.all(12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _openPaywallWithCreatorContext(),
                                        icon: const Icon(Icons.shopping_cart),
                                        label: const Text(
                                          'Subscribe to Creator',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.all(12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _debugCreatorAttributes(),
                                    icon: const Icon(Icons.bug_report),
                                    label: const Text(
                                      'Debug Creator Attributes',
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.all(8),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Actions
                  if (!controller.hasActiveSubscription) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          RevenueCatPaywallLauncher.show(
                            title: 'Upgrade to Premium',
                            message:
                                'Get unlimited access to all premium features!',
                            onSuccess: () {
                              print('Subscription successful!');
                            },
                            onClose: () {
                              print('Paywall closed');
                            },
                          );
                        },
                        icon: const Icon(Icons.star),
                        label: const Text('Upgrade to Premium'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate to premium content
                          Get.toNamed('/premium-content');
                        },
                        icon: const Icon(Icons.lock_open),
                        label: const Text('Access Premium Content'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Refresh Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () async {
                              await controller.refreshSubscriptionStatus();
                            },
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        controller.isLoading.value
                            ? 'Refreshing...'
                            : 'Refresh Status',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Info Text
                  Text(
                    'This view demonstrates how the initial subscription status is preserved across page navigation. '
                    'The subscription status will only change if a successful purchase is made through the paywall.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }

  void _generateNewUserId() async {
    final newUserId = UserManagementService.generateUserId(prefix: 'test');

    try {
      await UserManagementService.setCurrentUser(userId: newUserId);

      Get.snackbar(
        'Success',
        'Generated and set new user ID: $newUserId',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Refresh the page to show the new user ID
      Get.forceAppUpdate();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to set new user ID: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _openPaywallWithCreatorContext() async {
    try {
      // Check if creator context is set
      final hasContext = await CreatorContextService.hasCreatorContext();

      if (!hasContext) {
        // No creator context set, navigate to creator context view
        Get.toNamed('/creator-context');
        return;
      }

      // Force refresh RevenueCat attributes before opening paywall
      print('Refreshing attributes before opening paywall from home view...');
      await CreatorContextService.forceRefreshAttributes();

      // Get debug info to verify attributes
      final debugInfo =
          await CreatorContextService.getCurrentAttributesDebugInfo();
      print('Debug Info before opening paywall:\n$debugInfo');

      // Creator context is set, open paywall directly
      final creatorContext =
          await CreatorContextService.getCurrentCreatorContext();
      final creatorName = creatorContext['creatorName'] ?? 'Creator';

      RevenueCatPaywallLauncher.show(
        title: 'Subscribe to $creatorName',
        message: 'Get premium access to exclusive content from $creatorName!',
        onSuccess: () {
          print('Subscription successful for creator: $creatorName');
        },
        onClose: () {
          print('Paywall closed for creator: $creatorName');
        },
      );
    } catch (e) {
      print('Error refreshing attributes: $e');
      Get.snackbar(
        'Warning',
        'Attributes may not be fully updated: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      // Still try to open the paywall
      try {
        final creatorContext =
            await CreatorContextService.getCurrentCreatorContext();
        final creatorName = creatorContext['creatorName'] ?? 'Creator';

        RevenueCatPaywallLauncher.show(
          title: 'Subscribe to $creatorName',
          message: 'Get premium access to exclusive content from $creatorName!',
          onSuccess: () {
            print('Subscription successful for creator: $creatorName');
          },
          onClose: () {
            print('Paywall closed for creator: $creatorName');
          },
        );
      } catch (paywallError) {
        print('Error opening paywall: $paywallError');
        Get.snackbar(
          'Error',
          'Failed to open paywall: $paywallError',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> _debugCreatorAttributes() async {
    try {
      final debugInfo =
          await CreatorContextService.getCurrentAttributesDebugInfo();

      Get.dialog(
        AlertDialog(
          title: const Text('Debug Creator Attributes'),
          content: SingleChildScrollView(child: SelectableText(debugInfo)),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('Close')),
            TextButton(
              onPressed: () async {
                try {
                  await CreatorContextService.forceRefreshAttributes();
                  final newDebugInfo =
                      await CreatorContextService.getCurrentAttributesDebugInfo();
                  Get.back();
                  Get.dialog(
                    AlertDialog(
                      title: const Text('Attributes Refreshed'),
                      content: SingleChildScrollView(
                        child: SelectableText(newDebugInfo),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                } catch (e) {
                  Get.back();
                  Get.snackbar(
                    'Error',
                    'Failed to refresh attributes: $e',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                }
              },
              child: const Text('Refresh Now'),
            ),
          ],
        ),
      );
    } catch (e) {
      print('Error getting debug info: $e');
      Get.snackbar(
        'Error',
        'Failed to get debug info: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
