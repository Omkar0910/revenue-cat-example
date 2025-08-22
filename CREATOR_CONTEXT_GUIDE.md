# Creator Context Management Guide

This guide explains how to use the new creator context system that allows the same user to subscribe to multiple creators while maintaining separate tracking and attributes in RevenueCat.

## Overview

The creator context system enables:
- **Same User ID**: Keep the same app user ID across all subscriptions
- **Multiple Creators**: Subscribe to different creators with different contexts
- **Separate Tracking**: Each creator subscription is tracked independently
- **RevenueCat Attributes**: Set creator-specific attributes for analytics
- **Context History**: Maintain history of all creator interactions

## How It Works

### 1. **User ID vs Creator Context**
```
User ID: f_1234567890 (remains constant)
Creator Context: Changes for each subscription
├── Creator A: Fitness Trainer John
├── Creator B: Cooking Chef Sarah  
├── Creator C: Gaming Streamer Mike
└── Creator D: Yoga Instructor Lisa
```

### 2. **RevenueCat Integration**
- **User ID**: Identifies the customer (remains same)
- **Creator Attributes**: Set before each purchase
  - `creator_id`: Unique identifier for the creator
  - `creator_name`: Human-readable creator name
  - `creator_category`: Category (Fitness, Cooking, Gaming, etc.)
  - `subscription_type`: Type of subscription (Premium, VIP, Basic)
  - `context_timestamp`: When the context was set

### 3. **Purchase Flow**
```
1. Set Creator Context → 2. Open Paywall → 3. Make Purchase → 4. Track in RevenueCat
```

## Using the Creator Context System

### **Method 1: Home View Quick Access**

1. **View Current Creator Context**
   - Open the app and go to the Home view
   - Look for the "Creator Context" section
   - See which creator you're currently set to subscribe to

2. **Subscribe to Creator**
   - Click "Subscribe to Creator" button
   - If no context is set, it will open the creator context view
   - If context is set, it will open the paywall directly

3. **Manage Creators**
   - Click "Manage Creators" to open the full creator management interface

### **Method 2: Full Creator Context Management**

1. **Navigate to Creator Context**
   - Use the "Manage Creators" button from the home view
   - Or navigate to `/creator-context` route

2. **Set New Creator Context**
   - Enter creator name (required)
   - Optionally add category and subscription type
   - Click "Set Creator Context & Open Paywall"

3. **Select Existing Creator**
   - Choose from previously accessed creators
   - Click "Select Creator" to reuse existing context

## Step-by-Step Workflow

### **Scenario: Subscribe to Multiple Fitness Creators**

#### **Step 1: Subscribe to Fitness Trainer John**
```
1. Open Creator Context View
2. Set Creator Name: "John Smith"
3. Set Category: "Fitness"
4. Set Subscription Type: "Premium"
5. Click "Set Creator Context & Open Paywall"
6. Complete subscription in paywall
7. RevenueCat tracks: User f_1234567890 → Creator: John Smith (Fitness)
```

#### **Step 2: Subscribe to Yoga Instructor Lisa**
```
1. Open Creator Context View
2. Set Creator Name: "Lisa Johnson"
3. Set Category: "Fitness"
4. Set Subscription Type: "VIP"
5. Click "Set Creator Context & Open Paywall"
6. Complete subscription in paywall
7. RevenueCat tracks: User f_1234567890 → Creator: Lisa Johnson (Fitness)
```

#### **Step 3: Subscribe to Cooking Chef Sarah**
```
1. Open Creator Context View
2. Set Creator Name: "Sarah Wilson"
3. Set Category: "Cooking"
4. Set Subscription Type: "Basic"
5. Click "Set Creator Context & Open Paywall"
6. Complete subscription in paywall
7. RevenueCat tracks: User f_1234567890 → Creator: Sarah Wilson (Cooking)
```

## RevenueCat Dashboard Tracking

### **User Profile**
```
User ID: f_1234567890
Attributes:
├── creator_id: creator_fitness_1234567890
├── creator_name: John Smith
├── creator_category: Fitness
├── subscription_type: Premium
└── context_timestamp: 2024-01-15T10:30:00Z
```

### **Purchase Attribution**
```
Subscription 1:
- User: f_1234567890
- Creator: John Smith (Fitness)
- Product: monthly_premium
- Attributes: creator_id, creator_name, creator_category

Subscription 2:
- User: f_1234567890  
- Creator: Lisa Johnson (Fitness)
- Product: monthly_vip
- Attributes: creator_id, creator_name, creator_category

Subscription 3:
- User: f_1234567890
- Creator: Sarah Wilson (Cooking)
- Product: monthly_basic
- Attributes: creator_id, creator_name, creator_category
```

## API Reference

### **CreatorContextService Methods**

```dart
// Set creator context
await CreatorContextService.setCreatorContext(
  creatorId: "creator_fitness_1234567890",
  creatorName: "John Smith",
  category: "Fitness",
  subscriptionType: "Premium",
);

// Get current creator context
final context = await CreatorContextService.getCurrentCreatorContext();

// Check if creator context is set
final hasContext = await CreatorContextService.hasCreatorContext();

// Clear creator context
await CreatorContextService.clearCreatorContext();

// Get creator history
final history = await CreatorContextService.getCreatorHistory();

// Get RevenueCat attributes
final attributes = await CreatorContextService.getRevenueCatAttributes();
```

### **RevenueCat Attributes**
```dart
// Attributes are automatically set when creator context is set
await Purchases.setAttributes({
  'creator_id': 'creator_fitness_1234567890',
  'creator_name': 'John Smith',
  'creator_category': 'Fitness',
  'subscription_type': 'Premium',
  'context_timestamp': '2024-01-15T10:30:00Z',
});
```

## Best Practices

### **1. Use Descriptive Creator Names**
```
✅ Good: "John Smith - Fitness Trainer", "Sarah Wilson - Master Chef"
❌ Bad: "Creator1", "User123", "John"
```

### **2. Consistent Categories**
```
Fitness: "Fitness", "Workout", "Health"
Cooking: "Cooking", "Culinary", "Food"
Gaming: "Gaming", "Streaming", "Esports"
Education: "Education", "Learning", "Tutorial"
```

### **3. Subscription Type Naming**
```
Basic: "Basic", "Starter", "Essential"
Premium: "Premium", "Pro", "Advanced"
VIP: "VIP", "Elite", "Exclusive"
```

### **4. Context Management**
- Set creator context before opening paywall
- Clear context when switching between creators
- Use consistent naming conventions
- Document creator IDs for reference

## Testing Scenarios

### **Scenario 1: Multiple Fitness Creators**
```
Test Case: Subscribe to different fitness creators
1. Set context: "John Smith" (Fitness, Premium)
2. Subscribe to John's content
3. Set context: "Lisa Johnson" (Fitness, VIP)
4. Subscribe to Lisa's content
5. Verify both subscriptions exist for same user
6. Check RevenueCat attributes for each
```

### **Scenario 2: Cross-Category Subscriptions**
```
Test Case: Subscribe across different categories
1. Set context: "John Smith" (Fitness, Premium)
2. Subscribe to fitness content
3. Set context: "Sarah Wilson" (Cooking, Basic)
4. Subscribe to cooking content
5. Verify separate tracking per category
6. Check RevenueCat analytics
```

### **Scenario 3: Subscription Plan Changes**
```
Test Case: Change subscription plans per creator
1. Set context: "John Smith" (Fitness, Basic)
2. Subscribe to basic plan
3. Set context: "John Smith" (Fitness, Premium)
4. Upgrade to premium plan
5. Verify plan change is tracked
6. Check RevenueCat subscription history
```

## Troubleshooting

### **Issue: Creator Context Not Showing in Paywall**

**Solutions:**
1. **Check Context**: Ensure creator context is set before opening paywall
2. **Refresh Context**: Use refresh button in creator context view
3. **Verify Attributes**: Check RevenueCat attributes are set correctly
4. **Clear and Reset**: Clear context and set it again

### **Issue: RevenueCat Attributes Not Updating**

**Solutions:**
1. **Check Network**: Ensure internet connection is stable
2. **Verify API Keys**: Check RevenueCat API keys are correct
3. **Force Refresh**: Use refresh functions to get latest data
4. **Check Logs**: Look for RevenueCat attribute setting errors

### **Issue: Creator History Not Persisting**

**Solutions:**
1. **Check Storage**: Verify SharedPreferences is working
2. **Clear Cache**: Clear app data and try again
3. **Check Permissions**: Ensure app has storage permissions
4. **Restart App**: Close and reopen the app

## Analytics and Reporting

### **RevenueCat Dashboard**
- **User Segmentation**: Segment users by creator category
- **Subscription Analytics**: Track subscriptions per creator
- **Revenue Attribution**: Attribute revenue to specific creators
- **User Behavior**: Analyze user patterns across creators

### **Custom Analytics**
```dart
// Track creator-specific metrics
final context = await CreatorContextService.getCurrentCreatorContext();
final creatorId = context['creatorId'];
final creatorName = context['creatorName'];

// Send to your analytics service
analyticsService.trackEvent('creator_subscription_started', {
  'creator_id': creatorId,
  'creator_name': creatorName,
  'user_id': await UserManagementService.getCurrentUserId(),
});
```

## Integration Examples

### **Example 1: Fitness App**
```dart
// User subscribes to multiple fitness trainers
await CreatorContextService.setCreatorContext(
  creatorId: "trainer_john_001",
  creatorName: "John Smith",
  category: "Fitness",
  subscriptionType: "Premium",
);

// Later, subscribe to another trainer
await CreatorContextService.setCreatorContext(
  creatorId: "trainer_lisa_002", 
  creatorName: "Lisa Johnson",
  category: "Fitness",
  subscriptionType: "VIP",
);
```

### **Example 2: Educational Platform**
```dart
// User subscribes to different course creators
await CreatorContextService.setCreatorContext(
  creatorId: "instructor_sarah_001",
  creatorName: "Sarah Wilson",
  category: "Cooking",
  subscriptionType: "Masterclass",
);

// Subscribe to another instructor
await CreatorContextService.setCreatorContext(
  creatorId: "instructor_mike_002",
  creatorName: "Mike Chen", 
  category: "Programming",
  subscriptionType: "Advanced",
);
```

## Conclusion

The creator context system provides a powerful way to:
- Maintain single user identity across multiple creator subscriptions
- Track detailed analytics per creator in RevenueCat
- Manage complex subscription scenarios
- Provide personalized experiences for each creator
- Scale to support unlimited creators per user

By following this guide, you can effectively implement creator-based subscription tracking while maintaining clean user management and comprehensive analytics.
