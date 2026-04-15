import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/profile/view/edit_profile_page.dart';
import 'package:msc_auth_app/modules/updatePassword/view/update_password_page.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';


class ProfileHomeScreen extends StatefulWidget {
  const ProfileHomeScreen({super.key});

  @override
  State<ProfileHomeScreen> createState() => _ProfileHomeScreenState();
}

class _ProfileHomeScreenState extends State<ProfileHomeScreen> {
  bool _receivedNotifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient:  LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0F4C81),
                Color(0xFF1A6ABF),
              ],
            ),
          ),
        ),
        title: const Text(""),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10,),
              _buildSectionHeader(' ACCOUNTS'),
              _buildCard([
                _buildNavRow(
                  icon: Icons.person_outline,
                  label: 'Edit Profile',
                  onTap: () {
                    Get.to(() => ProfileScreen());
                  },
                ),
                _buildNavRow(
                  icon: Icons.lock_outline,
                  label: 'Change password',
                  onTap: () {
                    Get.to(UpdatePasswordPage());
                  },
                ),
              ]),
              const SizedBox(height: 24),
              _buildSectionHeader(' PREFERENCES'),
              const SizedBox(height: 8),
              _buildCard([
                _buildToggleRow(
                  icon: Icons.notifications_none_outlined,
                  label: 'Received\nNotifications',
                  value: _receivedNotifications,
                  onChanged: (val) =>
                      setState(() => _receivedNotifications = val),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Container(
        height: 35,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Color(0xFFE8EFF5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.kSmall12cSemiBoldTextStyle.copyWith(
                color: AppColors.info60
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildNavRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.info60),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.kSmall12RegularTextStyle.copyWith(
                  color: AppColors.white60
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: Color(0xFFB0C4D8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.info60),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.kSmall12SemiBoldTextStyle.copyWith(
                color: AppColors.white60,
            ),
          ),),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF4A90D9),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD8E4EE),
          ),
        ],
      ),
    );
  }

}
