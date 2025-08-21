# Using Your RevenueCat "Default Plan" Paywall

This guide explains how to use your existing RevenueCat "Default Plan" paywall instead of creating a custom one.

## Overview

Instead of building a custom paywall, this implementation uses your existing **"Default Plan"** that you've already configured in your RevenueCat dashboard. This approach:

✅ **Uses your existing RevenueCat configuration**
✅ **No need to recreate subscription plans**
✅ **Leverages RevenueCat's proven paywall system**
✅ **Easy to maintain and update**

## How It Works

1. **Your RevenueCat Dashboard**: Contains your "Default Plan" with all subscription tiers
2. **Flutter App**: Fetches the plan details from RevenueCat
3. **Paywall Display**: Shows your existing RevenueCat plan configuration
4. **Purchase Handling**: All purchases go through RevenueCat automatically

## Quick Start

### 1. Basic RevenueCat Paywall Button

```dart
import 'package:your_app/app/views/revenue_cat_paywall_launcher.dart';

RevenueCatPaywallButton(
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
RevenueCatPaywallFAB(
  title: 'Quick Upgrade',
  message: 'Get premium access in just a few taps',
  onSuccess: () {
    // Handle successful purchase
  },
)
```

### 3. Programmatic Launch

```dart
// Show the RevenueCat paywall
await RevenueCatPaywallLauncher.show(
  title: 'Upgrade Now',
  message: 'Unlock all premium features',
  onSuccess: () {
    // Handle success
  },
);
```

## What Gets Displayed

The paywall will automatically show:

- **Plan Name**: Your "Default Plan" name from RevenueCat
- **Subscription Tiers**: All tiers you've configured (monthly, yearly, lifetime)
- **Pricing**: Localized pricing for the user's region
- **Trial Information**: Any free trial periods you've set up
- **Features**: Benefits you've configured in RevenueCat

## Configuration

### 1. RevenueCat Dashboard

Your "Default Plan" should already be configured with:
- ✅ Subscription products (monthly, yearly, lifetime)
- ✅ Pricing for different regions
- ✅ Free trial periods (if applicable)
- ✅ Product descriptions and features

### 2. Flutter App

The app automatically:
- Fetches your "Default Plan" from RevenueCat
- Displays all available subscription options
- Handles purchases through RevenueCat
- Manages subscription status

## Integration Examples

### 1. Feature Gating

```dart
class PremiumFeature extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      builder: (controller) {
        if (controller.hasActiveSubscription) {
          return PremiumContent();
        } else {
          return RevenueCatPaywallButton(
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

### 2. In-App Purchase Prompt

```dart
void onPremiumContentRequested() {
  if (!controller.hasActiveSubscription) {
    RevenueCatPaywallLauncher.show(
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
              Text('Plan: ${controller.offeringId}'),
              Text('Expires: ${controller.subscriptionExpirationDate}'),
            ] else ...[
              Text('No Active Subscription'),
              RevenueCatPaywallButton(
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

## Benefits of Using Your RevenueCat "Default Plan"

### 1. **No Duplication**
- Plans are configured once in RevenueCat
- No need to maintain separate Flutter code for plans
- Easy to update pricing and features

### 2. **Proven System**
- RevenueCat's paywall is battle-tested
- Handles edge cases automatically
- Optimized for conversion

### 3. **Easy Maintenance**
- Update plans in RevenueCat dashboard
- Changes automatically reflect in your app
- No app updates needed for plan changes

### 4. **Analytics & Insights**
- Track paywall performance in RevenueCat
- A/B test different plan configurations
- Monitor conversion rates

## Customization

### 1. **Paywall Appearance**
- Customize colors and styling in your RevenueCat dashboard
- Set up different paywall variants for testing
- Configure plan presentation order

### 2. **Content**
- Update plan descriptions in RevenueCat
- Modify feature lists and benefits
- Adjust trial period messaging

### 3. **Pricing**
- Set different prices for different regions
- Configure introductory pricing
- Set up promotional offers

## Testing

### 1. **Sandbox Testing**
- Use TestFlight (iOS) and internal testing (Android)
- Test with sandbox accounts
- Verify all subscription tiers work correctly

### 2. **Plan Verification**
- Confirm "Default Plan" loads correctly
- Verify pricing displays properly
- Test purchase flow end-to-end

## Troubleshooting

### 1. **Plan Not Loading**
- Check RevenueCat API keys in `app_config.dart`
- Verify "Default Plan" is active in RevenueCat dashboard
- Ensure products are approved in App Store/Play Console

### 2. **Pricing Issues**
- Verify product IDs match between RevenueCat and app stores
- Check regional pricing configuration
- Ensure products are active and approved

### 3. **Purchase Failures**
- Test with valid sandbox accounts
- Verify payment methods are set up
- Check RevenueCat dashboard for error logs

## Next Steps

1. **Verify Configuration**: Ensure your "Default Plan" is properly set up in RevenueCat
2. **Test Integration**: Run the app and verify the paywall loads correctly
3. **Customize Appearance**: Adjust colors and styling in RevenueCat dashboard
4. **Monitor Performance**: Track conversion rates and optimize plans

## Support

- **RevenueCat Documentation**: https://docs.revenuecat.com/
- **RevenueCat Dashboard**: Manage your "Default Plan" here
- **Flutter Integration**: All subscription logic is handled automatically

Your RevenueCat "Default Plan" paywall is now fully integrated and ready to use! 🎉
