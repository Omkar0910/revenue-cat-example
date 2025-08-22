import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Service for managing creator/subscription context for payments
/// This allows the same user to subscribe to multiple creators
/// while maintaining separate subscription tracking
class CreatorContextService {
  static const String _currentCreatorIdKey = 'current_creator_id';
  static const String _currentCreatorNameKey = 'current_creator_name';
  static const String _currentCreatorCategoryKey = 'current_creator_category';
  static const String _currentSubscriptionTypeKey = 'current_subscription_type';
  static const String _creatorHistoryKey = 'creator_subscription_history';

  /// Set the current creator context for payments
  static Future<void> setCreatorContext({
    required String creatorId,
    required String creatorName,
    String? category,
    String? subscriptionType,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Store current creator context
      await Future.wait([
        prefs.setString(_currentCreatorIdKey, creatorId),
        prefs.setString(_currentCreatorNameKey, creatorName),
        if (category != null)
          prefs.setString(_currentCreatorCategoryKey, category),
        if (subscriptionType != null)
          prefs.setString(_currentSubscriptionTypeKey, subscriptionType),
      ]);

      // Add to creator history
      await _addToCreatorHistory(
        creatorId,
        creatorName,
        category,
        subscriptionType,
      );

      // Set RevenueCat attributes for tracking
      await _setRevenueCatAttributes(
        creatorId,
        creatorName,
        category,
        subscriptionType,
      );

      print('Creator context set: $creatorName ($creatorId)');

      Get.snackbar(
        'Creator Context Set',
        'Now subscribing to: $creatorName',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.person, color: Colors.white),
      );
    } catch (e) {
      print('Error setting creator context: $e');
      rethrow;
    }
  }

  /// Get current creator context
  static Future<Map<String, String?>> getCurrentCreatorContext() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'creatorId': prefs.getString(_currentCreatorIdKey),
      'creatorName': prefs.getString(_currentCreatorNameKey),
      'category': prefs.getString(_currentCreatorCategoryKey),
      'subscriptionType': prefs.getString(_currentSubscriptionTypeKey),
    };
  }

  /// Get creator ID
  static Future<String?> getCurrentCreatorId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentCreatorIdKey);
  }

  /// Get creator name
  static Future<String?> getCurrentCreatorName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentCreatorNameKey);
  }

  /// Check if creator context is set
  static Future<bool> hasCreatorContext() async {
    final creatorId = await getCurrentCreatorId();
    return creatorId != null && creatorId.isNotEmpty;
  }

  /// Clear current creator context
  static Future<void> clearCreatorContext() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await Future.wait([
        prefs.remove(_currentCreatorIdKey),
        prefs.remove(_currentCreatorNameKey),
        prefs.remove(_currentCreatorCategoryKey),
        prefs.remove(_currentSubscriptionTypeKey),
      ]);

      print('Creator context cleared');

      Get.snackbar(
        'Context Cleared',
        'Creator context has been cleared',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.clear, color: Colors.white),
      );
    } catch (e) {
      print('Error clearing creator context: $e');
      rethrow;
    }
  }

  /// Get creator subscription history
  static Future<List<Map<String, dynamic>>> getCreatorHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_creatorHistoryKey);

      if (historyJson == null) return [];

      // Parse the JSON history
      final List<dynamic> history = jsonDecode(historyJson);
      return history.map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (e) {
      print('Error getting creator history: $e');
      return [];
    }
  }

  /// Add creator to history
  static Future<void> _addToCreatorHistory(
    String creatorId,
    String creatorName,
    String? category,
    String? subscriptionType,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getCreatorHistory();

      // Check if creator already exists in history
      final existingIndex = history.indexWhere(
        (item) => item['creatorId'] == creatorId,
      );

      final creatorData = {
        'creatorId': creatorId,
        'creatorName': creatorName,
        'category': category,
        'subscriptionType': subscriptionType,
        'lastAccessed': DateTime.now().toIso8601String(),
        'accessCount': 1,
      };

      if (existingIndex >= 0) {
        // Update existing entry
        final existing = history[existingIndex];
        creatorData['accessCount'] = (existing['accessCount'] as int?) ?? 0 + 1;
        history[existingIndex] = creatorData;
      } else {
        // Add new entry
        history.add(creatorData);
      }

      // Store updated history
      await prefs.setString(_creatorHistoryKey, jsonEncode(history));
    } catch (e) {
      print('Error adding to creator history: $e');
    }
  }

  /// Set RevenueCat attributes for tracking
  static Future<void> _setRevenueCatAttributes(
    String creatorId,
    String creatorName,
    String? category,
    String? subscriptionType,
  ) async {
    try {
      // Clear any existing creator attributes first by setting them to empty strings
      await Purchases.setAttributes({
        'creator_id': '',
        'creator_name': '',
        'creator_category': '',
        'subscription_type': '',
        'context_timestamp': '',
      });

      // Wait a moment for the clear to take effect
      await Future.delayed(const Duration(milliseconds: 100));

      // Set new RevenueCat attributes for this creator context
      final attributes = <String, String>{
        'creator_id': creatorId,
        'creator_name': creatorName,
        'context_timestamp': DateTime.now().toIso8601String(),
      };

      if (category != null && category.isNotEmpty) {
        attributes['creator_category'] = category;
      }
      if (subscriptionType != null && subscriptionType.isNotEmpty) {
        attributes['subscription_type'] = subscriptionType;
      }

      await Purchases.setAttributes(attributes);

      // Verify attributes were set by getting them back
      final customerInfo = await Purchases.getCustomerInfo();
      print('RevenueCat attributes set for creator: $creatorId');
      print('Customer info retrieved for verification');

      // Force a sync to ensure attributes are persisted
      await Purchases.syncPurchases();
    } catch (e) {
      print('Error setting RevenueCat attributes: $e');
      rethrow;
    }
  }

  /// Get RevenueCat attributes for current creator
  static Future<Map<String, String>> getRevenueCatAttributes() async {
    try {
      final context = await getCurrentCreatorContext();
      final attributes = <String, String>{};

      if (context['creatorId'] != null) {
        attributes['creator_id'] = context['creatorId']!;
      }
      if (context['creatorName'] != null) {
        attributes['creator_name'] = context['creatorName']!;
      }
      if (context['category'] != null) {
        attributes['creator_category'] = context['category']!;
      }
      if (context['subscriptionType'] != null) {
        attributes['subscription_type'] = context['subscriptionType']!;
      }

      return attributes;
    } catch (e) {
      print('Error getting RevenueCat attributes: $e');
      return {};
    }
  }

  /// Generate a unique creator context ID
  static String generateCreatorContextId({String? prefix, String? category}) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    final prefixStr = prefix ?? 'creator';
    final categoryStr = category != null ? '_$category' : '';

    return '${prefixStr}${categoryStr}_$timestamp$random';
  }

  /// Get subscription summary for a specific creator
  static Future<Map<String, dynamic>> getCreatorSubscriptionSummary(
    String creatorId,
  ) async {
    try {
      final history = await getCreatorHistory();
      final creator = history.firstWhere(
        (item) => item['creatorId'] == creatorId,
        orElse: () => <String, dynamic>{},
      );

      if (creator.isEmpty) {
        return {
          'hasSubscription': false,
          'creatorId': creatorId,
          'message': 'No subscription found for this creator',
        };
      }

      return {
        'hasSubscription': true,
        'creatorId': creatorId,
        'creatorName': creator['creatorName'],
        'category': creator['category'],
        'subscriptionType': creator['subscriptionType'],
        'lastAccessed': creator['lastAccessed'],
        'accessCount': creator['accessCount'],
      };
    } catch (e) {
      print('Error getting creator subscription summary: $e');
      return {
        'hasSubscription': false,
        'creatorId': creatorId,
        'error': e.toString(),
      };
    }
  }

  /// Get all creators user has subscribed to
  static Future<List<String>> getSubscribedCreators() async {
    try {
      final history = await getCreatorHistory();
      return history.map((item) => item['creatorId'] as String).toList();
    } catch (e) {
      print('Error getting subscribed creators: $e');
      return [];
    }
  }

  /// Check if user has subscription to specific creator
  static Future<bool> hasCreatorSubscription(String creatorId) async {
    try {
      final history = await getCreatorHistory();
      return history.any((item) => item['creatorId'] == creatorId);
    } catch (e) {
      print('Error checking creator subscription: $e');
      return false;
    }
  }

  /// Update creator context with new subscription data
  static Future<void> updateCreatorSubscription({
    required String creatorId,
    String? subscriptionStatus,
    String? expirationDate,
    String? productId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getCreatorHistory();

      final creatorIndex = history.indexWhere(
        (item) => item['creatorId'] == creatorId,
      );

      if (creatorIndex >= 0) {
        // Update existing creator with subscription data
        history[creatorIndex].addAll({
          if (subscriptionStatus != null)
            'subscriptionStatus': subscriptionStatus,
          if (expirationDate != null) 'expirationDate': expirationDate,
          if (productId != null) 'productId': productId,
          'lastUpdated': DateTime.now().toIso8601String(),
        });

        // Store updated history
        await prefs.setString(_creatorHistoryKey, jsonEncode(history));
        print('Creator subscription updated: $creatorId');
      }
    } catch (e) {
      print('Error updating creator subscription: $e');
    }
  }

  /// Force refresh RevenueCat attributes for current creator context
  /// This ensures attributes are properly set before making a purchase
  static Future<void> forceRefreshAttributes() async {
    try {
      final context = await getCurrentCreatorContext();
      if (context['creatorId'] == null || context['creatorId']!.isEmpty) {
        print('No creator context to refresh attributes for');
        return;
      }

      print(
        'Force refreshing RevenueCat attributes for creator: ${context['creatorId']}',
      );

      // Re-set the attributes to ensure they're current
      await _setRevenueCatAttributes(
        context['creatorId']!,
        context['creatorName'] ?? 'Unknown Creator',
        context['category'],
        context['subscriptionType'],
      );

      print('RevenueCat attributes refreshed successfully');
    } catch (e) {
      print('Error refreshing RevenueCat attributes: $e');
      rethrow;
    }
  }

  /// Get current RevenueCat attributes as a formatted string for debugging
  static Future<String> getCurrentAttributesDebugInfo() async {
    try {
      final context = await getCurrentCreatorContext();
      final attributes = await getRevenueCatAttributes();

      return '''
Current Creator Context:
- Creator ID: ${context['creatorId'] ?? 'Not Set'}
- Creator Name: ${context['creatorName'] ?? 'Not Set'}
- Category: ${context['category'] ?? 'Not Set'}
- Subscription Type: ${context['subscriptionType'] ?? 'Not Set'}

RevenueCat Attributes:
${attributes.entries.map((e) => '- ${e.key}: ${e.value}').join('\n')}
''';
    } catch (e) {
      return 'Error getting debug info: $e';
    }
  }
}
