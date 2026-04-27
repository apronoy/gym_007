// lib/app/modules/profile/views/password_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kenzeno/app/modules/auth/views/forgotpassword.dart';

import 'package:kenzeno/app/res/colors/colors.dart';
import 'package:kenzeno/app/res/fonts/textstyle.dart';
import 'package:kenzeno/app/widgets/backbutton_widget.dart';
import 'package:kenzeno/app/widgets/custom_button.dart';
import 'package:kenzeno/app/widgets/textfield.dart';
import '../controller/passwordcontroller.dart';

class Updatepassword extends StatelessWidget {
  final PasswordController controller = Get.find<PasswordController>();
  final String? email;
  final String? otp;

  Updatepassword({super.key, this.email, this.otp}) {
    if (email != null && otp != null) {
      controller.email.value = email!;
      controller.otp.value = otp!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.black111214,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButtonBox(),
        title: Text(
          email != null ? "Reset Password" : "Update Password",
          style: AppTextStyles.poppinsSemiBold.copyWith(
            fontSize: 20.sp,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (email == null) ...[
                // Only show Old Password if we are not in reset flow
                SizedBox(height: 20.h),
              ],

              Text(
                "New Password",
                style: AppTextStyles.poppinsRegular.copyWith(
                  color: AppColor.customPurple,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 10.h),
              Obx(
                () => InputTextWidget(
                  controller: TextEditingController()
                    ..text = controller.newPassword.value
                    ..selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.newPassword.value.length),
                    ),
                  hintText: 'Enter new password',
                  obscureText: true,
                  onChanged: (v) => controller.newPassword.value = v,
                  backgroundColor: Colors.white,
                  textColor: AppColor.black232323,
                  hintTextColor: AppColor.gray9CA3AF,
                  borderRadius: 15.r,
                  height: 40.h,
                ),
              ),
              SizedBox(height: 20.h),

              if (email == null) ...[
                Text(
                  "Confirm New Password",
                  style: AppTextStyles.poppinsRegular.copyWith(
                    color: AppColor.customPurple,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 10.h),
                Obx(
                  () => InputTextWidget(
                    controller: TextEditingController()
                      ..text = controller.confirmPassword.value
                      ..selection = TextSelection.fromPosition(
                        TextPosition(
                          offset: controller.confirmPassword.value.length,
                        ),
                      ),
                    hintText: 'Confirm new password',
                    obscureText: true,
                    onChanged: (v) => controller.confirmPassword.value = v,
                    backgroundColor: Colors.white,
                    textColor: AppColor.black232323,
                    hintTextColor: AppColor.gray9CA3AF,
                    borderRadius: 15.r,
                    height: 40.h,
                  ),
                ),
              ],

              SizedBox(height: 50.h),

              Obx(
                () => CustomButton(
                  onPress: () async {
                    if (controller.isValid) {
                      await controller.submit();
                    }
                  },
                  title: controller.isLoading.value
                      ? (email != null ? "Resetting..." : "Changing...")
                      : (email != null ? "Reset Password" : "Change Password"),
                  loading: controller.isLoading.value,
                  fontSize: 16.sp,
                  height: 45.h,
                  radius: 28.r,
                  fontWeight: FontWeight.w700,
                  textColor: Colors.white,
                  buttonColor: controller.isValid
                      ? AppColor.customPurple
                      : AppColor.white.withOpacity(0.1),
                  borderColor: AppColor.customPurple.withOpacity(0.3),
                ),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required Function(String) onChanged,
    bool showForgot = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.poppinsRegular.copyWith(
                color: AppColor.customPurple,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (showForgot)
              GestureDetector(
                onTap: () => Get.to(
                  ForgotPassword(),
                  transition: Transition.rightToLeft,
                ),
                child: Text(
                  "Forgot Password?",
                  style: TextStyle(
                    color: AppColor.customPurple,
                    fontSize: 12.sp,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        InputTextWidget(
          controller: controller,
          hintText: 'Enter your password',
          obscureText: obscureText,
          onChanged: onChanged,
          backgroundColor: Colors.white,
          textColor: AppColor.black232323,
          hintTextColor: AppColor.gray9CA3AF,
          borderRadius: 15.r,
          height: 40.h,
        ),
      ],
    );
  }
}
