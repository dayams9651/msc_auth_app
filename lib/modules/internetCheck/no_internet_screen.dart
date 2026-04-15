import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/text_style.dart';
import '../../theme/theme.dart';
import 'internet_controller.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InternetController>();

    return Positioned.fill(
      child: Material(
        color: Colors.white,
        child: Obx(() {
          return Stack(
            children: [
              const ModalBarrier(
                dismissible: false,
                color: Colors.white,
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        size: 80,
                        color: Colors.grey,
                      ),

                      const SizedBox(height: 20),

                       Text(
                        "No Internet Connection",
                        style: AppTextStyles.kSmall12SemiBoldTextStyle,
                      ),

                      const SizedBox(height: 10),

                       Text(
                        "Please check your connection and try again.",
                        textAlign: TextAlign.center,
                         style: AppTextStyles.kSmall12RegularTextStyle,
                      ),

                      const SizedBox(height: 30),

                      ElevatedButton(
                        onPressed: controller.isRetrying.value
                            ? null
                            : controller.retryConnection,
                        child: controller.isRetrying.value
                            ?  SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryColor,
                          ),
                        )
                            : Text("Retry", style: AppTextStyles.kSmall12SemiBoldTextStyle.copyWith(color: AppColors.white100),),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}