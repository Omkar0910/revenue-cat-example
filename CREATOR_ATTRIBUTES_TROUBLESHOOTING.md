# Creator Attributes Troubleshooting Guide

This guide addresses the issue where RevenueCat attributes are not getting updated when changing creator context.

## Problem Description

**Issue**: When you change the creator context, the RevenueCat attributes are not getting updated in time for the purchase, resulting in incorrect attribution.

**Symptoms**:
- Creator context changes but attributes remain old
- Purchases show wrong creator information in RevenueCat
- Attributes not syncing between creator switches

## Root Causes

### 1. **Timing Issues**
- Attributes are set but not fully synced before paywall opens
- RevenueCat needs time to process attribute changes
- Network delays in attribute propagation

### 2. **Attribute Clearing Problems**
- Old attributes not properly cleared before setting new ones
- Attribute conflicts between different creator contexts
- RevenueCat attribute caching issues

### 3. **Sync Issues**
- Attributes set locally but not synced to RevenueCat servers
- Network connectivity problems during attribute updates
- RevenueCat API rate limiting

## Solutions Implemented

### 1. **Enhanced Attribute Management**

#### **Clear Before Set Pattern**
```dart
// Clear existing attributes first
await Purchases.setAttributes({
  'creator_id': '',
  'creator_name': '',
  'creator_category': '',
  'subscription_type': '',
  'context_timestamp': '',
});

// Wait for clear to take effect
await Future.delayed(const Duration(milliseconds: 100));

// Set new attributes
await Purchases.setAttributes({
  'creator_id': creatorId,
  'creator_name': creatorName,
  'creator_category': category,
  'subscription_type': subscriptionType,
  'context_timestamp': DateTime.now().toIso8601String(),
});
```

#### **Force Sync**
```dart
// Force sync to ensure attributes are persisted
await Purchases.syncPurchases();
```

### 2. **Pre-Paywall Attribute Refresh**

#### **Automatic Refresh**
- Attributes are automatically refreshed before opening paywall
- Both CreatorContextView and HomeView now force refresh attributes
- Debug logging shows attribute status before purchase

#### **Manual Refresh**
- Debug buttons added to manually refresh attributes
- Real-time attribute verification
- Error handling for failed attribute updates

### 3. **Enhanced Error Handling**

#### **Graceful Degradation**
- Paywall opens even if attribute refresh fails
- Warning messages when attributes may not be fully updated
- Fallback behavior for edge cases

## How to Use the Fixes

### **Method 1: Automatic Fix (Recommended)**

1. **Change Creator Context**
   - Use the Creator Context View to set new creator
   - Attributes are automatically cleared and set

2. **Open Paywall**
   - Click "Subscribe to Creator" or "Set Creator Context & Open Paywall"
   - Attributes are automatically refreshed before paywall opens

3. **Verify in Console**
   - Check console logs for attribute refresh messages
   - Look for "RevenueCat attributes refreshed successfully"

### **Method 2: Manual Verification**

1. **Use Debug Buttons**
   - Click "Debug Attributes" in Creator Context View
   - Click "Debug Creator Attributes" in Home View

2. **Check Current Status**
   - View current creator context
   - View current RevenueCat attributes
   - Identify any mismatches

3. **Manual Refresh**
   - Click "Refresh Now" to force attribute update
   - Verify attributes are updated

## Debug Information

### **Console Logs to Watch**

```
✅ Good - Attributes Updated:
Refreshing attributes before opening paywall...
RevenueCat attributes set for creator: creator_fitness_1234567890
RevenueCat attributes refreshed successfully
Debug Info before opening paywall:
Current Creator Context:
- Creator ID: creator_fitness_1234567890
- Creator Name: John Smith
- Category: Fitness
- Subscription Type: Premium

RevenueCat Attributes:
- creator_id: creator_fitness_1234567890
- creator_name: John Smith
- creator_category: Fitness
- subscription_type: Premium
```

```
❌ Bad - Attributes Not Updated:
Refreshing attributes before opening paywall...
Error refreshing attributes: Network error
Warning: Attributes may not be fully updated: Network error
```

### **Debug Dialog Information**

The debug dialog shows:
- **Current Creator Context**: What the app thinks is the current creator
- **RevenueCat Attributes**: What RevenueCat actually has stored
- **Mismatch Detection**: Clear indication if there's a problem

## Testing the Fix

### **Test Scenario 1: Basic Creator Switch**

1. **Set Creator A**
   ```
   Creator: John Smith
   Category: Fitness
   Type: Premium
   ```

2. **Verify Attributes**
   - Use debug button to check attributes
   - Should show John Smith's information

3. **Switch to Creator B**
   ```
   Creator: Sarah Wilson
   Category: Cooking
   Type: Basic
   ```

4. **Verify Attributes Updated**
   - Use debug button again
   - Should now show Sarah Wilson's information

5. **Open Paywall**
   - Attributes should be refreshed automatically
   - Console should show successful refresh

### **Test Scenario 2: Rapid Creator Switching**

1. **Set Creator A** → **Immediately Set Creator B**
2. **Check if attributes are correct for Creator B**
3. **Open paywall and verify attribution**

### **Test Scenario 3: Network Issues**

1. **Simulate poor network**
2. **Try to change creator context**
3. **Verify error handling works**
4. **Check if paywall still opens with warnings**

## Troubleshooting Steps

### **Step 1: Check Console Logs**

Look for these key messages:
- `Refreshing attributes before opening paywall...`
- `RevenueCat attributes refreshed successfully`
- `Debug Info before opening paywall:`

### **Step 2: Use Debug Buttons**

1. **Creator Context View**: Click "Debug Attributes"
2. **Home View**: Click "Debug Creator Attributes"
3. **Check for mismatches** between context and attributes

### **Step 3: Manual Refresh**

1. **Click "Refresh Now"** in debug dialog
2. **Wait for refresh to complete**
3. **Verify attributes are updated**

### **Step 4: Check Network**

1. **Ensure stable internet connection**
2. **Check RevenueCat API status**
3. **Verify API keys are correct**

### **Step 5: Clear and Reset**

1. **Clear creator context**
2. **Set creator context again**
3. **Verify attributes are set correctly**

## Common Issues and Solutions

### **Issue: Attributes Still Show Old Creator**

**Solution**:
1. Use debug button to check current status
2. Click "Refresh Now" to force update
3. Wait a few seconds before opening paywall
4. Check console for any error messages

### **Issue: Debug Button Shows Mismatch**

**Solution**:
1. Clear creator context completely
2. Set new creator context
3. Force refresh attributes
4. Verify both context and attributes match

### **Issue: Console Shows Network Errors**

**Solution**:
1. Check internet connection
2. Verify RevenueCat API keys
3. Wait a few minutes and try again
4. Check RevenueCat service status

### **Issue: Attributes Partially Updated**

**Solution**:
1. Check if all required fields are filled
2. Verify category and subscription type are not empty
3. Force refresh attributes
4. Check console for any validation errors

## Best Practices

### **1. Always Use Debug Buttons**
- Check attributes before making purchases
- Verify context and attributes match
- Use manual refresh when needed

### **2. Wait for Confirmation**
- Look for "Attributes refreshed successfully" message
- Don't open paywall immediately after context change
- Give attributes time to sync

### **3. Monitor Console Logs**
- Watch for attribute refresh messages
- Look for any error messages
- Verify debug info before purchases

### **4. Handle Errors Gracefully**
- Paywall opens even with attribute issues
- Warning messages inform user of potential problems
- Fallback behavior ensures functionality

## Monitoring and Maintenance

### **Regular Checks**
- Use debug buttons periodically
- Monitor console logs for errors
- Check RevenueCat dashboard for attribute consistency

### **Performance Monitoring**
- Track attribute refresh success rate
- Monitor network response times
- Log any persistent attribute issues

### **User Feedback**
- Monitor user reports of wrong attribution
- Check if attributes are consistently correct
- Verify RevenueCat dashboard accuracy

## Conclusion

The implemented fixes address the core issues with creator attribute updates:

1. **Automatic Attribute Refresh**: Attributes are refreshed before every paywall
2. **Enhanced Error Handling**: Graceful degradation when attributes fail to update
3. **Debug Tools**: Easy verification of attribute status
4. **Force Sync**: Ensures attributes are persisted to RevenueCat

By following this guide and using the debug tools, you can ensure that creator attributes are properly updated and purchases are correctly attributed in RevenueCat.
