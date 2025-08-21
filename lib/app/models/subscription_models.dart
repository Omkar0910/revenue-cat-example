import 'package:purchases_flutter/purchases_flutter.dart';

/// Model representing a subscription package
class SubscriptionPackage {
  final Package package;
  final String title;
  final String description;
  final String price;
  final String period;
  final bool isPopular;
  final bool hasTrial;
  final String? trialText;
  final String? savingsText;
  final String? originalPrice;
  final List<String> features;

  SubscriptionPackage({
    required this.package,
    required this.title,
    required this.description,
    required this.price,
    required this.period,
    this.isPopular = false,
    this.hasTrial = false,
    this.trialText,
    this.savingsText,
    this.originalPrice,
    this.features = const [],
  });

  /// Get the package type from the underlying RevenueCat package
  PackageType get packageType => package.packageType;

  /// Get the store product for additional details
  StoreProduct get storeProduct => package.storeProduct;

  /// Check if this is a trial-eligible package
  bool get isTrialEligible =>
      hasTrial && package.storeProduct.introductoryPrice != null;

  factory SubscriptionPackage.fromPackage(Package package) {
    String title = '';
    String description = '';
    String period = '';
    bool isPopular = false;
    bool hasTrial = false;
    String? trialText;
    String? savingsText;
    String? originalPrice;
    List<String> features = [];

    // Determine package type and set appropriate labels
    switch (package.packageType) {
      case PackageType.monthly:
        title = 'Monthly Premium';
        description = 'Full access to premium features';
        period = 'month';
        hasTrial = true;
        trialText = '7-day free trial';
        features = [
          'Unlimited premium content',
          'Ad-free experience',
          'Priority customer support',
          'Early access to new features',
        ];
        break;
      case PackageType.annual:
        title = 'Annual Premium';
        description = 'Full access to premium features';
        period = 'year';
        isPopular = true;
        hasTrial = true;
        trialText = '7-day free trial';
        savingsText = 'Save 40%';
        features = [
          'Unlimited premium content',
          'Ad-free experience',
          'Priority customer support',
          'Early access to new features',
          'Exclusive annual member benefits',
        ];
        break;
      case PackageType.lifetime:
        title = 'Lifetime Premium';
        description = 'One-time payment, lifetime access';
        period = 'lifetime';
        features = [
          'Unlimited premium content forever',
          'Ad-free experience',
          'Priority customer support',
          'Early access to new features',
          'No recurring payments',
          'Best long-term value',
        ];
        break;
      default:
        title = 'Premium';
        description = 'Premium features access';
        period = '';
        features = ['Premium content access', 'Enhanced features'];
    }

    return SubscriptionPackage(
      package: package,
      title: title,
      description: description,
      price: package.storeProduct.priceString,
      period: period,
      isPopular: isPopular,
      hasTrial: hasTrial,
      trialText: trialText,
      savingsText: savingsText,
      originalPrice: originalPrice,
      features: features,
    );
  }
}

/// Model representing subscription status
class SubscriptionStatus {
  final bool isActive;
  final String? entitlementId;
  final DateTime? expirationDate;
  final String? productId;
  final bool willRenew;

  SubscriptionStatus({
    required this.isActive,
    this.entitlementId,
    this.expirationDate,
    this.productId,
    this.willRenew = false,
  });

  factory SubscriptionStatus.fromCustomerInfo(CustomerInfo customerInfo) {
    final entitlements = customerInfo.entitlements.active;
    final isActive = entitlements.isNotEmpty;
    String? entitlementId;
    DateTime? expirationDate;
    String? productId;
    bool willRenew = false;

    if (isActive) {
      final activeEntitlement = entitlements.values.first;
      entitlementId = activeEntitlement.identifier;
      expirationDate = DateTime.parse(activeEntitlement.expirationDate ?? '');
      productId = activeEntitlement.productIdentifier;
      willRenew = activeEntitlement.willRenew ?? false;
    }

    return SubscriptionStatus(
      isActive: isActive,
      entitlementId: entitlementId,
      expirationDate: expirationDate,
      productId: productId,
      willRenew: willRenew,
    );
  }
}

/// Model representing app configuration
class AppConfig {
  final String appName;
  final String version;
  final bool debugMode;

  AppConfig({
    required this.appName,
    required this.version,
    this.debugMode = false,
  });
}
