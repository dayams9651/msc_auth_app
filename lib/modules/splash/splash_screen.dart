import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/signIn/view/signIn_page.dart';
import '../../routes/router.dart';
import '../../theme/theme.dart';
import '../../widgets/images_string.dart';
import '../auth/auth_service.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService authService = Get.find<AuthService>();

  @override
  void initState() {
    super.initState();
  }

  Future<void> navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 1));
    await checkTokenAndNavigate();
    Get.toNamed(ApplicationPages.signInPage);
  }

  Future<void> checkTokenAndNavigate() async {
    try {
      final token = authService.token;

      if (token == null || token.isEmpty) {
        authService.endAuthFlow();

        if (Get.currentRoute != ApplicationPages.signInPage) {
          Get.offAllNamed(ApplicationPages.signInPage);
        }
        return;
      }

      final isTokenValid =
      await authService.validateTokenWithServer(token);

      authService.endAuthFlow();

      if (isTokenValid) {
        if (Get.currentRoute != ApplicationPages.signInPage) {
          Get.offAllNamed(ApplicationPages.signInPage);
        }
      } else {
        if (Get.currentRoute != ApplicationPages.signInPage) {
          Get.offAllNamed(ApplicationPages.signInPage);
        }
      }
    } catch (_) {
      authService.endAuthFlow();

      if (Get.currentRoute != ApplicationPages.signInPage) {
        Get.offAllNamed(ApplicationPages.signInPage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            Center(
              child: Image.asset(
                logo,
                filterQuality: FilterQuality.high,
              ),

            ),
            TextButton(onPressed: (){
              Get.to(SignInPage());
            }, child: Text("Go to Sign In"),)
          ],
        ),
      );
  }
}


