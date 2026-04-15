import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'package:msc_auth_app/widgets/cstm_pry_text_feild.dart';
import 'package:msc_auth_app/widgets/images_string.dart';
import 'package:msc_auth_app/widgets/primary_button.dart' hide PrimaryButton;
import '../../../theme/text_style.dart';
import '../../../widgets/outline_button.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../verification/view/otp_verification_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _keepLoggedIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: const Text(""),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 14, right: 14, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Login Account",
              style: AppTextStyles.kBody24SemiBoldTextStyle
                  .copyWith(color: AppColors.info60),
            ),
            Text(
              "Welcome back!",
              style: AppTextStyles.kBody16SemiBoldTextStyle
                  .copyWith(color: AppColors.white100),
            ),
            const SizedBox(height: 20),
            PrimaryTextField(
              controller: TextEditingController(),
              hintText: "john@domain.com",
              hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle.copyWith(color: AppColors.white60),
              labelText: "Email",
              labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle.copyWith(color: AppColors.info60),
              keyboardType: TextInputType.emailAddress,
              borderRadius: 12,
              focusedBorderColor: AppColors.info60,
              onChanged: (value) {},
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Email is required";
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            PrimaryTextField(
              controller: TextEditingController(),
              hintText: "*********",
              hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle.copyWith(color: AppColors.white60),
              labelText: "Password",
              isPassword: true,
              labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle.copyWith(color: AppColors.info60),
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
            const SizedBox(height: 20),
            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _keepLoggedIn,
                    onChanged: (val) =>
                        setState(() => _keepLoggedIn = val ?? false),
                    activeColor: AppColors.info60,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Keep me logged in",
                  style: AppTextStyles.kSmall12SemiBoldTextStyle
                      .copyWith(color: AppColors.white100),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(title: "Login", onTap: (){
              Get.to(VerificationPage());
            }),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: Divider(thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    "or sign in with",
                    style: AppTextStyles.kSmall12SemiBoldTextStyle
                        .copyWith(color: Colors.grey),
                  ),
                ),
                const Expanded(child: Divider(thickness: 1)),
              ],
            ),
            const SizedBox(height: 20),

            OutlineButton(
              onTap: () {},
              logo: Image.asset(google),
              label: "Continue with Google",
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

}




