import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../services/user_management_service.dart';

/// View for managing user identification and RevenueCat user tracking
class UserManagementView extends GetView<SubscriptionController> {
  const UserManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current User Status
            _buildCurrentUserStatus(),

            const SizedBox(height: 32),

            // Set User ID Section
            _buildSetUserIdSection(),

            const SizedBox(height: 32),

            // User Actions
            _buildUserActions(),

            const SizedBox(height: 32),

            // User Information
            _buildUserInformation(),
          ],
        ),
      ),
    );
  }

  /// Build current user status section
  Widget _buildCurrentUserStatus() {
    return Container(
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
              Icon(Icons.person, color: Colors.blue, size: 24),
              const SizedBox(width: 12),
              Text(
                'Current User Status',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, dynamic>>(
            future: UserManagementService.getUserSummary(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final summary = snapshot.data!;
                final isLoggedIn = summary['isLoggedIn'] as bool? ?? false;
                final userId = summary['userId'] as String?;
                final revenueCatUserId = summary['revenueCatUserId'] as String?;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusRow(
                      'Logged In',
                      isLoggedIn ? 'Yes' : 'No',
                      isLoggedIn ? Colors.green : Colors.red,
                    ),
                    if (userId != null) ...[
                      const SizedBox(height: 8),
                      _buildStatusRow('App User ID', userId, Colors.blue),
                    ],
                    if (revenueCatUserId != null) ...[
                      const SizedBox(height: 8),
                      _buildStatusRow(
                        'RevenueCat User ID',
                        revenueCatUserId,
                        Colors.purple,
                      ),
                    ],
                  ],
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ],
      ),
    );
  }

  /// Build set user ID section
  Widget _buildSetUserIdSection() {
    final userIdController = TextEditingController();
    final emailController = TextEditingController();
    final nameController = TextEditingController();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_add, color: Colors.green, size: 24),
              const SizedBox(width: 12),
              Text(
                'Set User ID',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Set your app user ID to track purchases in RevenueCat. This helps identify which user made specific purchases.',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: userIdController,
            decoration: const InputDecoration(
              labelText: 'User ID *',
              hintText: 'Enter your unique user identifier',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              labelText: 'Email (Optional)',
              hintText: 'Enter your email address',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name (Optional)',
              hintText: 'Enter your name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final userId = userIdController.text.trim();
                    if (userId.isNotEmpty) {
                      try {
                        await UserManagementService.setCurrentUser(
                          userId: userId,
                          email: emailController.text.trim().isEmpty
                              ? null
                              : emailController.text.trim(),
                          name: nameController.text.trim().isEmpty
                              ? null
                              : nameController.text.trim(),
                        );

                        // Clear the form
                        userIdController.clear();
                        emailController.clear();
                        nameController.clear();

                        // Show success message
                        Get.snackbar(
                          'Success',
                          'User ID set successfully!',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 3),
                        );

                        // Refresh the page
                        controller.refresh();
                      } catch (e) {
                        Get.snackbar(
                          'Error',
                          'Failed to set user ID: $e',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 3),
                        );
                      }
                    } else {
                      Get.snackbar(
                        'Error',
                        'User ID cannot be empty',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 3),
                      );
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Set User ID'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build user actions section
  Widget _buildUserActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.orange, size: 24),
              const SizedBox(width: 12),
              Text(
                'User Actions',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      await UserManagementService.logoutUser();
                      Get.snackbar(
                        'Success',
                        'User logged out successfully!',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: Colors.blue,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 3),
                      );
                      controller.refresh();
                    } catch (e) {
                      Get.snackbar(
                        'Error',
                        'Failed to logout: $e',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 3),
                      );
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showSwitchUserDialog(),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Switch User'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build user information section
  Widget _buildUserInformation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.purple, size: 24),
              const SizedBox(width: 12),
              Text(
                'User Information',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, dynamic>>(
            future: UserManagementService.getUserEntitlements(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final entitlements = snapshot.data!;

                if (entitlements.isEmpty) {
                  return Text(
                    'No entitlements found for current user',
                    style: const TextStyle(color: Colors.grey),
                  );
                }

                return Column(
                  children: entitlements.entries.map((entry) {
                    final entitlement = entry.value as Map<String, dynamic>;
                    final isActive = entitlement['isActive'] as bool? ?? false;
                    final productId =
                        entitlement['productIdentifier'] as String? ??
                        'Unknown';
                    final willRenew =
                        entitlement['willRenew'] as bool? ?? false;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isActive
                              ? Colors.green.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isActive ? Icons.check_circle : Icons.cancel,
                                color: isActive ? Colors.green : Colors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                entry.key,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow('Product', productId),
                          _buildInfoRow(
                            'Status',
                            isActive ? 'Active' : 'Inactive',
                          ),
                          _buildInfoRow('Auto-Renew', willRenew ? 'Yes' : 'No'),
                        ],
                      ),
                    );
                  }).toList(),
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ],
      ),
    );
  }

  /// Build status row
  Widget _buildStatusRow(String label, String value, Color color) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle()),
        ],
      ),
    );
  }

  /// Show switch user dialog
  void _showSwitchUserDialog() {
    final userIdController = TextEditingController();
    final emailController = TextEditingController();
    final nameController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Switch User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: userIdController,
              decoration: const InputDecoration(
                labelText: 'New User ID *',
                hintText: 'Enter the new user identifier',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email (Optional)',
                hintText: 'Enter email address',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name (Optional)',
                hintText: 'Enter name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final userId = userIdController.text.trim();
              if (userId.isEmpty) {
                Get.snackbar(
                  'Error',
                  'User ID is required',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              try {
                await UserManagementService.switchUser(
                  userId,
                  email: emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  name: nameController.text.trim().isEmpty
                      ? null
                      : nameController.text.trim(),
                );

                // Clear the form
                userIdController.clear();
                emailController.clear();
                nameController.clear();

                // Close the dialog
                Get.back();

                // Show success message
                Get.snackbar(
                  'Success',
                  'Switched to user: $userId',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                );

                // Refresh the page
                controller.refresh();
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to switch user: $e',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                );
              }
            },
            child: const Text('Switch'),
          ),
        ],
      ),
    );
  }
}
