# RevenueCat Setup Guide

This guide provides step-by-step instructions for setting up RevenueCat in-app subscriptions for both Android and iOS platforms.

## Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable version)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/)
- [RevenueCat Account](https://app.revenuecat.com/) (free tier available)
- [Google Play Console](https://play.google.com/console/) account (for Android)
- [App Store Connect](https://appstoreconnect.apple.com/) account (for iOS)

## Step 1: RevenueCat Dashboard Setup

### 1.1 Create RevenueCat Project

1. Go to [RevenueCat Dashboard](https://app.revenuecat.com/)
2. Click "Create Project"
3. Enter project name: `RevenueCat Example App`
4. Select your timezone
5. Click "Create Project"

### 1.2 Get API Keys

1. In your project dashboard, go to **Project Settings** > **API Keys**
2. Copy the **Android API Key** and **iOS API Key**
3. Keep these keys secure - you'll need them for the app configuration

### 1.3 Create Entitlement

1. Go to **Entitlements** in the left sidebar
2. Click **Create Entitlement**
3. Set the following:
   - **Entitlement ID**: `premium_access`
   - **Display Name**: `Premium Access`
   - **Description**: `Unlocks premium features in the app`
4. Click **Create Entitlement**

### 1.4 Create Offering

1. Go to **Offerings** in the left sidebar
2. Click **Create Offering**
3. Set the following:
   - **Offering ID**: `default`
   - **Display Name**: `Default Offering`
   - **Description**: `Main subscription offering`
4. Click **Create Offering**

## Step 2: Google Play Console Setup

### 2.1 Enable Billing

1. Go to [Google Play Console](https://play.google.com/console/)
2. Select your app
3. Go to **Setup** > **App content**
4. Under **Monetization**, enable **In-app products**

### 2.2 Create In-App Products

1. Go to **Monetization** > **Products** > **In-app products**
2. Click **Create product**

#### Monthly Premium
- **Product ID**: `monthly_premium`
- **Name**: `Monthly Premium`
- **Description**: `Monthly premium subscription`
- **Product type**: `Subscription`
- **Subscription period**: `1 month`
- **Price**: Set your desired price
- **Status**: `Active`

#### Yearly Premium
- **Product ID**: `yearly_premium`
- **Name**: `Yearly Premium`
- **Description**: `Annual premium subscription`
- **Product type**: `Subscription`
- **Subscription period**: `1 year`
- **Price**: Set your desired price
- **Status**: `Active`

#### Lifetime Premium
- **Product ID**: `lifetime_premium`
- **Name**: `Lifetime Premium`
- **Description**: `One-time lifetime premium access`
- **Product type**: `One-time purchase`
- **Price**: Set your desired price
- **Status**: `Active`

### 2.3 Link to RevenueCat

1. In RevenueCat dashboard, go to **Project Settings** > **App Store Connect & Google Play**
2. Click **Link Google Play Console**
3. Follow the instructions to create a service account
4. Download the JSON credentials file
5. Upload the credentials in RevenueCat
6. Select your app and products to link

## Step 3: App Store Connect Setup

### 3.1 Enable In-App Purchase Capability

1. Open your Flutter project in Xcode
2. Select the **Runner** project in the navigator
3. Select the **Runner** target
4. Go to **Signing & Capabilities**
5. Click **+ Capability**
6. Add **In-App Purchase**

### 3.2 Create In-App Purchase Products

1. Go to [App Store Connect](https://appstoreconnect.apple.com/)
2. Select your app
3. Go to **Features** > **In-App Purchases**
4. Click **+** to create new products

#### Monthly Premium
- **Product ID**: `monthly_premium`
- **Type**: `Auto-Renewable Subscription`
- **Subscription Group**: Create new group `premium_subscriptions`
- **Reference Name**: `Monthly Premium`
- **Subscription Duration**: `1 Month`
- **Price**: Set your desired price

#### Yearly Premium
- **Product ID**: `yearly_premium`
- **Type**: `Auto-Renewable Subscription`
- **Subscription Group**: Same as monthly (`premium_subscriptions`)
- **Reference Name**: `Yearly Premium`
- **Subscription Duration**: `1 Year`
- **Price**: Set your desired price

#### Lifetime Premium
- **Product ID**: `lifetime_premium`
- **Type**: `Non-Consumable`
- **Reference Name**: `Lifetime Premium`
- **Price**: Set your desired price

### 3.3 Link to RevenueCat

1. In RevenueCat dashboard, go to **Project Settings** > **App Store Connect & Google Play**
2. Click **Link App Store Connect**
3. Follow the instructions to authenticate with Apple
4. Select your app and products to link

## Step 4: App Configuration

### 4.1 Update API Keys

1. Open `lib/app/config/revenue_cat_config.dart`
2. Replace the placeholder API keys:

```dart
static const String androidApiKey = 'your_actual_android_api_key';
static const String iosApiKey = 'your_actual_ios_api_key';
```

### 4.2 Update Product IDs

Ensure the product IDs in the config match those in your app stores:

```dart
static const List<String> productIds = [
  'monthly_premium',
  'yearly_premium',
  'lifetime_premium',
];
```

### 4.3 Update Entitlement ID

Verify the entitlement ID matches your RevenueCat configuration:

```dart
static const String premiumEntitlementId = 'premium_access';
```

## Step 5: Platform-Specific Configuration

### 5.1 Android Configuration

The following configurations are already set up in the project:

- ✅ Billing permission in `AndroidManifest.xml`
- ✅ Minimum SDK 21 in `build.gradle.kts`
- ✅ Package name configuration

### 5.2 iOS Configuration

The following configurations are already set up in the project:

- ✅ In-App Purchase capability
- ✅ SKAdNetwork configuration
- ✅ Background modes

## Step 6: Testing Setup

### 6.1 Android Testing

1. **Create Test Account**
   - In Google Play Console, go to **Setup** > **License testing**
   - Add your email address to test accounts

2. **Test Products**
   - Use test products for development
   - Test with real credit cards (sandbox mode)

### 6.2 iOS Testing

1. **Create Sandbox Account**
   - In App Store Connect, go to **Users and Access**
   - Create sandbox test account

2. **Test on Device**
   - Sign out of App Store on test device
   - Sign in with sandbox account
   - Test purchases in sandbox mode

## Step 7: Running the App

### 7.1 Install Dependencies

```bash
flutter pub get
```

### 7.2 Run on Android

```bash
flutter run
```

### 7.3 Run on iOS

```bash
flutter run -d ios
```

## Step 8: Testing the Integration

### 8.1 Verify Initialization

1. Run the app
2. Check console logs for "RevenueCat initialized successfully"
3. Verify no error messages

### 8.2 Test Offerings

1. Navigate to subscription screen
2. Verify available plans are displayed
3. Check that prices and descriptions are correct

### 8.3 Test Purchases

1. Select a subscription plan
2. Complete the purchase flow
3. Verify subscription status updates
4. Check RevenueCat dashboard for transaction

### 8.4 Test Restore

1. Use the "Restore Purchases" button
2. Verify previous purchases are restored
3. Check subscription status updates

## Troubleshooting

### Common Issues

#### "Failed to initialize RevenueCat"
- Check API keys are correct
- Verify internet connectivity
- Check platform-specific setup

#### "No plans available"
- Verify products are configured in app stores
- Check RevenueCat dashboard configuration
- Ensure products are linked to offerings

#### Purchase failures
- Verify sandbox testing setup
- Check product IDs match
- Ensure billing is properly configured

### Debug Mode

Enable debug logging in `RevenueCatConfig.debugMode` to get detailed error messages.

## Next Steps

1. **Customize UI**: Modify the views to match your app's design
2. **Add Features**: Implement premium features based on subscription status
3. **Analytics**: Add analytics to track subscription metrics
4. **Production**: Deploy to app stores with production products

## Support

- **RevenueCat**: [Documentation](https://docs.revenuecat.com/) and [Support](https://www.revenuecat.com/support/)
- **Flutter**: [Documentation](https://flutter.dev/docs) and [Community](https://flutter.dev/community)
- **Google Play**: [Developer Support](https://support.google.com/googleplay/android-developer/)
- **App Store**: [Developer Support](https://developer.apple.com/support/)

## Additional Resources

- [RevenueCat Flutter SDK](https://docs.revenuecat.com/docs/flutter)
- [Flutter In-App Purchases](https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple)
- [GetX State Management](https://pub.dev/packages/get)
- [Google Play Billing](https://developer.android.com/google/play/billing)
- [App Store Connect](https://developer.apple.com/app-store-connect/)
