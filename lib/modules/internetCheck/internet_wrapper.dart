import 'package:flutter/material.dart';
import 'internet_service.dart';
import 'no_internet_screen.dart';

class InternetWrapper extends StatefulWidget {
  final Widget child;
  const InternetWrapper({super.key, required this.child});

  @override
  State<InternetWrapper> createState() => _InternetWrapperState();
}

class _InternetWrapperState extends State<InternetWrapper> {
  final InternetService _internetService = InternetService();
  bool hasInternet = true;

  @override
  void initState() {
    super.initState();

    _internetService.internetStream.listen((status) {
      if (mounted) {
        setState(() => hasInternet = status);
      }
    });

    _checkInitial();
  }

  void _checkInitial() async {
    hasInternet = await _internetService.checkNow();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _internetService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return hasInternet ? widget.child : const NoInternetScreen();
  }
}