import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class InternetService {
  final _controller = StreamController<bool>.broadcast();

  Stream<bool> get internetStream => _controller.stream;

  InternetService() {
    Connectivity().onConnectivityChanged.listen((_) async {
      bool hasInternet =
      await InternetConnection().hasInternetAccess;
      _controller.add(hasInternet);
    });
  }

  Future<bool> checkNow() async {
    return await InternetConnection().hasInternetAccess;
  }

  void dispose() => _controller.close();
}