import 'package:flutter/material.dart';
import '../theme/text_style.dart';
import '../theme/theme.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1565C0), width: 2.5),
            ),
            child: const CircleAvatar(
              radius: 38,
              backgroundColor: Color(0xFFE3EAF8),
              child: Icon(
                Icons.person,
                size: 42,
                color: Color(0xFF1565C0),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
              'John Doe',
              style: AppTextStyles.kCaption14SemiBoldTextStyle
          ),
          Text(
              'STD - 12(B)',
              style: AppTextStyles.kSmall12SemiBoldTextStyle.copyWith(color: AppColors.white60)
          ),
        ],
      ),
    );
  }
}