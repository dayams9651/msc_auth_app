import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../routes/router.dart';
import 'api_urls.dart';


class AuthService extends GetxService {
  final box = GetStorage();
  final RxBool isAuthFlowActive = false.obs;
  final GetStorage storage = GetStorage();

  String? get token => box.read('token');

  Future<bool> validateTokenWithServer(String token) async {
    try {
      final response = await http.post(
        Uri.parse(register),
        headers: {'auth-token': token},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['isValid'] ?? true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void startAuthFlow() => isAuthFlowActive.value = true;

  void endAuthFlow() => isAuthFlowActive.value = false;

  Future<void> logout() async {
    await storage.erase();
    Get.deleteAll(force: true);
    Get.offAllNamed(ApplicationPages.signInPage);
  }
}


