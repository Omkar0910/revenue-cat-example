# RevenueCat Paywall Implementation Guide

This guide explains how to use the modern paywall implementation built with RevenueCat and Flutter.

## Overview

The paywall system consists of several components:

- **SubscriptionView**: The main paywall UI showing subscription plans
- **PaywallLauncher**: Easy-to-use widgets to launch the paywall from anywhere
- **RevenueCatService**: Handles all RevenueCat operations
- **SubscriptionController**: Manages paywall state and business logic

## Features

✅ **Modern UI Design**: Beautiful, responsive paywall with Material Design 3
✅ **RevenueCat Integration**: Handles all purchases through RevenueCat
✅ **Trial Management**: Automatic trial eligibility checking
✅ **Multiple Display Options**: Modal, full-screen, or bottom sheet
✅ **Error Handling**: Comprehensive error handling with user-friendly messages
✅ **Purchase Restoration**: Built-in restore purchases functionality
✅ **Responsive Design**: Works on all screen sizes and orientations

## Quick Start

### 1. Basic Paywall Button

```dart
import 'package:your_app/app/views/paywall_launcher.dart';

PaywallButton(
  text: 'Upgrade to Premium',
  title: 'Unlock Premium Features',
  message: 'Get unlimited access to all premium content',
  onSuccess: () {
    // Handle successful purchase
    print('User upgraded to premium!');
  },
)
```

### 2. Floating Action Button

```dart
PaywallFAB(
  title: 'Quick Upgrade',
  message: 'Get premium access in just a few taps',
  onSuccess: () {
    // Handle successful purchase
  },
)
```

### 3. Programmatic Launch

```dart
// Show as modal
await PaywallLauncher.show(
  title: 'Upgrade Now',
  message: 'Unlock all premium features',
  onSuccess: () {
    // Handle success
  },
);

// Show as bottom sheet
await PaywallLauncher.showBottomSheet(
  title: 'Quick Upgrade',
  message: 'Get premium access',
);
```

## Configuration

### RevenueCat Setup

1. **API Keys**: Update your API keys in `lib/app/config/app_config.dart`
2. **Product IDs**: Configure your product IDs in the same file
3. **Entitlements**: Set up entitlements in your RevenueCat dashboard

### App Store Connect / Google Play Console

1. **Create Products**: Set up subscription products with the same IDs
2. **Pricing**: Configure pricing for different regions
3. **Trial Periods**: Set up introductory pricing for trials

## Customization

### Styling

The paywall automatically adapts to your app's theme:

```dart
// Custom button style
PaywallButton(
  text: 'Upgrade',
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
    padding: EdgeInsets.all(20),
  ),
)
```

### Content

Customize the paywall content:

```dart
PaywallLauncher.show(
  title: 'Your Custom Title',
  message: 'Your custom message explaining the benefits',
  showCloseButton: true, // Show/hide close button
)
```

### Callbacks

Handle different events:

```dart
PaywallLauncher.show(
  onClose: () {
    // User closed the paywall
    print('Paywall closed');
  },
  onSuccess: () {
    // Purchase successful
    print('Purchase successful!');
  },
)
```

## Advanced Usage

### 1. Check Subscription Status

```dart
final controller = Get.find<SubscriptionController>();
if (controller.hasActiveSubscription) {
  // User has active subscription
  print('Subscription active until: ${controller.subscriptionExpirationDate}');
}
```

### 2. Restore Purchases

```dart
final controller = Get.find<SubscriptionController>();
await controller.restorePurchases();
```

### 3. Trial Eligibility

```dart
final controller = Get.find<SubscriptionController>();
if (controller.canStartTrial) {
  // User can start a trial
  print('Trial available');
}
```

### 4. Purchase History

```dart
final controller = Get.find<SubscriptionController>();
final history = controller.userPurchaseHistory;
print('Purchase history: $history');
```

## Integration Examples

### 1. In-App Purchase Prompt

```dart
// Show paywall when user tries to access premium content
void onPremiumContentRequested() {
  if (!controller.hasActiveSubscription) {
    PaywallLauncher.show(
      title: 'Premium Content',
      message: 'Upgrade to access this exclusive content',
      onSuccess: () {
        // User purchased, show content
        showPremiumContent();
      },
    );
  } else {
    showPremiumContent();
  }
}
```

### 2. Feature Gating

```dart
class PremiumFeature extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      builder: (controller) {
        if (controller.hasActiveSubscription) {
          return PremiumContent();
        } else {
          return PaywallButton(
            text: 'Unlock This Feature',
            title: 'Premium Feature',
            message: 'Upgrade to access this feature',
          );
        }
      },
    );
  }
}
```

### 3. Subscription Management

```dart
class SubscriptionManagement extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      builder: (controller) {
        return Column(
          children: [
            if (controller.hasActiveSubscription) ...[
              Text('Active Subscription'),
              Text('Expires: ${controller.subscriptionExpirationDate}'),
              ElevatedButton(
                onPressed: () => Get.toNamed('/subscription-settings'),
                child: Text('Manage Subscription'),
              ),
            ] else ...[
              Text('No Active Subscription'),
              PaywallButton(
                text: 'Subscribe Now',
                title: 'Get Premium Access',
              ),
            ],
          ],
        );
      },
    );
  }
}
```

## Error Handling

The paywall automatically handles common errors:

- **Network Issues**: User-friendly network error messages
- **Payment Failures**: Clear payment error explanations
- **Cancelled Purchases**: Graceful handling of user cancellations
- **Trial Ineligibility**: Clear messaging when trials aren't available

## Testing

### Sandbox Testing

1. **iOS**: Use TestFlight and sandbox accounts
2. **Android**: Use internal testing and test accounts
3. **RevenueCat**: Use sandbox mode for testing

### Test Scenarios

- ✅ New user subscription
- ✅ Trial activation
- ✅ Subscription renewal
- ✅ Purchase restoration
- ✅ Error handling
- ✅ Network failures

## Best Practices

1. **Timing**: Show paywall at natural break points
2. **Value Proposition**: Clearly explain benefits before asking for payment
3. **Trial Offers**: Use free trials to reduce friction
4. **Pricing**: Offer multiple tiers for different user needs
5. **Restore**: Always provide restore purchases option
6. **Analytics**: Track paywall performance and conversion rates

## Troubleshooting

### Common Issues

1. **Products Not Loading**
   - Check RevenueCat API keys
   - Verify product IDs match App Store/Play Console
   - Ensure products are approved and active

2. **Purchase Failures**
   - Check device payment methods
   - Verify sandbox/test account setup
   - Review RevenueCat dashboard for errors

3. **Trial Issues**
   - Verify trial eligibility logic
   - Check introductory pricing setup
   - Review purchase history

### Debug Mode

Enable debug logging in `app_config.dart`:

```dart
static const bool debugMode = true;
```

## Support

For additional help:

1. **RevenueCat Documentation**: https://docs.revenuecat.com/
2. **Flutter Documentation**: https://flutter.dev/docs
3. **GetX Documentation**: https://pub.dev/packages/get

## License

This implementation is provided as-is for educational and development purposes.
