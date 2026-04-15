import 'package:flutter/material.dart';

import '../theme/text_style.dart';

class OutlineButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget logo;
  final String label;

  const OutlineButton({
    required this.onTap,
    required this.logo,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.grey, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 22, height: 22, child: logo),
            const SizedBox(width: 10),
            Text(
              label,
              style: AppTextStyles.kSmall12SemiBoldTextStyle.copyWith(
                color: Colors.black87,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
