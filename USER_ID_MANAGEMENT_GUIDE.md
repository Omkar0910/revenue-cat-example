# User ID Management Guide for RevenueCat Testing

This guide explains how to use the new user ID management system to resolve the "we are unable to change your subscription plan" error and test different user scenarios with RevenueCat.

## Overview

The application now includes a comprehensive user ID management system that allows you to:
- Dynamically change RevenueCat app user IDs
- Test different user scenarios without reinstalling the app
- Ensure the paywall uses the correct user ID for purchases
- Debug subscription issues by switching between users

## How It Works

### 1. **User ID Flow**
```
App User ID → RevenueCat User ID → Purchase Attribution
```

When you change the user ID:
1. The app logs out the current user from RevenueCat
2. Logs in with the new user ID
3. All future purchases are attributed to the new user ID
4. The paywall automatically uses the current user ID

### 2. **RevenueCat Integration**
- User IDs are synced with RevenueCat using `Purchases.logIn()`
- Each user ID creates a separate customer profile in RevenueCat
- Subscription history is maintained per user ID
- Entitlements are tracked separately for each user

## Using the User ID Management System

### **Method 1: Home View Quick Actions**

1. **View Current User ID**
   - Open the app and go to the Home view
   - Look for the "Current User" section
   - See your current user ID status

2. **Generate New User ID**
   - Click the "Generate ID" button
   - A new test user ID will be created and set automatically
   - Format: `test_[timestamp][random]`

3. **Manage User**
   - Click "Manage User" to open the full user management interface

### **Method 2: Full User Management View**

1. **Navigate to User Management**
   - Use the "Change User" button in the paywall launcher
   - Or navigate to `/user-management` route
   - Or use the "Manage User" button from the home view

2. **Change User ID**
   - Enter a new user ID (3-50 characters, letters/numbers/underscores/hyphens)
   - Optionally add email and name
   - Click "Change User ID"

3. **View User Status**
   - See current app user ID
   - See RevenueCat user ID
   - View subscription status for current user
   - Check entitlements and expiration dates

## Testing Different Scenarios

### **Scenario 1: New User Testing**
```
1. Generate a new user ID (e.g., "test_user_001")
2. Open the paywall
3. Make a test purchase
4. Verify the purchase is attributed to "test_user_001"
```

### **Scenario 2: Existing User Testing**
```
1. Set user ID to an existing user (e.g., "existing_user_123")
2. Open the paywall
3. Try to change subscription plan
4. Check if the error persists
```

### **Scenario 3: Subscription Plan Changes**
```
1. Ensure you have an active subscription
2. Change to a different user ID
3. Try to purchase a different plan
4. Verify the new plan is associated with the new user ID
```

## Troubleshooting Common Issues

### **Issue: "we are unable to change your subscription plan"**

**Causes:**
1. **Subscription in Grace Period**: The subscription is past due but still in grace period
2. **Subscription Paused**: The subscription is temporarily paused
3. **Billing Issues**: Payment method has failed
4. **Trial Period**: User is in a trial period that doesn't allow changes
5. **Wrong User Context**: Trying to change plan for a different user

**Solutions:**
1. **Check Subscription Status**:
   - Use the user management view to see detailed subscription status
   - Look for expiration dates and grace period indicators

2. **Switch User ID**:
   - Change to a different user ID to test with a clean slate
   - Ensure the new user has no conflicting subscriptions

3. **Wait for Grace Period to End**:
   - If subscription is in grace period, wait for it to expire
   - Or cancel the subscription and start fresh

4. **Check RevenueCat Dashboard**:
   - Verify the user ID in RevenueCat dashboard
   - Check for any billing holds or subscription issues

### **Issue: User ID Not Syncing with RevenueCat**

**Solutions:**
1. **Force Refresh**: Use the refresh button in user management
2. **Check Network**: Ensure internet connection is stable
3. **Verify API Keys**: Check that RevenueCat API keys are correct
4. **Restart App**: Close and reopen the app

### **Issue: Purchases Not Attributing to Correct User**

**Solutions:**
1. **Verify Current User**: Check the current user ID in the home view
2. **Sync User Data**: Use the sync function in user management
3. **Check RevenueCat Logs**: Look for user ID in purchase logs
4. **Clear Cache**: Logout and login again with the same user ID

## Best Practices for Testing

### **1. Use Descriptive User IDs**
```
✅ Good: "test_monthly_user_001", "test_yearly_user_002"
❌ Bad: "user1", "test", "123"
```

### **2. Test One Scenario at a Time**
- Change user ID
- Test the specific scenario
- Document results
- Change to next user ID

### **3. Keep Track of Test Users**
- Maintain a list of test user IDs
- Note which scenarios each user has tested
- Document any issues encountered

### **4. Use Consistent Test Data**
- Use the same email patterns for test users
- Keep test user names consistent
- Use predictable user ID patterns

## API Reference

### **UserManagementService Methods**

```dart
// Set current user
await UserManagementService.setCurrentUser(
  userId: "test_user_001",
  email: "test@example.com",
  name: "Test User"
);

// Switch to different user
await UserManagementService.switchUser(
  "new_user_002",
  email: "new@example.com"
);

// Logout current user
await UserManagementService.logoutUser();

// Get current user info
final userId = await UserManagementService.getCurrentUserId();
final summary = await UserManagementService.getUserSummary();
```

### **RevenueCatService Methods**

```dart
// Get detailed subscription status
final status = await revenueCatService.getDetailedSubscriptionStatus();

// Check if subscription can be changed
final canChange = await revenueCatService.canChangeSubscription();

// Get customer info
final customerInfo = await revenueCatService.getCustomerInfo();
```

## Debugging Tips

### **1. Enable Debug Logs**
- Set `DEBUG_MODE=true` in `config.env`
- Check console output for RevenueCat operations
- Look for user ID changes and purchase attempts

### **2. Monitor RevenueCat Dashboard**
- Watch for new user creation
- Check purchase attribution
- Monitor subscription status changes

### **3. Use the Debug Interface**
- The user management view shows detailed subscription status
- Check for error messages and status indicators
- Use the refresh functions to get latest data

## Common Test Scenarios

### **Subscription Plan Changes**
```
Test Case: Change from monthly to yearly plan
1. Set user ID to "test_monthly_user"
2. Purchase monthly plan
3. Change user ID to "test_yearly_user"
4. Purchase yearly plan
5. Verify both subscriptions exist separately
```

### **Trial Eligibility**
```
Test Case: Test trial eligibility across users
1. Set user ID to "trial_user_001"
2. Start free trial
3. Cancel subscription
4. Change to "trial_user_002"
5. Verify trial is available again
```

### **Restore Purchases**
```
Test Case: Test restore functionality
1. Set user ID to "restore_user_001"
2. Make a purchase
3. Change to "restore_user_002"
4. Try to restore purchases
5. Verify only user 001's purchases are restored
```

## Conclusion

The user ID management system provides a powerful way to test RevenueCat functionality without the need to reinstall the app or clear data. By following this guide, you can:

- Resolve subscription plan change errors
- Test different user scenarios systematically
- Debug RevenueCat integration issues
- Maintain clean test environments

Remember to always test with realistic user IDs and document your testing process for future reference.
