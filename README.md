# RevenueCat Example App

A complete Flutter application demonstrating how to implement in-app subscriptions using RevenueCat with GetX state management.

## Features

- ✅ RevenueCat integration for in-app purchases
- ✅ GetX state management
- ✅ Platform-specific billing (Android & iOS)
- ✅ Subscription management (purchase, restore, status)
- ✅ Clean architecture with proper folder structure
- ✅ Modern Material 3 UI design
- ✅ Error handling and loading states
- ✅ Sandbox/testing mode support

## Project Structure

```
lib/
├── main.dart
└── app/
    ├── bindings/
    │   └── subscription_binding.dart
    ├── controllers/
    │   └── subscription_controller.dart
    ├── models/
    │   └── subscription_models.dart
    ├── routes/
    │   └── app_pages.dart
    ├── services/
    │   └── revenue_cat_service.dart
    ├── views/
    │   ├── home_view.dart
    │   └── subscription_view.dart
    └── config/
        └── revenue_cat_config.dart
```

## Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / Xcode
- RevenueCat account
- Google Play Console account (for Android)
- App Store Connect account (for iOS)

## Setup Instructions

### 1. RevenueCat Dashboard Setup

1. **Create RevenueCat Project**
   - Go to [RevenueCat Dashboard](https://app.revenuecat.com/)
   - Create a new project
   - Note down your API keys for both platforms

2. **Configure Entitlements**
   - Create an entitlement called `premium_access`
   - This will be used to unlock premium features

3. **Create Offerings**
   - Create a default offering
   - Add subscription products (monthly, yearly, lifetime)

4. **Link App Stores**
   - Connect your Google Play Console account
   - Connect your App Store Connect account
   - Follow the linking instructions in RevenueCat dashboard

### 2. Google Play Console Setup

1. **Create In-App Products**
   - Go to Google Play Console
   - Navigate to Monetization > Products > In-app products
   - Create products with IDs:
     - `monthly_premium`
     - `yearly_premium`
     - `lifetime_premium`

2. **Configure Billing**
   - Enable Google Play Billing
   - Set up pricing for each product
   - Configure subscription terms

3. **Link to RevenueCat**
   - Use the service account credentials from RevenueCat
   - Follow the linking process in RevenueCat dashboard

### 3. App Store Connect Setup

1. **Enable In-App Purchase Capability**
   - Open your project in Xcode
   - Go to Signing & Capabilities
   - Add "In-App Purchase" capability

2. **Create In-App Purchase Products**
   - Go to App Store Connect
   - Navigate to Features > In-App Purchases
   - Create products with the same IDs as Google Play

3. **Configure Sandbox Testing**
   - Create sandbox test accounts
   - Test purchases in sandbox mode

### 4. App Configuration

1. **Update API Keys**
   - Open `lib/app/config/revenue_cat_config.dart`
   - Replace placeholder API keys with your actual keys:
   ```dart
   static const String androidApiKey = 'your_actual_android_api_key';
   static const String iosApiKey = 'your_actual_ios_api_key';
   ```

2. **Update Product IDs**
   - Ensure product IDs match those in your app stores
   - Update the `productIds` list if needed

### 5. Platform-Specific Configuration

#### Android
- ✅ Billing permission added to `AndroidManifest.xml`
- ✅ Minimum SDK set to 21 (required for RevenueCat)
- ✅ Gradle configuration updated

#### iOS
- ✅ In-App Purchase capability enabled
- ✅ SKAdNetwork configuration added
- ✅ Background modes configured

## Running the App

### Development Mode
```bash
# Install dependencies
flutter pub get

# Run on Android
flutter run

# Run on iOS
flutter run -d ios
```

### Testing Purchases

1. **Android Testing**
   - Use Google Play Console test accounts
   - Test with real credit cards (sandbox mode)
   - Use test products for development

2. **iOS Testing**
   - Use App Store Connect sandbox accounts
   - Test with sandbox products
   - Use test devices for development

## Code Architecture

### GetX State Management
- **Controller**: Manages subscription state and operations
- **Binding**: Handles dependency injection
- **Service**: Encapsulates RevenueCat API calls
- **Models**: Data structures for subscription data

### RevenueCat Integration
- **Initialization**: Platform-specific API key configuration
- **Offerings**: Fetch available subscription plans
- **Purchases**: Handle subscription purchases
- **Restoration**: Restore previous purchases
- **Status**: Monitor subscription status

## Key Components

### SubscriptionController
- Manages all subscription-related state
- Handles loading, error, and success states
- Provides methods for purchase and restore operations

### RevenueCatService
- Singleton service for RevenueCat operations
- Handles platform-specific initialization
- Manages customer info and offerings

### Views
- **HomeView**: Shows subscription status and navigation
- **SubscriptionView**: Displays available plans and purchase options

## Testing

### Sandbox Testing
1. Use test accounts provided by app stores
2. Test purchase flows without real charges
3. Verify subscription status updates
4. Test restore purchase functionality

### Error Handling
- Network connectivity issues
- Invalid API keys
- Product availability
- Purchase failures

## Troubleshooting

### Common Issues

1. **"Failed to initialize RevenueCat"**
   - Check API keys in configuration
   - Verify internet connectivity
   - Check platform-specific setup

2. **"No plans available"**
   - Verify products are configured in app stores
   - Check RevenueCat dashboard configuration
   - Ensure products are linked to offerings

3. **Purchase failures**
   - Verify sandbox testing setup
   - Check product IDs match
   - Ensure billing is properly configured

### Debug Mode
- Enable debug logging in `RevenueCatConfig.debugMode`
- Check console output for detailed error messages
- Use RevenueCat dashboard for transaction monitoring

## Production Deployment

1. **Update Configuration**
   - Set `debugMode = false`
   - Verify production API keys
   - Test with production products

2. **App Store Submission**
   - Ensure In-App Purchase capability is enabled
   - Verify product configurations
   - Test purchase flows thoroughly

3. **Google Play Submission**
   - Verify billing permissions
   - Test with production products
   - Ensure compliance with Play Store policies

## Additional Resources

- [RevenueCat Documentation](https://docs.revenuecat.com/)
- [Flutter In-App Purchases](https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple)
- [GetX Documentation](https://pub.dev/packages/get)
- [Google Play Billing](https://developer.android.com/google/play/billing)
- [App Store Connect](https://developer.apple.com/app-store-connect/)

## License

This project is for educational purposes. Please ensure compliance with RevenueCat, Google Play, and App Store terms of service.

## Support

For issues related to:
- **RevenueCat**: Contact RevenueCat support
- **Flutter**: Check Flutter documentation and community
- **App Store**: Contact Apple Developer Support
- **Google Play**: Contact Google Play Console support
