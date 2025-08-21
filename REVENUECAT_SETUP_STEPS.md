# RevenueCat Setup Steps - Complete Guide

## 🚀 Quick Start Checklist
- [ ] RevenueCat Dashboard Setup
- [ ] Flutter App Configuration  
- [ ] Android Signed APK Setup
- [ ] iOS Configuration
- [ ] Testing & Validation
- [ ] Production Build

---

## 📋 Part 1: RevenueCat Dashboard Setup

### Step 1.1: Create RevenueCat Project
1. Go to [RevenueCat Dashboard](https://app.revenuecat.com/)
2. Click **"New Project"**
3. Enter project name: `Your App Name Subscriptions`
4. Select platform: **iOS** and **Android**
5. Click **"Create Project"**

### Step 1.2: Configure Android App
1. In your project, click **"Add App"**
2. Select **Android**
3. Enter package name: `com.yourcompany.yourapp`
4. Click **"Add App"**

### Step 1.3: Configure iOS App
1. Click **"Add App"** again
2. Select **iOS**
3. Enter bundle ID: `com.yourcompany.yourapp`
4. Click **"Add App"**

### Step 1.4: Create Products
1. Go to **Products** → **Add Product**
2. Create these products:
   ```
   Product Name: Monthly Premium
   Product ID: monthly_premium
   Type: Subscription
   
   Product Name: Yearly Premium  
   Product ID: yearly_premium
   Type: Subscription
   
   Product Name: Lifetime Premium
   Product ID: lifetime_premium
   Type: Non-Consumable
   ```

### Step 1.5: Create Entitlements
1. Go to **Entitlements** → **Add Entitlement**
2. Create entitlement:
   ```
   Entitlement ID: premium_access
   Display Name: Premium Access
   Description: Access to premium features
   ```

### Step 1.6: Create Offerings
1. Go to **Offerings** → **Add Offering**
2. Create offering:
   ```
   Offering ID: default
   Display Name: Default Plan
   Description: Main subscription offering
   ```
3. Add your products to this offering
4. Set as **"Default Offering"**

### Step 1.7: Get API Keys
1. Go to **Project Settings** → **API Keys**
2. Copy **Android API Key** (starts with `goog_`)
3. Copy **iOS API Key** (starts with `appl_`)

---

## 📱 Part 2: Flutter App Configuration

### Step 2.1: Update Dependencies
1. Open `pubspec.yaml`
2. Ensure these dependencies exist:
   ```yaml
   dependencies:
     purchases_flutter: ^9.2.0
     purchases_ui_flutter: ^9.2.0
     flutter_dotenv: ^5.1.0
     get: ^4.6.0
   ```
3. Run: `flutter pub get`

### Step 2.2: Configure Environment Variables
1. Open `assets/config.env`
2. Replace with your actual values:
   ```env
   # RevenueCat Configuration
   REVENUECAT_ANDROID_API_KEY=goog_YOUR_ACTUAL_ANDROID_KEY
   REVENUECAT_IOS_API_KEY=appl_YOUR_ACTUAL_IOS_KEY
   
   # App Configuration
   APP_NAME=Your App Name
   APP_VERSION=1.0.0
   
   # Platform Configuration
   ANDROID_PACKAGE_NAME=com.yourcompany.yourapp
   IOS_BUNDLE_ID=com.yourcompany.yourapp
   
   # Entitlement Configuration
   PREMIUM_ENTITLEMENT_ID=premium_access
   MAIN_OFFERING_ID=default
   
   # Product IDs (must match your store products exactly)
   MONTHLY_PRODUCT_ID=monthly_premium
   YEARLY_PRODUCT_ID=yearly_premium
   LIFETIME_PRODUCT_ID=lifetime_premium
   
   # Subscription Group ID
   SUBSCRIPTION_GROUP_ID=premium_subscriptions
   
   # Debug Mode (set to false for production)
   DEBUG_MODE=false
   ```

### Step 2.3: Verify Configuration
1. Run the app: `flutter run`
2. Check console output for:
   ```
   === Configuration Test ===
   Environment Variables:
     REVENUECAT_ANDROID_API_KEY: goog_YOUR_KEY
     REVENUECAT_IOS_API_KEY: appl_YOUR_KEY
   ```
3. Ensure no configuration errors appear

---

## 🤖 Part 3: Android Signed APK Configuration

### Step 3.1: Generate Keystore
1. Open terminal in your project root
2. Run this command:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. Enter keystore password when prompted
4. Enter key password when prompted
5. Fill in certificate information (name, organization, etc.)

### Step 3.2: Create Key Properties File
1. Create file: `android/key.properties`
2. Add content:
   ```properties
   storePassword=your_keystore_password
   keyPassword=your_key_password
   keyAlias=upload
   storeFile=../upload-keystore.jks
   ```
3. Replace passwords with your actual passwords

### Step 3.3: Update App-Level Build.gradle
1. Open `android/app/build.gradle.kts`
2. Add at the top:
   ```kotlin
   def keystoreProperties = new Properties()
   def keystorePropertiesFile = rootProject.file('key.properties')
   if (keystorePropertiesFile.exists()) {
       keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
   }
   ```
3. Update android block:
   ```kotlin
   android {
       namespace = "com.yourcompany.yourapp"
       
       signingConfigs {
           create("release") {
               keyAlias keystoreProperties['keyAlias']
               keyPassword keystoreProperties['keyPassword']
               storeFile file(keystoreProperties['storeFile'])
               storePassword keystoreProperties['storePassword']
           }
       }
       
       buildTypes {
           release {
               signingConfig signingConfigs.release
               minifyEnabled true
               proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
           }
       }
   }
   ```

### Step 3.4: Update Package Name
1. Open `android/app/src/main/AndroidManifest.xml`
2. Update package attribute:
   ```xml
   <manifest xmlns:android="http://schemas.android.com/apk/res/android"
       package="com.yourcompany.yourapp">
   ```

### Step 3.5: Update Proguard Rules
1. Open `android/app/proguard-rules.pro`
2. Add RevenueCat rules:
   ```proguard
   # RevenueCat
   -keep class com.revenuecat.** { *; }
   -dontwarn com.revenuecat.**
   ```

---

## 🍎 Part 4: iOS Configuration

### Step 4.1: Update Bundle Identifier
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** project
3. Select **Runner** target
4. In **General** tab, update **Bundle Identifier** to: `com.yourcompany.yourapp`

### Step 4.2: Configure Team and Signing
1. In **Signing & Capabilities** tab:
2. Select your **Team**
3. Ensure **Automatically manage signing** is checked
4. Verify **Provisioning Profile** is created

### Step 4.3: Add In-App Purchase Capability
1. In **Signing & Capabilities** tab
2. Click **"+ Capability"**
3. Add **In-App Purchase**
4. Verify it appears in the list

### Step 4.4: Update Info.plist
1. Open `ios/Runner/Info.plist`
2. Add SKAdNetwork configuration:
   ```xml
   <key>SKAdNetworkItems</key>
   <array>
       <dict>
           <key>SKAdNetworkIdentifier</key>
           <string>v79kvwwj4g.skadnetwork</string>
       </dict>
   </array>
   ```

---

## 🧪 Part 5: Testing and Validation

### Step 5.1: Test Configuration
1. Run app: `flutter run`
2. Check console for configuration status
3. Verify no errors in home view
4. Test paywall launch

### Step 5.2: Test Purchases (Development)
1. **For Android:**
   - Use test account in Google Play Console
   - Add test account to app
   - Test subscription flow

2. **For iOS:**
   - Use sandbox test account
   - Test in-app purchase flow
   - Verify entitlement activation

### Step 5.3: Test Restore Purchases
1. Launch paywall
2. Click "Restore Purchases"
3. Verify subscription status updates
4. Check console for restore logs

### Step 5.4: Debug Common Issues
- **"Invalid API Key"**: Check API keys in `config.env`
- **"No offerings available"**: Verify offering in RevenueCat dashboard
- **"Product not found"**: Check product IDs match exactly

---

## 🏗️ Part 6: Production Build

### Step 6.1: Final Configuration Check
1. Set `DEBUG_MODE=false` in `config.env`
2. Verify all API keys are production keys
3. Ensure product IDs match production store products
4. Test with production configuration

### Step 6.2: Build Android Release
1. Clean build: `flutter clean`
2. Get dependencies: `flutter pub get`
3. Build APK: `flutter build apk --release`
4. Build App Bundle: `flutter build appbundle --release`

### Step 6.3: Build iOS Release
1. Clean build: `flutter clean`
2. Get dependencies: `flutter pub get`
3. Build iOS: `flutter build ios --release`
4. Open Xcode: `open ios/Runner.xcworkspace`
5. Archive and upload to App Store Connect

### Step 6.4: Remove Debug Code
1. Open `lib/main.dart`
2. Remove or comment out:
   ```dart
   // Remove these lines for production
   print('=== Configuration Debug ===');
   await ConfigTest.testConfiguration();
   ```

---

## 📊 Part 7: Monitoring and Analytics

### Step 7.1: RevenueCat Dashboard
1. Monitor subscription metrics
2. Track conversion rates
3. Analyze user behavior
4. Set up webhooks if needed

### Step 7.2: Store Console Monitoring
1. **Google Play Console:**
   - Monitor in-app purchase performance
   - Track subscription metrics
   - Analyze user acquisition

2. **App Store Connect:**
   - Monitor in-app purchase metrics
   - Track subscription analytics
   - Analyze user engagement

---

## 🔧 Troubleshooting

### Configuration Issues
- [ ] API keys are correct and active
- [ ] Product IDs match store products exactly
- [ ] Entitlements are properly configured
- [ ] Offerings are set as default
- [ ] Environment variables are loaded

### Build Issues
- [ ] Keystore file exists and is accessible
- [ ] Gradle properties are correctly set
- [ ] Bundle identifiers match across platforms
- [ ] Signing configuration is properly set
- [ ] Proguard rules are configured

### Runtime Issues
- [ ] Network connectivity is available
- [ ] App is properly signed
- [ ] RevenueCat dashboard is accessible
- [ ] Test accounts are configured
- [ ] Store products are active

---

## 🛡️ Security Checklist

- [ ] API keys are not committed to version control
- [ ] Environment variables are used for sensitive data
- [ ] Proper error handling is implemented
- [ ] User inputs are validated
- [ ] HTTPS is used for all network requests
- [ ] App is properly signed
- [ ] Proguard is enabled for release builds

---

## 📚 Support Resources

- [RevenueCat Documentation](https://docs.revenuecat.com/)
- [Flutter In-App Purchase Guide](https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer/)
- [Apple Developer Documentation](https://developer.apple.com/documentation/)

---

## ✅ Final Verification

Before releasing to production:

1. **Configuration:**
   - [ ] All API keys are production keys
   - [ ] Product IDs match production store
   - [ ] Debug mode is disabled

2. **Build:**
   - [ ] App builds successfully in release mode
   - [ ] App is properly signed
   - [ ] Proguard is working correctly

3. **Testing:**
   - [ ] Paywall launches without errors
   - [ ] Subscription flow works end-to-end
   - [ ] Restore purchases works correctly
   - [ ] Entitlements activate properly

4. **Deployment:**
   - [ ] APK/App Bundle is uploaded to store
   - [ ] iOS app is submitted to App Store
   - [ ] Store listing is complete

---

**🎉 Congratulations! Your RevenueCat integration is now ready for production!**

---

## 📝 Notes

- Keep your keystore file secure and backed up
- Monitor RevenueCat dashboard regularly
- Test with real devices before release
- Update configuration when adding new products
- Regular security audits are recommended
