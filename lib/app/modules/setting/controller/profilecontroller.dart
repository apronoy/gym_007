// profile_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../setup/controllers/bottomsheetcontroller.dart';
import '../model/profile_model.dart';
import '../service/setting_service.dart';
import 'package:toastification/toastification.dart';
import 'package:kenzeno/app/res/fonts/textstyle.dart';
import 'package:kenzeno/app/res/colors/colors.dart';

class ProfileController extends GetxController {
  final SettingService _service = SettingService();

  var profile = ProfileModel().obs;
  var isLoading = false.obs;

  // Editing Controllers
  final fullNameController = TextEditingController();
  final dobController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();

  void _updateEditingControllers() {
    final p = profile.value;
    fullNameController.text = p.fullName ?? '';
    dobController.text = p.dateOfBirth ?? '';
    weightController.text =
        p.weightKg != null ? p.weightKg!.toStringAsFixed(1) : '';
    heightController.text =
        p.heightCm != null ? p.heightCm!.toStringAsFixed(1) : '';
    emailController.text = p.email ?? '';
    mobileController.text = p.phoneNumber ?? '';
  }

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  @override
  void onReady() {
    super.onReady();
    fetchProfile();
  }

  @override
  void onResume() {
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      final fetchedProfile = await _service.fetchProfile();
      profile.value = fetchedProfile;
      _updateEditingControllers();
    } catch (e) {
      print(e.toString());
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        primaryColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text(
          'Error',
          style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
        ),
        description: Text(
          e.toString(),
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile({
    String? fullName,
    String? dateOfBirth,
    String? gender,
    double? heightCm,
    double? weightKg,
    String? goal,
    String? activityLevel,
    String? avatar,
  }) async {
    try {
      isLoading.value = true;

      // Get the BottomSheetController instance
      final BottomSheetController bottomSheetController = Get.find<BottomSheetController>();

      // Use the picked image path from the BottomSheetController if available, otherwise use the passed avatar
      final String? finalAvatarPath = bottomSheetController.pickedImage.value?.path ?? avatar;

      final updatedProfile = await _service.updateProfile(
        fullName: fullName,
        dateOfBirth: dateOfBirth,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
        goal: goal,
        activityLevel: activityLevel,
        avatar: finalAvatarPath, // Use the determined avatar path
      );

      profile.value = updatedProfile;

      // Clear the picked image after a successful update
      bottomSheetController.pickedImage.value = null;

      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.fillColored,
        primaryColor: AppColor.green16A34A,
        foregroundColor: Colors.white,
        title: Text(
          'Success',
          style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
        ),
        description: Text(
          'Profile updated successfully!',
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        primaryColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text(
          'Update Failed',
          style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
        ),
        description: Text(
          e.toString(),
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    dobController.dispose();
    weightController.dispose();
    heightController.dispose();
    emailController.dispose();
    mobileController.dispose();
    super.onClose();
  }
}
