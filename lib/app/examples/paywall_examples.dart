import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/paywall_launcher.dart';
import '../controllers/subscription_controller.dart';

/// Examples of different paywall implementations
class PaywallExamples extends StatelessWidget {
  const PaywallExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paywall Examples'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection(
              context,
              'Basic Paywall Button',
              'Simple button to launch the paywall',
              _buildBasicPaywallExample(),
            ),
            _buildSection(
              context,
              'Custom Styled Button',
              'Paywall button with custom styling',
              _buildCustomStyledExample(),
            ),
            _buildSection(
              context,
              'Feature Gating',
              'Show paywall when user tries to access premium content',
              _buildFeatureGatingExample(),
            ),
            _buildSection(
              context,
              'Subscription Status',
              'Display current subscription status',
              _buildSubscriptionStatusExample(),
            ),
            _buildSection(
              context,
              'Programmatic Launch',
              'Launch paywall from code',
              _buildProgrammaticExample(),
            ),
            _buildSection(
              context,
              'Bottom Sheet Paywall',
              'Show paywall as bottom sheet',
              _buildBottomSheetExample(),
            ),
            _buildSection(
              context,
              'Premium Content Preview',
              'Show preview with upgrade prompt',
              _buildPremiumPreviewExample(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String description,
    Widget content,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildBasicPaywallExample() {
    return PaywallButton(
      text: 'Upgrade to Premium',
      title: 'Unlock Premium Features',
      message: 'Get unlimited access to all premium content and features',
      onSuccess: () {
        Get.snackbar(
          'Welcome to Premium!',
          'You now have access to all premium features.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      },
    );
  }

  Widget _buildCustomStyledExample() {
    return PaywallButton(
      text: 'Get Premium Access',
      title: 'Premium Experience',
      message: 'Upgrade for the best experience',
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 8,
        shadowColor: Colors.purple.withOpacity(0.3),
      ),
      icon: const Icon(Icons.diamond),
      onSuccess: () {
        Get.snackbar(
          'Premium Activated!',
          'Welcome to the premium experience.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.purple,
          colorText: Colors.white,
        );
      },
    );
  }

  Widget _buildFeatureGatingExample() {
    return GetBuilder<SubscriptionController>(
      init: SubscriptionController(),
      builder: (controller) {
        return Column(
          children: [
            // Simulate premium content
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                border: Border.all(color: Colors.amber),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 32),
                  const SizedBox(height: 8),
                  const Text(
                    'Premium Feature Preview',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This is a preview of premium content. Upgrade to access the full feature.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (controller.hasActiveSubscription)
                    const Text(
                      '✅ Premium Access Granted',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    PaywallButton(
                      text: 'Unlock This Feature',
                      title: 'Premium Feature',
                      message: 'Upgrade to access this exclusive feature',
                      onSuccess: () {
                        Get.snackbar(
                          'Feature Unlocked!',
                          'You now have access to this premium feature.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubscriptionStatusExample() {
    return GetBuilder<SubscriptionController>(
      init: SubscriptionController(),
      builder: (controller) {
        return Column(
          children: [
            // Current Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: controller.hasActiveSubscription
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                border: Border.all(
                  color: controller.hasActiveSubscription
                      ? Colors.green
                      : Colors.orange,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(
                    controller.hasActiveSubscription
                        ? Icons.check_circle
                        : Icons.info,
                    color: controller.hasActiveSubscription
                        ? Colors.green
                        : Colors.orange,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.hasActiveSubscription
                        ? 'Premium Active'
                        : 'Free Plan',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.hasActiveSubscription
                        ? 'You have access to all premium features'
                        : 'Upgrade to unlock premium features',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons
            if (!controller.hasActiveSubscription) ...[
              PaywallButton(
                text: 'Upgrade Now',
                title: 'Get Premium Access',
                message: 'Unlock all premium features and content',
                onSuccess: () {
                  Get.snackbar(
                    'Upgrade Successful!',
                    'Welcome to premium!',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: controller.restorePurchases,
                icon: const Icon(Icons.restore),
                label: const Text('Restore Purchases'),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to subscription management
                  Get.snackbar(
                    'Subscription Management',
                    'Navigate to manage your subscription',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Manage Subscription'),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildProgrammaticExample() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            await PaywallLauncher.show(
              title: 'Upgrade Now',
              message: 'Get premium access to unlock all features',
              onSuccess: () {
                Get.snackbar(
                  'Success!',
                  'Premium access granted',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
              onClose: () {
                Get.snackbar(
                  'Paywall Closed',
                  'You can upgrade anytime from the menu',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            );
          },
          icon: const Icon(Icons.launch),
          label: const Text('Launch Paywall'),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () async {
            await PaywallLauncher.show(
              title: 'Quick Upgrade',
              message: 'Get premium in just a few taps',
              showCloseButton: false, // Force user to make a decision
              onSuccess: () {
                Get.snackbar(
                  'Welcome to Premium!',
                  'Enjoy your premium experience',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
            );
          },
          icon: const Icon(Icons.touch_app),
          label: const Text('Force Decision Paywall'),
        ),
      ],
    );
  }

  Widget _buildBottomSheetExample() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            await PaywallLauncher.showBottomSheet(
              title: 'Quick Upgrade',
              message: 'Get premium access in just a few taps',
              onSuccess: () {
                Get.snackbar(
                  'Premium Activated!',
                  'Welcome to premium!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
            );
          },
          icon: const Icon(Icons.keyboard_arrow_up),
          label: const Text('Show Bottom Sheet Paywall'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Bottom sheet paywalls are great for quick upgrades without disrupting the user experience.',
          style: TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPremiumPreviewExample() {
    return Column(
      children: [
        // Premium content preview
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.blue.withOpacity(0.1),
                Colors.purple.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              const Icon(Icons.workspace_premium, color: Colors.blue, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Premium Content Preview',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'This is just a preview of what you\'ll get with premium access. Upgrade now to unlock the full experience!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),

              // Feature highlights
              Row(
                children: [
                  Expanded(
                    child: _buildFeatureHighlight(
                      Icons.all_inclusive,
                      'Unlimited',
                      'No restrictions',
                    ),
                  ),
                  Expanded(
                    child: _buildFeatureHighlight(
                      Icons.block,
                      'Ad-Free',
                      'Clean experience',
                    ),
                  ),
                  Expanded(
                    child: _buildFeatureHighlight(
                      Icons.support_agent,
                      'Support',
                      'Priority help',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Upgrade button
              PaywallButton(
                text: 'Unlock Premium',
                title: 'Premium Access',
                message:
                    'Get unlimited access to all premium content and features',
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onSuccess: () {
                  Get.snackbar(
                    'Premium Unlocked!',
                    'Welcome to the premium experience!',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.blue,
                    colorText: Colors.white,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureHighlight(IconData icon, String title, String subtitle) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 24),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
