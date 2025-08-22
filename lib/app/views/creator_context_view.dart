import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/creator_context_service.dart';
import 'revenue_cat_paywall_launcher.dart';

class CreatorContextView extends StatefulWidget {
  final String? title;
  final String? message;
  final VoidCallback? onSuccess;
  final VoidCallback? onClose;

  const CreatorContextView({
    super.key,
    this.title,
    this.message,
    this.onSuccess,
    this.onClose,
  });

  @override
  State<CreatorContextView> createState() => _CreatorContextViewState();
}

class _CreatorContextViewState extends State<CreatorContextView> {
  final TextEditingController _creatorNameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _subscriptionTypeController =
      TextEditingController();

  bool _isLoading = false;
  List<Map<String, dynamic>> _creatorHistory = [];
  Map<String, String?> _currentContext = {};

  @override
  void initState() {
    super.initState();
    _loadCreatorData();
  }

  @override
  void dispose() {
    _creatorNameController.dispose();
    _categoryController.dispose();
    _subscriptionTypeController.dispose();
    super.dispose();
  }

  Future<void> _loadCreatorData() async {
    setState(() => _isLoading = true);

    try {
      final history = await CreatorContextService.getCreatorHistory();
      final currentContext =
          await CreatorContextService.getCurrentCreatorContext();

      setState(() {
        _creatorHistory = history;
        _currentContext = currentContext;
      });
    } catch (e) {
      print('Error loading creator data: $e');
      Get.snackbar(
        'Error',
        'Failed to load creator data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setCreatorContext() async {
    final creatorName = _creatorNameController.text.trim();
    final category = _categoryController.text.trim();
    final subscriptionType = _subscriptionTypeController.text.trim();

    if (creatorName.isEmpty) {
      Get.snackbar(
        'Error',
        'Creator name is required',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Generate unique creator ID
      final creatorId = CreatorContextService.generateCreatorContextId(
        prefix: 'creator',
        category: category.isNotEmpty ? category : null,
      );

      // Set creator context
      await CreatorContextService.setCreatorContext(
        creatorId: creatorId,
        creatorName: creatorName,
        category: category.isNotEmpty ? category : null,
        subscriptionType: subscriptionType.isNotEmpty ? subscriptionType : null,
      );

      // Clear form
      _creatorNameController.clear();
      _categoryController.clear();
      _subscriptionTypeController.clear();

      // Reload data
      await _loadCreatorData();

      // Show success and open paywall
      Get.snackbar(
        'Success',
        'Creator context set: $creatorName',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Open paywall with creator context
      _openPaywallWithContext();
    } catch (e) {
      print('Error setting creator context: $e');
      Get.snackbar(
        'Error',
        'Failed to set creator context: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _openPaywallWithContext() async {
    try {
      // Force refresh RevenueCat attributes before opening paywall
      print('Refreshing attributes before opening paywall...');
      await CreatorContextService.forceRefreshAttributes();

      // Get debug info to verify attributes
      final debugInfo =
          await CreatorContextService.getCurrentAttributesDebugInfo();
      print('Debug Info before opening paywall:\n$debugInfo');

      // Open the paywall with the current creator context
      RevenueCatPaywallLauncher.show(
        title:
            widget.title ??
            'Subscribe to ${_currentContext['creatorName'] ?? 'Creator'}',
        message: widget.message ?? 'Get premium access to exclusive content!',
        onSuccess: () {
          print(
            'Subscription successful for creator: ${_currentContext['creatorName']}',
          );
          widget.onSuccess?.call();
        },
        onClose: () {
          print(
            'Paywall closed for creator: ${_currentContext['creatorName']}',
          );
          widget.onClose?.call();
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

      // Still open the paywall even if attribute refresh failed
      RevenueCatPaywallLauncher.show(
        title:
            widget.title ??
            'Subscribe to ${_currentContext['creatorName'] ?? 'Creator'}',
        message: widget.message ?? 'Get premium access to exclusive content!',
        onSuccess: () {
          print(
            'Subscription successful for creator: ${_currentContext['creatorName']}',
          );
          widget.onSuccess?.call();
        },
        onClose: () {
          print(
            'Paywall closed for creator: ${_currentContext['creatorName']}',
          );
          widget.onClose?.call();
        },
      );
    }
  }

  Future<void> _selectExistingCreator(Map<String, dynamic> creator) async {
    try {
      await CreatorContextService.setCreatorContext(
        creatorId: creator['creatorId'],
        creatorName: creator['creatorName'],
        category: creator['category'],
        subscriptionType: creator['subscriptionType'],
      );

      await _loadCreatorData();
      _openPaywallWithContext();
    } catch (e) {
      print('Error selecting existing creator: $e');
      Get.snackbar(
        'Error',
        'Failed to select creator: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _clearCreatorContext() async {
    try {
      await CreatorContextService.clearCreatorContext();
      await _loadCreatorData();
    } catch (e) {
      print('Error clearing creator context: $e');
    }
  }

  Future<void> _debugAttributes() async {
    try {
      final debugInfo =
          await CreatorContextService.getCurrentAttributesDebugInfo();

      Get.dialog(
        AlertDialog(
          title: const Text('Debug Attributes'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Creator Context'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadCreatorData,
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
                  // Current Context Display
                  if (_currentContext.isNotEmpty &&
                      _currentContext['creatorId'] != null)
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
                                  Icons.person,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Current Creator Context',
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
                            const SizedBox(height: 12),
                            _buildContextInfo(
                              'Creator:',
                              _currentContext['creatorName'] ?? 'Unknown',
                            ),
                            _buildContextInfo(
                              'ID:',
                              _currentContext['creatorId'] ?? 'Unknown',
                            ),
                            if (_currentContext['category'] != null)
                              _buildContextInfo(
                                'Category:',
                                _currentContext['category']!,
                              ),
                            if (_currentContext['subscriptionType'] != null)
                              _buildContextInfo(
                                'Type:',
                                _currentContext['subscriptionType']!,
                              ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _openPaywallWithContext,
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text('Subscribe Now'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      foregroundColor: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _clearCreatorContext,
                                    icon: const Icon(Icons.clear),
                                    label: const Text('Clear Context'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _debugAttributes,
                                    icon: const Icon(Icons.bug_report),
                                    label: const Text('Debug Attributes'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Set New Creator Context
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Set New Creator Context',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Set the creator context for your subscription. This will be tracked in RevenueCat attributes.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 16),

                          // Creator Name Field
                          TextField(
                            controller: _creatorNameController,
                            decoration: const InputDecoration(
                              labelText: 'Creator Name *',
                              hintText: 'Enter creator name',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category Field
                          TextField(
                            controller: _categoryController,
                            decoration: const InputDecoration(
                              labelText: 'Category (Optional)',
                              hintText: 'e.g., Fitness, Cooking, Gaming',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.category),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Subscription Type Field
                          TextField(
                            controller: _subscriptionTypeController,
                            decoration: const InputDecoration(
                              labelText: 'Subscription Type (Optional)',
                              hintText: 'e.g., Premium, VIP, Basic',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.star),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Set Context Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _setCreatorContext,
                              icon: const Icon(Icons.person_add),
                              label: const Text(
                                'Set Creator Context & Open Paywall',
                              ),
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
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Creator History
                  if (_creatorHistory.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Creator History',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Select from previously accessed creators:',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 16),

                            ..._creatorHistory.map(
                              (creator) => _buildCreatorHistoryItem(creator),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Info Card
                  Card(
                    color: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'How It Works',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '• Set creator context before opening the paywall\n'
                            '• RevenueCat will track attributes for each creator\n'
                            '• Same user ID, different creator contexts\n'
                            '• Track subscriptions to multiple creators\n'
                            '• All purchases are attributed to the current user',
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

  Widget _buildContextInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorHistoryItem(Map<String, dynamic> creator) {
    final isCurrent = _currentContext['creatorId'] == creator['creatorId'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2)
            : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCurrent
              ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
              : Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      creator['creatorName'] ?? 'Unknown Creator',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (creator['category'] != null)
                      Text(
                        'Category: ${creator['category']}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Current',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'ID: ${creator['creatorId']}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                'Accessed: ${creator['accessCount'] ?? 0} times',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: isCurrent ? null : () => _selectExistingCreator(creator),
            icon: const Icon(Icons.select_all, size: 16),
            label: Text(isCurrent ? 'Current Context' : 'Select Creator'),
            style: ElevatedButton.styleFrom(
              backgroundColor: isCurrent
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.primary,
              foregroundColor: isCurrent
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
            ),
          ),
        ],
      ),
    );
  }
}
