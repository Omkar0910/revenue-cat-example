# User ID Management for RevenueCat

## Overview

This implementation provides comprehensive user identification management for RevenueCat, allowing you to track which specific users make purchases. This is essential for user analytics, purchase tracking, and subscription management.

## Features

### 🔐 User Identification
- **App User ID**: Set your app's user identifier
- **RevenueCat Sync**: Automatically syncs with RevenueCat's user system
- **Local Storage**: Persists user information across app sessions
- **User Switching**: Support for multiple user accounts

### 📊 Purchase Tracking
- **User Attribution**: All purchases are linked to specific user IDs
- **Subscription History**: Track subscription status per user
- **Purchase Analytics**: Monitor user behavior and spending patterns
- **Revenue Attribution**: Identify which users generate revenue

### 🔄 User Management
- **Login/Logout**: Proper user session management
- **User Switching**: Seamless transition between accounts
- **Data Persistence**: Maintains user state and preferences
- **Error Handling**: Graceful fallbacks for user operations

## Implementation Details

### Files Created/Modified

1. **`lib/app/services/user_management_service.dart`**
   - Core user management functionality
   - RevenueCat user ID synchronization
   - Local storage integration
   - User validation and error handling

2. **`lib/app/services/revenue_cat_service.dart`**
   - User ID integration with RevenueCat
   - User session management
   - Customer info synchronization
   - Enhanced error handling

3. **`lib/app/controllers/subscription_controller.dart`**
   - User management methods
   - User ID validation
   - Session state management
   - User feedback and notifications

4. **`lib/app/views/user_management_view.dart`**
   - User management UI
   - User ID input forms
   - User status display
   - User action controls

## User ID Flow

### 1. Setting User ID
```dart
// Set user ID for RevenueCat tracking
await controller.setUserId(
  'user_123',
  email: 'user@example.com',
  name: 'John Doe'
);

// This will:
// 1. Store user info in local storage
// 2. Set user ID in RevenueCat
// 3. Sync subscription data
// 4. Update UI state
```

### 2. RevenueCat Integration
```dart
// User ID is automatically synced with RevenueCat
final logInResult = await Purchases.logIn(userId);

// Store RevenueCat user ID
await prefs.setString('revenue_cat_user_id', logInResult.customerInfo.originalAppUserId);

// Now all purchases will be attributed to this user
```

### 3. Purchase Attribution
```dart
// When user makes a purchase, RevenueCat automatically:
// 1. Links purchase to the current user ID
// 2. Updates customer info
// 3. Syncs subscription status
// 4. Provides user-specific data
```

## API Reference

### UserManagementService

#### Core Methods
- `setCurrentUser(userId, email?, name?)`: Set current user
- `getCurrentUserId()`: Get current user ID
- `isUserLoggedIn()`: Check login status
- `logoutUser()`: Log out current user
- `switchUser(newUserId, email?, name?)`: Switch to different user

#### User Information
- `getUserSummary()`: Get comprehensive user summary
- `getUserEntitlements()`: Get user's subscription entitlements
- `getUserPurchaseHistory()`: Get user's purchase history
- `syncUserData()`: Sync user data with RevenueCat

### RevenueCatService

#### User Management
- `setUserId(userId, email?, name?)`: Set user ID for tracking
- `getCurrentUserId()`: Get current user ID
- `isUserLoggedIn()`: Check if user is logged in
- `logoutUser()`: Log out from RevenueCat
- `switchUser(newUserId, email?, name?)`: Switch to different user

#### Enhanced Methods
- `getUserSummary()`: Get user summary information
- `getUserEntitlements()`: Get user entitlements
- `getUserPurchaseHistory()`: Get purchase history

### SubscriptionController

#### User Operations
- `setUserId(userId, email?, name?)`: Set user ID with UI feedback
- `getCurrentUserId()`: Get current user ID
- `isUserLoggedIn()`: Check login status
- `logoutUser()`: Log out with cleanup
- `switchUser(newUserId, email?, name?)`: Switch user with validation

## User ID Validation

### Format Requirements
```dart
// User ID must meet these criteria:
// - Minimum 3 characters
// - Maximum 50 characters
// - No spaces allowed
// - Only alphanumeric, underscore, and hyphen characters
// - Must be unique within your app

bool isValidUserId(String userId) {
  return userId.isNotEmpty && 
         userId.length >= 3 && 
         userId.length <= 50 &&
         !userId.contains(' ') &&
         RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(userId);
}
```

### Auto-Generation
```dart
// Generate unique user ID if needed
String generateUserId({String? prefix}) {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final random = (timestamp % 10000).toString().padLeft(4, '0');
  final prefixStr = prefix ?? 'user';
  return '${prefixStr}_$timestamp$random';
}

// Example: user_17031234567891234
```

## Local Storage Structure

### User Data
```dart
{
  'current_user_id': 'user_123',
  'revenue_cat_user_id': 'rc_user_abc123',
  'user_email': 'user@example.com',
  'user_name': 'John Doe'
}
```

### Subscription Data (Per User)
```dart
{
  'subscription_expiration': '2024-12-31T23:59:59.000Z',
  'subscription_product_id': 'monthly_premium',
  'subscription_entitlement_id': 'premium_access',
  'subscription_purchase_date': '2024-01-01T00:00:00.000Z',
  'subscription_status': 'active'
}
```

## Usage Examples

### 1. User Login Flow
```dart
// When user logs into your app
Future<void> loginUser(String userId, String email, String name) async {
  try {
    // Set user ID for RevenueCat tracking
    await controller.setUserId(userId, email: email, name: name);
    
    // User is now tracked in RevenueCat
    // All purchases will be attributed to this user
    
  } catch (e) {
    print('Login failed: $e');
  }
}
```

### 2. Purchase Flow
```dart
// User makes a purchase
Future<void> makePurchase() async {
  try {
    // Check if user is logged in
    if (!await controller.isUserLoggedIn()) {
      throw Exception('User must be logged in to make purchases');
    }
    
    // Launch paywall - purchase will be automatically attributed to current user
    await RevenueCatUI.presentPaywall(offering: offering);
    
    // Purchase result is automatically linked to user ID
    
  } catch (e) {
    print('Purchase failed: $e');
  }
}
```

### 3. User Switching
```dart
// Switch to different user account
Future<void> switchUserAccount(String newUserId) async {
  try {
    await controller.switchUser(newUserId);
    
    // Now all operations will be for the new user
    // Previous user's data is preserved in local storage
    
  } catch (e) {
    print('User switch failed: $e');
  }
}
```

### 4. User Logout
```dart
// User logs out
Future<void> logoutUser() async {
  try {
    await controller.logoutUser();
    
    // User is logged out from RevenueCat
    // Local storage is cleared
    // App returns to anonymous state
    
  } catch (e) {
    print('Logout failed: $e');
  }
}
```

## RevenueCat Dashboard Integration

### User Identification
- **App User ID**: Your app's user identifier
- **RevenueCat User ID**: RevenueCat's internal user identifier
- **Mapping**: Automatic mapping between the two systems

### Purchase Attribution
- **User Tracking**: All purchases are linked to specific users
- **Subscription Status**: User-specific subscription information
- **Purchase History**: Complete purchase history per user
- **Analytics**: User behavior and spending patterns

### Data Synchronization
- **Real-time Sync**: User data syncs immediately
- **Offline Support**: Local storage maintains user state
- **Error Recovery**: Graceful handling of sync failures
- **Data Consistency**: Ensures data integrity across systems

## Security Features

### Data Protection
- **Local Storage**: Secure storage of user information
- **Validation**: User ID format validation
- **Error Handling**: Secure error messages
- **Session Management**: Proper session lifecycle

### Access Control
- **User Isolation**: Users can only access their own data
- **Session Validation**: Ensures valid user sessions
- **Data Cleanup**: Proper cleanup on logout
- **Privacy Protection**: No cross-user data leakage

## Testing Scenarios

### 1. User Registration
- Create new user account
- Set user ID in RevenueCat
- Verify user tracking is active
- Test purchase attribution

### 2. User Login
- Login with existing user
- Verify user data is loaded
- Check subscription status
- Test purchase flow

### 3. User Switching
- Switch between user accounts
- Verify data isolation
- Test subscription access
- Check purchase history

### 4. User Logout
- Logout current user
- Verify data cleanup
- Test anonymous state
- Verify no user tracking

### 5. Purchase Attribution
- Make purchase as user A
- Switch to user B
- Verify purchase is not visible
- Switch back to user A
- Verify purchase is visible

## Error Handling

### Common Errors
1. **Invalid User ID**: Format validation failures
2. **Network Issues**: RevenueCat API failures
3. **User Not Found**: Non-existent user IDs
4. **Session Expired**: Stale user sessions
5. **Storage Errors**: Local storage failures

### Error Recovery
- **Graceful Degradation**: App continues to function
- **User Feedback**: Clear error messages
- **Retry Logic**: Automatic retry for transient errors
- **Fallback States**: Default to anonymous user if needed

## Performance Considerations

### Optimization Strategies
- **Lazy Loading**: Load user data only when needed
- **Caching**: Cache user information locally
- **Background Sync**: Sync data in background
- **Efficient Storage**: Minimize storage overhead

### Memory Management
- **Resource Cleanup**: Proper cleanup on logout
- **Data Validation**: Validate data before storage
- **Error Boundaries**: Prevent error propagation
- **Memory Monitoring**: Monitor memory usage

## Future Enhancements

### Planned Features
1. **Multi-Device Sync**: Cross-device user synchronization
2. **User Profiles**: Enhanced user profile management
3. **Analytics Dashboard**: User behavior analytics
4. **A/B Testing**: User-specific feature testing
5. **Push Notifications**: User-targeted notifications

### Technical Improvements
1. **Database Migration**: Move to SQLite for better performance
2. **Encryption**: Encrypt sensitive user data
3. **API Versioning**: Support for multiple API versions
4. **Offline Mode**: Full offline user management
5. **Backup/Restore**: User data backup and restoration

## Troubleshooting

### Common Issues

1. **User ID Not Set**
   - Check if user is logged in
   - Verify user ID format
   - Check network connectivity
   - Review error logs

2. **Purchase Not Attributed**
   - Verify user ID is set
   - Check RevenueCat configuration
   - Review purchase flow
   - Check error messages

3. **User Data Not Syncing**
   - Check network connectivity
   - Verify RevenueCat API keys
   - Review user management flow
   - Check local storage permissions

### Debug Steps

1. **Enable Logging**
   ```dart
   // Add debug prints
   print('Current user ID: ${await controller.getCurrentUserId()}');
   print('User logged in: ${await controller.isUserLoggedIn()}');
   print('User summary: ${await controller.getUserSummary()}');
   ```

2. **Check Data Flow**
   - Verify user ID setting
   - Check RevenueCat integration
   - Validate local storage
   - Confirm data synchronization

3. **Test User Operations**
   - Test user login
   - Test user switching
   - Test user logout
   - Test purchase flow

---

**🎉 Your user ID management system is now fully implemented! You can now track which specific users make purchases in RevenueCat, enabling better analytics, user management, and subscription tracking.**
