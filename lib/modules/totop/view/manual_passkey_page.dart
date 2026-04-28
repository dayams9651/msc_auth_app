import 'package:flutter/material.dart';
import 'package:msc_auth_app/modules/verification/view/otp_verification_page.dart';
import 'package:msc_auth_app/theme/text_style.dart';
import 'package:msc_auth_app/theme/theme.dart';
import 'package:msc_auth_app/widgets/cstm_pry_text_feild.dart';

import 'package:get/get.dart';


class ManualPasskeyPage extends StatefulWidget {
  final void Function(String issuer, String secret) onAccountAdded;

  const ManualPasskeyPage({super.key, required this.onAccountAdded});

  @override
  State<ManualPasskeyPage> createState() => _ManualPasskeyPageState();
}

class _ManualPasskeyPageState extends State<ManualPasskeyPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedKeyType;

  final _codeNameController = TextEditingController();
  final _keyController = TextEditingController();

  final List<String> _keyTypes = [
    'Time zone based',
  ];

  @override
  void dispose() {
    _codeNameController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Enter Code Details",
          style: AppTextStyles.kSmall12SemiBoldTextStyle,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Code Name ──
                    PrimaryTextField(
                      controller: _codeNameController,
                      hintText: "KawasfDFG3234",
                      hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.white60),
                      labelText: "Code Name",
                      labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.info60),
                      keyboardType: TextInputType.text,
                      borderRadius: 12,
                      focusedBorderColor: AppColors.info60,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Code name is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Your Key ──
                    PrimaryTextField(
                      controller: _keyController,
                      hintText: "GHFDSA2343424BD",
                      hintStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.white60),
                      labelText: "Your key",
                      labelStyle: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: AppColors.info60),
                      keyboardType: TextInputType.text,
                      borderRadius: 12,
                      focusedBorderColor: AppColors.info60,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Key is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Key Type Dropdown ──
                    DropdownButtonFormField<String>(
                      value: _selectedKeyType,
                      isExpanded: false,
                      dropdownColor: Colors.white,
                      menuMaxHeight: 250,
                      borderRadius: BorderRadius.circular(12),
                      style: AppTextStyles.kCaption14SemiBoldTextStyle
                          .copyWith(color: Colors.black),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.info60,
                      ),
                      hint: Text(
                        "Select key type",
                        style: AppTextStyles.kCaption14SemiBoldTextStyle
                            .copyWith(color: AppColors.white60),
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.info60.withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.info60,
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.red,
                            width: 1,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.red,
                            width: 1.5,
                          ),
                        ),
                      ),
                      items: _keyTypes
                          .map(
                            (type) => DropdownMenuItem<String>(
                          value: type,
                          child: Text(
                            type,
                            style: AppTextStyles
                                .kCaption14SemiBoldTextStyle
                                .copyWith(color: Colors.black87),
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (String? value) {
                        setState(() => _selectedKeyType = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Key type is required";
                        }
                        return null;
                      },
                    ),
                  ],
                ),

                // ── Add Button ──
                SizedBox(
                  height: 49,
                  child: PrimaryButton(
                    title: "Add",
                    onTap: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        widget.onAccountAdded(
                          _codeNameController.text.trim(),
                          _keyController.text.trim(),
                        );
                        Get.back();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}