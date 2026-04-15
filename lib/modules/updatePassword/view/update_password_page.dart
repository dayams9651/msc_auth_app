import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'package:msc_auth_app/widgets/cstm_pry_text_feild.dart';

enum PasswordStrength { none, weak, fair, strong, veryStrong }

class UpdatePasswordPage extends StatefulWidget {
  const UpdatePasswordPage({super.key});

  @override
  State<UpdatePasswordPage> createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  PasswordStrength _passwordStrength = PasswordStrength.none;

  late AnimationController _strengthAnimController;
  late Animation<double> _strengthAnimation;

  @override
  void initState() {
    super.initState();
    _strengthAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _strengthAnimation = CurvedAnimation(
      parent: _strengthAnimController,
      curve: Curves.easeInOut,
    );

    _newPasswordController.addListener(_evaluatePasswordStrength);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _strengthAnimController.dispose();
    super.dispose();
  }

  void _evaluatePasswordStrength() {
    final password = _newPasswordController.text;
    PasswordStrength strength = PasswordStrength.none;

    if (password.isEmpty) {
      strength = PasswordStrength.none;
    } else if (password.length < 6) {
      strength = PasswordStrength.weak;
    } else {
      int score = 0;
      if (password.length >= 8) score++;
      if (password.length >= 12) score++;
      if (RegExp(r'[A-Z]').hasMatch(password)) score++;
      if (RegExp(r'[a-z]').hasMatch(password)) score++;
      if (RegExp(r'[0-9]').hasMatch(password)) score++;
      if (RegExp(r'[!@#$&*~%^()_\-+=\[\]{}|;:,.<>?]').hasMatch(password)) score++;

      if (score <= 2) {
        strength = PasswordStrength.weak;
      } else if (score == 3) {
        strength = PasswordStrength.fair;
      } else if (score == 4 || score == 5) {
        strength = PasswordStrength.strong;
      } else {
        strength = PasswordStrength.veryStrong;
      }
    }

    setState(() {
      _passwordStrength = strength;
    });

    if (strength != PasswordStrength.none) {
      _strengthAnimController.forward(from: 0);
    } else {
      _strengthAnimController.reset();
    }
  }

  Color _getStrengthColor() {
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        return const Color(0xFFFF4D4D);
      case PasswordStrength.fair:
        return const Color(0xFFFFB020);
      case PasswordStrength.strong:
        return const Color(0xFF3DC98A);
      case PasswordStrength.veryStrong:
        return const Color(0xFF00B4D8);
      case PasswordStrength.none:
        return Colors.transparent;
    }
  }

  String _getStrengthLabel() {
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.fair:
        return 'Fair';
      case PasswordStrength.strong:
        return 'Strong';
      case PasswordStrength.veryStrong:
        return 'Very Strong';
      case PasswordStrength.none:
        return '';
    }
  }

  double _getStrengthProgress() {
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        return 0.25;
      case PasswordStrength.fair:
        return 0.5;
      case PasswordStrength.strong:
        return 0.75;
      case PasswordStrength.veryStrong:
        return 1.0;
      case PasswordStrength.none:
        return 0.0;
    }
  }

  IconData _getStrengthIcon() {
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        return Icons.sentiment_very_dissatisfied_rounded;
      case PasswordStrength.fair:
        return Icons.sentiment_neutral_rounded;
      case PasswordStrength.strong:
        return Icons.sentiment_satisfied_rounded;
      case PasswordStrength.veryStrong:
        return Icons.sentiment_very_satisfied_rounded;
      case PasswordStrength.none:
        return Icons.lock_outline_rounded;
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 12),
                Text('Password updated successfully!'),
              ],
            ),
            backgroundColor: const Color(0xFF3DC98A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),

      // ✅ Button pinned at bottom, never scrolls away
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: SizedBox(
            height: 49,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                const Color(0xFF6C63FF).withOpacity(0.6),
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_reset_rounded, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Update Password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: const Color(0xFF6C63FF),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
              title: Text(
                'Update Password',
                style: AppTextStyles.kBody20RegularTextStyle
                    .copyWith(color: AppColors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0F4C81),
                          Color(0xFF1A6ABF),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -20, right: -30,
                    child: Container(
                      width: 130, height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 30, right: 60,
                    child: Container(
                      width: 70, height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 30, left: 20,
                    child: Icon(
                      Icons.shield_rounded,
                      size: 40,
                      color: Colors.white.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ✅ Only form fields scroll — no button inside here
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFF6C63FF),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Choose a strong password with at least 8 characters, numbers and symbols.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4A3FCC),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    PrimaryTextField(
                      controller: _currentPasswordController,
                      hintText: "*********",
                      hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.white60),
                      labelText: "Current Password",
                      isPassword: true,
                      labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.info60),
                      keyboardType: TextInputType.emailAddress,
                      borderRadius: 12,
                      focusedBorderColor: AppColors.info60,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    PrimaryTextField(
                      controller: _newPasswordController,
                      hintText: "*********",
                      hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.white60),
                      labelText: "New Password",
                      isPassword: true,
                      labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.info60),
                      keyboardType: TextInputType.emailAddress,
                      borderRadius: 12,
                      focusedBorderColor: AppColors.info60,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password is required";
                        }
                        return null;
                      },
                    ),
                    if (_passwordStrength != PasswordStrength.none ||
                        _newPasswordController.text.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildStrengthIndicator(),
                    ],
                    const SizedBox(height: 10),
                    PrimaryTextField(
                      controller: _confirmPasswordController,
                      hintText: "*********",
                      hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.white60),
                      labelText: "Confirm Password",
                      isPassword: true,
                      labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.info60),
                      keyboardType: TextInputType.emailAddress,
                      borderRadius: 12,
                      focusedBorderColor: AppColors.info60,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildRequirementsCard(),
                    const SizedBox(height: 16), // bottom breathing room
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthIndicator() {
    final color = _getStrengthColor();
    final label = _getStrengthLabel();
    final progress = _getStrengthProgress();
    final icon = _getStrengthIcon();

    return AnimatedBuilder(
      animation: _strengthAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Password Strength',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      label,
                      key: ValueKey(label),
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Progress bar — 4 segments
              Row(
                children: List.generate(4, (index) {
                  final segmentFilled = progress >= (index + 1) / 4;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index < 3 ? 5 : 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        height: 6,
                        decoration: BoxDecoration(
                          color: segmentFilled
                              ? color
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              // Strength tips
              _buildStrengthTip(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStrengthTip() {
    String tip;
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        tip = 'Add more characters to make it stronger';
        break;
      case PasswordStrength.fair:
        tip = 'Try adding uppercase letters or numbers';
        break;
      case PasswordStrength.strong:
        tip = 'Great! Add symbols for even more security';
        break;
      case PasswordStrength.veryStrong:
        tip = 'Excellent! Your password is very secure';
        break;
      case PasswordStrength.none:
        tip = '';
    }

    if (tip.isEmpty) return const SizedBox.shrink();

    return Text(
      tip,
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey.shade600,
        height: 1.3,
      ),
    );
  }

  Widget _buildRequirementsCard() {
    final password = _newPasswordController.text;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Password Requirements',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D2B55),
            ),
          ),
          const SizedBox(height: 12),
          _buildRequirementRow(
            'At least 8 characters',
            password.length >= 8,
          ),
          _buildRequirementRow(
            'At least one uppercase letter',
            RegExp(r'[A-Z]').hasMatch(password),
          ),
          _buildRequirementRow(
            'At least one number',
            RegExp(r'[0-9]').hasMatch(password),
          ),
          _buildRequirementRow(
            'At least one special character',
            RegExp(r'[!@#$&*~%^()_\-+=\[\]{}|;:,.<>?]').hasMatch(password),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementRow(String text, bool met, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: met
                  ? const Color(0xFF3DC98A).withOpacity(0.15)
                  : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              met ? Icons.check_rounded : Icons.remove_rounded,
              size: 13,
              color: met ? const Color(0xFF3DC98A) : Colors.grey.shade400,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: met ? const Color(0xFF2D2B55) : Colors.grey.shade500,
              fontWeight: met ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

