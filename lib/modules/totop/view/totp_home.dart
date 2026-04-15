import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_auth_app/modules/loginQR/view/login_with_qr_page.dart';
import 'package:msc_auth_app/modules/totop/view/manual_passkey_page.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';

class TotpPage extends StatefulWidget {
  @override
  _TotpPageState createState() => _TotpPageState();
}

class _TotpPageState extends State<TotpPage> {
  bool _showOptions = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text("TOTP", style: AppTextStyles.kSmall12SemiBoldTextStyle,),
        backgroundColor: AppColors.white,
      ),
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Icon(Icons.key, size: 80, color: AppColors.info60,),
                  Text("Strong security with MsC Authenticator App", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),),
                  SizedBox(height: 10,),
                  Text("Get verification codes for all your accounting using 2-Step Verification", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),)
                ],
              ),
            ),
          ),
          if (_showOptions)
            Positioned(
              bottom: 90,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildOption(
                    icon: Icons.qr_code_scanner,
                    label: "Scan a QR code",
                    onTap: () {
                      Get.to(QrLoginPage());
                    },
                  ),
                  SizedBox(height: 10),
                  _buildOption(
                    icon: Icons.keyboard,
                    label: "Enter a setup key",
                    onTap: () {
                      Get.to(ManualPasskeyPage());
                    },
                  ),
                  SizedBox(height: 50,)
                ],
              ),
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.info40,
        onPressed: () {
          setState(() {
            _showOptions = !_showOptions;
          });
        },
        child: Icon(Icons.add, color: AppColors.white, fontWeight: FontWeight.bold,),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              SizedBox(width: 8),
              Text(label, style: AppTextStyles.kSmall10RegularTextStyle,),
            ],
          ),
        ),
      ),
    );
  }
}