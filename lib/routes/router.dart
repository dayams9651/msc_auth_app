import 'package:get/get.dart';
import '../modules/signIn/view/signIn_page.dart';
import '../modules/splash/splash_screen.dart';

class ApplicationPages {
  static const splashScreen = '/';
  static const signInPage = '/signInPage';

  static List<GetPage> getApplicationPages() => [
    GetPage(
        name: splashScreen,
        page: () => SplashScreen()),
    GetPage(
        name: signInPage,
        page: () => SignInPage()),
  ];
}