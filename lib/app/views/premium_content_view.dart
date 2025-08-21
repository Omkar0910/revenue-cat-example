import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../routes/app_pages.dart';
import '../services/local_storage_service.dart';
import 'revenue_cat_paywall_launcher.dart';

/// Premium content view that's only accessible with an active subscription
class PremiumContentView extends GetView<SubscriptionController> {
  const PremiumContentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Premium Content'),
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

        // Check if user has active subscription
        if (!controller.hasActiveSubscription) {
          return _buildLockedContent(context);
        }

        // User has subscription - show premium content
        return _buildPremiumContent(context);
      }),
    );
  }

  /// Build the locked content view when user doesn't have subscription
  Widget _buildLockedContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lock Icon
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.orange.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(Icons.lock, size: 80, color: Colors.orange),
          ),

          const SizedBox(height: 32),

          // Title
          Text(
            'Premium Content Locked',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Description
          Text(
            'This exclusive content is only available to premium subscribers. Upgrade your account to unlock unlimited access to all premium features.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 32),

          // Premium Features Preview
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Text(
                  'What You\'ll Get:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureRow(Icons.star, 'Exclusive Premium Content'),
                _buildFeatureRow(Icons.all_inclusive, 'Unlimited Access'),
                _buildFeatureRow(Icons.block, 'Ad-Free Experience'),
                _buildFeatureRow(Icons.support_agent, 'Priority Support'),
                _buildFeatureRow(Icons.new_releases, 'Early Access Features'),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Upgrade Button
          RevenueCatPaywallButton(
            text: 'Unlock Premium Access',
            title: 'Upgrade to Premium',
            message: 'Get unlimited access to all premium content and features',
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            icon: const Icon(Icons.lock_open, size: 24),
            onSuccess: () {
              // Show success message and refresh
              Get.snackbar(
                '🎉 Premium Unlocked!',
                'Welcome to premium! You now have access to all content.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 4),
                icon: const Icon(Icons.check_circle, color: Colors.white),
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
              );

              // Refresh the controller to update UI
              controller.refresh();
            },
          ),

          const SizedBox(height: 16),

          // Alternative Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => Get.toNamed(Routes.subscription),
                icon: const Icon(Icons.subscriptions),
                label: const Text('View All Plans'),
              ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: controller.restorePurchases,
                icon: const Icon(Icons.restore),
                label: const Text('Restore Purchases'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the premium content when user has subscription
  Widget _buildPremiumContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Welcome Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.withOpacity(0.1),
                  Colors.blue.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.celebration, color: Colors.green, size: 32),
                    const SizedBox(width: 12),
                    Text(
                      'Welcome to Premium!',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'You have unlimited access to all premium content',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Premium Content Sections
          _buildContentSection(
            context,
            'Exclusive Articles',
            Icons.article,
            'Access to premium articles and in-depth content',
            ['Advanced tutorials', 'Expert insights', 'Industry analysis'],
          ),

          const SizedBox(height: 24),

          _buildContentSection(
            context,
            'Premium Videos',
            Icons.video_library,
            'High-quality video content and tutorials',
            ['HD quality', 'Offline download', 'Exclusive series'],
          ),

          const SizedBox(height: 24),

          _buildContentSection(
            context,
            'Advanced Features',
            Icons.psychology,
            'Unlock advanced app functionality',
            ['Custom themes', 'Advanced settings', 'Priority features'],
          ),

          const SizedBox(height: 24),

          _buildContentSection(
            context,
            'Member Benefits',
            Icons.card_membership,
            'Exclusive member-only benefits',
            ['Early access', 'Beta testing', 'Community access'],
          ),

          const SizedBox(height: 32),

          // Subscription Info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Your Subscription',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (controller.subscriptionExpirationDate != null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: Colors.blue.withOpacity(0.7),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Expires: ${_formatDate(controller.subscriptionExpirationDate!)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (controller.currentProductId != null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.blue.withOpacity(0.7),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Plan: ${controller.currentProductId}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Local Storage Info
          FutureBuilder<Map<String, dynamic>>(
            future: LocalStorageService.getSubscriptionSummary(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final summary = snapshot.data!;
                final remainingDays = summary['remainingDays'] as int?;
                final isExpiringSoon =
                    summary['isExpired'] == false &&
                    remainingDays != null &&
                    remainingDays <= 7;

                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isExpiringSoon
                        ? Colors.orange.withOpacity(0.05)
                        : Colors.green.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isExpiringSoon
                          ? Colors.orange.withOpacity(0.2)
                          : Colors.green.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isExpiringSoon ? Icons.warning : Icons.storage,
                            color: isExpiringSoon
                                ? Colors.orange
                                : Colors.green,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Local Storage Status',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isExpiringSoon
                                      ? Colors.orange
                                      : Colors.green,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (remainingDays != null) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.timer,
                              color: isExpiringSoon
                                  ? Colors.orange.withOpacity(0.7)
                                  : Colors.green.withOpacity(0.7),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Remaining: $remainingDays days',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isExpiringSoon
                                        ? Colors.orange
                                        : Colors.green,
                                    fontWeight: isExpiringSoon
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: isExpiringSoon
                                ? Colors.orange.withOpacity(0.7)
                                : Colors.green.withOpacity(0.7),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Status: ${summary['status'] ?? 'Unknown'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      if (isExpiringSoon) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning,
                                color: Colors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Your subscription is expiring soon. Consider renewing to maintain access.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  /// Build a content section
  Widget _buildContentSection(
    BuildContext context,
    String title,
    IconData icon,
    String description,
    List<String> features,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 12),
                  Text(feature, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build a feature row for the locked content
  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  /// Format date for display
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
