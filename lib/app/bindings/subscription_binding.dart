import 'package:get/get.dart';
import '../controllers/subscription_controller.dart';

/// Binding class for dependency injection
class SubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    // Register the subscription controller as a singleton
    Get.lazyPut<SubscriptionController>(
      () => SubscriptionController(),
      fenix: true,
    );
  }
}
