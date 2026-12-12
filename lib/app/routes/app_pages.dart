// lib/app/routes/app_pages.dart  (güncellendi — list & detail eklendi)
import 'package:get/get.dart';

import '../../modules/detail/detail_binding.dart';
import '../../modules/detail/detail_view.dart';
import '../../modules/list/list_binding.dart';
import '../../modules/list/list_view.dart';
import '../../modules/main_shell/main_shell_binding.dart';
import '../../modules/main_shell/main_shell_view.dart';
import '../../modules/onboarding/onboarding_binding.dart';
import '../../modules/onboarding/onboarding_view.dart';
import '../../modules/splash/splash_binding.dart';
import '../../modules/splash/splash_view.dart';
import 'app_routes.dart';

/// Rotalar, ilgili modüller (binding + view) teslim edildikçe buraya kaydedilir.
class AppPages {
  static const initial = AppRoutes.splash;

  static final List<GetPage> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => MainShellView(),
      binding: MainShellBinding(),
    ),
    GetPage(
      name: AppRoutes.list,
      page: () => MediaListView(),
      binding: ListBinding(),
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => DetailView(),
      binding: DetailBinding(),
    ),
  ];
}