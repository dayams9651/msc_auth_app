import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'package:msc_auth_app/widgets/images_string.dart';
import 'package:msc_auth_app/widgets/primary_button.dart';

import 'login_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});


  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          automaticallyImplyLeading: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Welcome", style: AppTextStyles.kBody24SemiBoldTextStyle.copyWith(color: AppColors.info60),),
              Text("Login to continue", style: AppTextStyles.kBody16SemiBoldTextStyle.copyWith(color: AppColors.white100),),
            ],
          ),
        ),
      body: Padding(
        padding: EdgeInsets.only(left: 14.0, right: 14),
        child: Column(
          children: [
            SizedBox(height: 78,),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Image.asset(
                  logo,
                  filterQuality: FilterQuality.high,

                ),
              ),
            ),
            SizedBox(height: 20,),
            Text("MsC Authenticator App", style: AppTextStyles.kBody16SemiBoldTextStyle.copyWith(color: AppColors.white100),),
            Text("For .......", style: AppTextStyles.kBody16SemiBoldTextStyle.copyWith(color: AppColors.white100),),
            SizedBox(height: 290,),
            PrimaryButton(title: "Login", onTap: (){
              Get.to(LoginPage());
            })
          ],
        ),
      )
    );
  }
}
