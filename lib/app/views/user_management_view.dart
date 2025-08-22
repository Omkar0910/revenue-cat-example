import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';
import '../services/user_management_service.dart';
import '../services/revenue_cat_service.dart';

class UserManagementView extends StatefulWidget {
  const UserManagementView({super.key});

  @override
  State<UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<UserManagementView> {
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _isLoading = false;
  String _currentUserId = '';
  String _revenueCatUserId = '';
  Map<String, dynamic> _userSummary = {};
  Map<String, dynamic> _subscriptionStatus = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      // Load current user data
      final userId = await UserManagementService.getCurrentUserId();
      final revenueCatUserId =
          await UserManagementService.getRevenueCatUserId();
      final email = await UserManagementService.getUserEmail();
      final name = await UserManagementService.getUserName();
      final summary = await UserManagementService.getUserSummary();

      // Load subscription status
      final revenueCatService = RevenueCatService();
      if (revenueCatService.isInitialized) {
        final subscriptionStatus = await revenueCatService
            .getDetailedSubscriptionStatus();
        setState(() {
          _subscriptionStatus = subscriptionStatus;
        });
      }

      setState(() {
        _currentUserId = userId ?? '';
        _revenueCatUserId = revenueCatUserId ?? '';
        _userSummary = summary;

        // Set form controllers
        _userIdController.text = userId ?? '';
        _emailController.text = email ?? '';
        _nameController.text = name ?? '';
      });
    } catch (e) {
      print('Error loading user data: $e');
      Get.snackbar(
        'Error',
        'Failed to load user data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changeUserId() async {
    final newUserId = _userIdController.text.trim();
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();

    if (newUserId.isEmpty) {
      Get.snackbar(
        'Error',
        'User ID cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (!UserManagementService.isValidUserId(newUserId)) {
      Get.snackbar(
        'Error',
        'Invalid user ID format. Use only letters, numbers, underscores, and hyphens (3-50 characters).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Change user in RevenueCat
      await UserManagementService.switchUser(
        newUserId,
        email: email.isNotEmpty ? email : null,
        name: name.isNotEmpty ? name : null,
      );

      // Reload user data
      await _loadUserData();

      Get.snackbar(
        'Success',
        'User ID changed to: $newUserId',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Refresh subscription controller
      final controller = Get.find<SubscriptionController>();
      await controller.refresh();
    } catch (e) {
      print('Error changing user ID: $e');
      Get.snackbar(
        'Error',
        'Failed to change user ID: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generateNewUserId() async {
    final newUserId = UserManagementService.generateUserId(prefix: 'test');
    setState(() {
      _userIdController.text = newUserId;
    });
  }

  Future<void> _logoutUser() async {
    setState(() => _isLoading = true);

    try {
      await UserManagementService.logoutUser();
      await _loadUserData();

      Get.snackbar(
        'Success',
        'User logged out successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Refresh subscription controller
      final controller = Get.find<SubscriptionController>();
      await controller.refresh();
    } catch (e) {
      print('Error logging out: $e');
      Get.snackbar(
        'Error',
        'Failed to logout: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadUserData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current User Status Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current User Status',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            'App User ID:',
                            _currentUserId.isEmpty ? 'Not Set' : _currentUserId,
                          ),
                          _buildInfoRow(
                            'RevenueCat User ID:',
                            _revenueCatUserId.isEmpty
                                ? 'Not Set'
                                : _revenueCatUserId,
                          ),
                          _buildInfoRow(
                            'Email:',
                            _userSummary['email'] ?? 'Not Set',
                          ),
                          _buildInfoRow(
                            'Name:',
                            _userSummary['name'] ?? 'Not Set',
                          ),
                          _buildInfoRow(
                            'Is Logged In:',
                            _userSummary['isLoggedIn']?.toString() ?? 'Unknown',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Change User ID Form
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Change User ID',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Changing the user ID will switch to a different user in RevenueCat. All purchases will be associated with the new user ID.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 16),

                          // User ID Field
                          TextField(
                            controller: _userIdController,
                            decoration: InputDecoration(
                              labelText: 'User ID *',
                              hintText: 'Enter new user ID',
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.auto_awesome),
                                onPressed: _generateNewUserId,
                                tooltip: 'Generate new ID',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Email Field
                          TextField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email (Optional)',
                              hintText: 'Enter email address',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),

                          // Name Field
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name (Optional)',
                              hintText: 'Enter display name',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _isLoading ? null : _changeUserId,
                                  icon: const Icon(Icons.swap_horiz),
                                  label: const Text('Change User ID'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    foregroundColor: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    padding: const EdgeInsets.all(16),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isLoading ? null : _logoutUser,
                                  icon: const Icon(Icons.logout),
                                  label: const Text('Logout'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.all(16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Subscription Status Card
                  if (_subscriptionStatus.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Subscription Status',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            _buildSubscriptionStatus(),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Info Card
                  Card(
                    color: Theme.of(
                      context,
                    ).colorScheme.primaryContainer.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Important Information',
                                style: Theme.of(context).textTheme.titleMedium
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
                            '• Changing the user ID will switch to a different user in RevenueCat\n'
                            '• All future purchases will be associated with the new user ID\n'
                            '• Previous purchase history will not be accessible\n'
                            '• The paywall will automatically use the current user ID for purchases\n'
                            '• Use this feature for testing different user scenarios',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: value == 'Not Set' || value == 'Unknown'
                    ? Theme.of(context).colorScheme.outline
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionStatus() {
    if (_subscriptionStatus.containsKey('error')) {
      return Text(
        'Error: ${_subscriptionStatus['error']}',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    final hasActive = _subscriptionStatus['hasActiveSubscription'] ?? false;
    final activeEntitlements =
        _subscriptionStatus['activeEntitlements'] as Map<String, dynamic>?;
    final latestExpiration = _subscriptionStatus['latestExpirationDate'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow('Has Active Subscription:', hasActive.toString()),
        if (latestExpiration != null)
          _buildInfoRow('Latest Expiration:', latestExpiration),
        if (activeEntitlements != null && activeEntitlements.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Active Entitlements:',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          ...activeEntitlements.entries.map((entry) {
            final entitlement = entry.value as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(left: 16, top: 2),
              child: Text(
                '• ${entry.key}: ${entitlement['productIdentifier']} (Expires: ${entitlement['expirationDate'] ?? 'Unknown'})',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }),
        ],
      ],
    );
  }
}
