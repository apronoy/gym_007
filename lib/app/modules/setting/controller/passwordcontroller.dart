// lib/app/modules/profile/controllers/change_password_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kenzeno/app/modules/setting/service/setting_service.dart';
import 'package:kenzeno/app/modules/auth/controllers/authcontroller.dart';
import 'package:kenzeno/app/modules/auth/views/passconfirmation.dart';
import 'package:toastification/toastification.dart';
import 'package:kenzeno/app/res/fonts/textstyle.dart';
import 'package:kenzeno/app/res/colors/colors.dart';

class PasswordController extends GetxController {
  final SettingService service = Get.find();
  final Authcontroller authController = Get.find<Authcontroller>();

  var oldPassword = ''.obs;
  var newPassword = ''.obs;
  var confirmPassword = ''.obs;

  var email = ''.obs;
  var otp = ''.obs;

  var isLoading = false.obs;
  var showOld = false.obs;
  var showNew = false.obs;
  var showConfirm = false.obs;

  bool get passwordsMatch => newPassword.value == confirmPassword.value;

  bool get isValid {
    if (email.value.isNotEmpty && otp.value.isNotEmpty) {
      // Reset flow
      return newPassword.value.isNotEmpty && newPassword.value.length >= 8;
    }
    // Normal change flow
    return oldPassword.value.isNotEmpty &&
        newPassword.value.isNotEmpty &&
        confirmPassword.value.isNotEmpty &&
        newPassword.value.length >= 8 &&
        passwordsMatch;
  }

  Future<void> submit() async {
    isLoading(true);

    if (email.value.isNotEmpty && otp.value.isNotEmpty) {
      // Forgot Password Reset Flow
      final success = await authController.passwordResetConfirm(
        email: email.value,
        otp: otp.value,
        newPassword: newPassword.value,
      );

      isLoading(false);

      if (success) {
        _showSuccessToast("Password reset successfully");
        // Clear fields
        email.value = '';
        otp.value = '';
        newPassword.value = '';
        confirmPassword.value = '';

        Get.offAll(() => Passconfirmation(), transition: Transition.rightToLeft);
      } else {
        _showErrorToast("Failed to reset password. Please try again.");
      }
    } else {
      // Normal Change Password Flow (logged in)
      final result = await service.changePassword(
        oldPassword: oldPassword.value,
        newPassword: newPassword.value,
        confirmPassword: confirmPassword.value,
      );

      isLoading(false);

      if (result == "success") {
        _showSuccessToast("Password changed successfully");
        // Clear fields
        oldPassword.value = '';
        newPassword.value = '';
        confirmPassword.value = '';

        Get.back(); // close screen
      }
    }
  }

  void _showSuccessToast(String message) {
    toastification.show(
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      primaryColor: AppColor.green16A34A,
      foregroundColor: Colors.white,
      title: Text(
        "Success",
        style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
      ),
      description: Text(
        message,
        style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
      ),
      alignment: Alignment.topRight,
      autoCloseDuration: const Duration(seconds: 4),
      borderRadius: BorderRadius.circular(12),
      showProgressBar: true,
    );
  }

  void _showErrorToast(String message) {
    toastification.show(
      type: ToastificationType.error,
      style: ToastificationStyle.fillColored,
      primaryColor: Colors.red,
      foregroundColor: Colors.white,
      title: Text(
        "Error",
        style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
      ),
      description: Text(
        message,
        style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
      ),
      alignment: Alignment.topRight,
      autoCloseDuration: const Duration(seconds: 4),
      borderRadius: BorderRadius.circular(12),
      showProgressBar: true,
    );
  }
}
