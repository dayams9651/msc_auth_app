import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:msc_auth_app/routes/router.dart';
import 'package:msc_auth_app/theme/theme.dart';

import 'bindings/intial_bindings_page.dart';
import 'modules/auth/auth_service.dart';
import 'modules/internetCheck/internet_controller.dart';
import 'modules/internetCheck/no_internet_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  Get.put<AuthService>(AuthService(), permanent: true);
  Get.put<InternetController>(InternetController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      designSize: const Size(300, 800),
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        enableLog: true,
        defaultTransition: Transition.leftToRight,
        transitionDuration: const Duration(milliseconds: 300),
        builder: (context, child) {
          final internetController = Get.find<InternetController>();

          return Obx(() {
            return Stack(
              children: [
                child!,
                if (!internetController.isConnected.value)
                  const NoInternetScreen(),
              ],
            );
          });
        },

        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(),
        ),

        initialBinding: InitialBinding(),
        initialRoute: ApplicationPages.splashScreen,
        getPages: ApplicationPages.getApplicationPages(),
      ),
    );
  }
}