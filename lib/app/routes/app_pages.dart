import 'package:get/get.dart';
import '../bindings/subscription_binding.dart';
import '../views/home_view.dart';
import '../views/subscription_view.dart';
import '../views/premium_content_view.dart';
import '../middleware/subscription_guard.dart';

/// App routes configuration
class AppPages {
  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: SubscriptionBinding(),
    ),
    GetPage(
      name: Routes.subscription,
      page: () => const SubscriptionView(),
      binding: SubscriptionBinding(),
    ),
    GetPage(
      name: Routes.premiumContent,
      page: () => const PremiumContentView(),
      binding: SubscriptionBinding(),
      middlewares: [SubscriptionGuard()],
    ),
  ];
}

/// Route names
abstract class Routes {
  static const home = '/home';
  static const subscription = '/subscription';
  static const premiumContent = '/premium-content';
}
