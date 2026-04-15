import 'package:flutter/material.dart';
import '../theme/text_style.dart';
import '../theme/theme.dart';

class PrimaryButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool loading;
  final Icon? icon;
  final Color? color;

  const PrimaryButton({
    super.key,
    this.color,
    required this.title,
    required this.onTap,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? AppColors.info40;

    return Padding(
      padding: const EdgeInsets.all(1.0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 47,
          decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(10)
          ),
          child: Center(
            child: loading
                ? CircularProgressIndicator(
                strokeWidth: 3, color: Colors.white)
                : Text(
              title,
              style: AppTextStyles.kBody16SemiBoldTextStyle.copyWith(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}