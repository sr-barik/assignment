import 'package:assignment/module/reels/presentation/bindings/reels_binding.dart';
import 'package:assignment/module/reels/presentation/views/reels_view.dart';
import 'package:assignment/core/routes/app_routes.dart';
import 'package:get/get.dart';

class AppPages {
  AppPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.reels,
      page: () => const ReelsView(),
      binding: ReelsBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
