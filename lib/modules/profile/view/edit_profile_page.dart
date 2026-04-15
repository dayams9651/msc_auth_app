import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'package:msc_auth_app/widgets/primary_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildBasicInfoSection(context),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        gradient:  LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F4C81),
            Color(0xFF1A6ABF),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 50,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 22, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.white40,
                  child: CircleAvatar(
                    radius: 47,
                    backgroundColor: AppColors.info40,
                    child: Icon(Icons.person, size: 60, color: AppColors.white,),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 35,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EFF5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'BASIC INFORMATION',
                  style: AppTextStyles.kSmall12cSemiBoldTextStyle.copyWith(
                    color: AppColors.info60,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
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
            child: Column(
              children: [
                _buildInfoRow(context, 'Name', 'Daya', isFirst: true),
                _buildDivider(),
                _buildInfoRow(context, 'Gender', 'Male'),
                _buildDivider(),
                _buildInfoRow(context, 'Email', 'daya.kumar@mscorpres.in', isEditable: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context,
      String label,
      String value, {
        bool isFirst = false,
        bool isLast = false,
        bool isEditable = true,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(14) : Radius.zero,
          bottom: isLast ? const Radius.circular(14) : Radius.zero,
        ),
        onTap: isEditable
            ? () => _showEditBottomSheet(context)
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  style: AppTextStyles.kSmall12RegularTextStyle
                      .copyWith(color: AppColors.info80),
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: AppTextStyles.kSmall12RegularTextStyle
                    .copyWith(color: AppColors.white60),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios,
                size: 13,
                  color: AppColors.info80
                // color: isEditable
                //     ? AppColors.info80
                //     : const Color(0xFFBCC8D4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const EditProfileBottomSheet(
        name: 'Daya',
        gender: 'Male',
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 16.0),
      child: Divider(height: 1, thickness: 0.8, color: Color(0xFFF0F4F8)),
    );
  }
}


class EditProfileBottomSheet extends StatefulWidget {
  final String name;
  final String gender;


  const EditProfileBottomSheet({
    super.key,
    required this.name,
    required this.gender,
  });

  @override
  State<EditProfileBottomSheet> createState() => _EditProfileBottomSheetState();
}

class _EditProfileBottomSheetState extends State<EditProfileBottomSheet> {
  late TextEditingController _nameController;
  late String _selectedGender;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _selectedGender = widget.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE4EA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Edit Information',
                style: AppTextStyles.kSmall12cSemiBoldTextStyle.copyWith(
                  color: AppColors.info80,
                  fontSize: 16,
                ),
              ),
              GestureDetector(
                onTap: () => Get.back(),
                child: const Icon(Icons.close, size: 20, color: Color(0xFFBCC8D4)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildFieldLabel('Name'),
          const SizedBox(height: 8),
          _buildTextField(_nameController, 'Enter name'),
          const SizedBox(height: 16),
          _buildFieldLabel('Gender'),
          const SizedBox(height: 8),
          _buildGenderSelector(),
          const SizedBox(height: 8),
          SafeArea(
            child: PrimaryButton(title: "Save Changes", onTap: (){})
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.kSmall12RegularTextStyle.copyWith(
        color: AppColors.info80,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: AppTextStyles.kSmall12RegularTextStyle.copyWith(
        color: AppColors.info20,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.kSmall12RegularTextStyle.copyWith(
          color: AppColors.white60,
          fontSize: 14,
        ),
        filled: true,
        fillColor: const Color(0xFFE8EFF5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4BBBEA), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: _genderOptions.map((gender) {
        final isSelected = _selectedGender == gender;
        final isLast = gender == _genderOptions.last;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedGender = gender),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: isLast ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.info60
                    : AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  gender,
                  style: AppTextStyles.kSmall12RegularTextStyle.copyWith(
                    color: isSelected ? Colors.white : AppColors.info20,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}