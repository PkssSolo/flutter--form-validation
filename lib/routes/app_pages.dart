import 'package:ejari/features/home/presentation/bindings/home_binding.dart';
import 'package:ejari/features/home/presentation/bindings/services_binding.dart';
import 'package:ejari/features/home/presentation/bindings/units_binding.dart';
import 'package:ejari/features/home/presentation/screens/home_screen.dart';
import 'package:ejari/features/home/presentation/screens/services/services_screen.dart';
import 'package:ejari/features/home/presentation/screens/units/units_screen.dart';
import 'package:ejari/features/pin/presentation/bindings/pin_binding.dart';
import 'package:ejari/features/pin/presentation/screens/pin_screen.dart';
import 'package:ejari/features/splash/presentation/bindings/splash_binding.dart';
import 'package:ejari/features/splash/presentation/screens/splash_screen.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:get/get.dart';

/// GetX page table: maps every [AppRoutes] name to its screen and binding.
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.pin,
      page: () => const PinScreen(),
      binding: PinBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.units,
      page: () => const UnitsScreen(),
      binding: UnitsBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.services,
      page: () => const ServicesScreen(),
      binding: ServicesBinding(),
    ),
  ];
}
