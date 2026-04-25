// lib/app/modules/profile/controllers/change_password_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kenzeno/app/modules/setting/service/setting_service.dart';
import 'package:toastification/toastification.dart';
import 'package:kenzeno/app/res/fonts/textstyle.dart';
import 'package:kenzeno/app/res/colors/colors.dart';

class PasswordController extends GetxController {
  final SettingService service = Get.find();

  var oldPassword = ''.obs;
  var newPassword = ''.obs;
  var confirmPassword = ''.obs;

  var isLoading = false.obs;
  var showOld = false.obs;
  var showNew = false.obs;
  var showConfirm = false.obs;

  bool get passwordsMatch => newPassword.value == confirmPassword.value;

  bool get isValid =>
      oldPassword.value.isNotEmpty &&
      newPassword.value.isNotEmpty &&
      confirmPassword.value.isNotEmpty &&
      newPassword.value.length >= 8 &&
      passwordsMatch;

  Future<void> submit() async {
    isLoading(true);

    final result = await service.changePassword(
      oldPassword: oldPassword.value,
      newPassword: newPassword.value,
      confirmPassword: confirmPassword.value,
    );

    isLoading(false);

    if (result == "success") {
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
          "Password changed successfully",
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );

      // Clear fields
      oldPassword.value = '';
      newPassword.value = '';
      confirmPassword.value = '';

      Get.back(); // close screen
    }
  }
}
