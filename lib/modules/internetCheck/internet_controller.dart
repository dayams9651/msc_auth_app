import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'dart:async';

import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
class InternetController extends GetxController {
  var isConnected = true.obs;


  var isRetrying = false.obs;

  late final StreamSubscription _connectivitySubscription;

  @override
  void onInit() {
    super.onInit();
    _checkInitialConnection();
    _listenToConnectionChanges();
  }

  void _listenToConnectionChanges() {
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((_) async {
          bool hasInternet =
          await InternetConnection().hasInternetAccess;

          isConnected.value = hasInternet;
        });
  }

  Future<void> _checkInitialConnection() async {
    bool hasInternet =
    await InternetConnection().hasInternetAccess;

    isConnected.value = hasInternet;
  }

  Future<void> retryConnection() async {
    if (isRetrying.value) return;

    isRetrying.value = true;

    bool hasInternet =
    await InternetConnection().hasInternetAccess;

    isConnected.value = hasInternet;
    isRetrying.value = false;
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}