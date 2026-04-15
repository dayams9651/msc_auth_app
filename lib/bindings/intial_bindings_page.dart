import 'package:get/get.dart';

import '../appLife_cycle_page.dart';


class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<AppLifecycleService>(AppLifecycleService(), permanent: true);
  }
}
