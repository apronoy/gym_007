import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:http/http.dart' as http;
import 'package:kenzeno/app/constants/push_notification.dart';
import 'package:kenzeno/app/modules/auth/views/otp.dart';
import 'package:kenzeno/app/modules/auth/views/login.dart';
import 'package:kenzeno/app/modules/home/views/navbar.dart';
import 'package:kenzeno/app/modules/setup/views/setup.dart';

import '../../../constants/appconstants.dart';

import '../../../res/colors/colors.dart';

import '../../../res/fonts/textstyle.dart';

import '../models/signupmodel.dart';
import '../models/usermodel.dart';
import '../../setting/model/profile_model.dart';
import '../services/auth_service.dart';
import '../views/passconfirmation.dart';
import 'package:toastification/toastification.dart';

import '../../home/controllers/homecontroller.dart';
import '../../home/controllers/navcontroller.dart';
import '../../home/controllers/searchcontroller.dart';
import '../../setting/controller/profilecontroller.dart';
import '../../workout/controllers/workoutcontroller.dart';
import '../../setup/controllers/setup_controller.dart';
import '../../home/controllers/calender_controller.dart';
import '../../nutrition/controllers/nutri_controller.dart';

class Authcontroller extends GetxController {
  RxBool ischecked = false.obs;
  final storage = GetStorage();
  final RxString frompage = "".obs;
  final namecontroller = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmpasswordController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final isLoading = false.obs;
  final isLoadingsignup = false.obs;
  final isLoadingpass = false.obs;
  final isLoadingverify = false.obs;
  final isLoadingresend = false.obs;
  final isLoadingnewpass = false.obs;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final String _baseUrl = AppConstants.baseUrl;

  final isloadinggmail = false.obs;
  final _authProvider = AuthProvider();
  String registeredEmail = '';

  @override
  void onInit() async {
    super.onInit();
    await _authProvider.refreshAccessToken();
    
    // Refresh all data once we have a valid token
    refreshAllData();

    final savedEmail = storage.read<String>('email');
    final savedPassword = storage.read<String>('password');
    if (savedEmail != null && savedPassword != null) {
      emailController.text = savedEmail;
      passwordController.text = savedPassword;
      ischecked.value = true;
    }
  }

  void _validateInputs({required bool isLogin}) {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPass = confirmpasswordController.text.trim();
    final firstname = namecontroller.text.trim();

    if (email.isEmpty) {
      throw 'Email cannot be empty';
    }
    if (!email.contains('@')) {
      throw 'Invalid email format';
    }
    if (password.isEmpty) {
      throw 'Password cannot be empty';
    }
    if (isLogin) {
      return;
    }
    if (firstname.isEmpty) {
      throw 'Name cannot be empty';
    }

    if (confirmPass.isEmpty) {
      throw 'Confirm password cannot be empty';
    }
    if (password != confirmPass) {
      throw 'Passwords do not match';
    }
    if (password.length < 6) {
      throw 'Password must be at least 6 characters';
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        toastification.show(
          type: ToastificationType.warning,
          style: ToastificationStyle.fillColored,
          primaryColor: Colors.orange,
          foregroundColor: Colors.white,
          title: Text(
            'Google Login Cancelled',
            style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
          ),
          description: Text(
            'Google login was cancelled',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
        return;
      }

      final String name = account.displayName ?? '';
      final String email = account.email;
      isloadinggmail.value = true;

      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/login-social/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "name": name,
          "email": email,
          "auth_provider": "google",
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final box = GetStorage();
        if (data['refresh'] != null) {
          box.write('refreshToken', data['refresh']);
        }
        if (data['access'] != null) {
          box.write('loginToken', data['access']);
        }

        refreshAllData();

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
            'Google login successful',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
      } else {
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
            'Google login failed: ${response.body}',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
      }
    } catch (e) {
      toastification.show(
        type: ToastificationType.info,
        style: ToastificationStyle.fillColored,
        primaryColor: AppColor.green16A34A,
        foregroundColor: Colors.white,
        title: Text(
          'Exception',
          style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
        ),
        description: Text(
          'An error occurred: $e',
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
    } finally {
      isloadinggmail.value = false;
    }
  }

  Future<void> login() async {
    try {
      _validateInputs(isLogin: true);
      isLoading.value = true;

      final user = UserModel(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final result = await _authProvider.login(user);

      if (result == "success") {
        if (ischecked.value) {
          storage.write('email', user.email);
          storage.write('password', user.password);
        } else {
          storage.remove('email');
          storage.remove('password');
        }
        // Always store for gallery session check
        storage.write('session_password', user.password);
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
            'Login successful',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
        try {
          await initFCM().timeout(
            Duration(seconds: 5),
          ); // don't block longer than 5s
        } catch (e) {
          print("⚠️ FCM init failed or timed out: $e");
        }

        refreshAllData();

        Get.offAll(() => Navbar(), transition: Transition.rightToLeft);
      } else {
        throw result;
      }
    } catch (e) {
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

  Future<void> register() async {
    try {
      _validateInputs(isLogin: false);
      isLoadingsignup.value = true;

      final newuser = SignupModel(
        name: namecontroller.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final success = await _authProvider.register(newuser);

      if (success) {
        registeredEmail = newuser.email;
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
            'A',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
        Get.offAll(
          OtpVerification(email: emailController.text, fromPage: "signup"),
          transition: Transition.rightToLeft,
        );
      } else {
        throw 'Registration failed';
      }
    } catch (e) {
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
      isLoadingsignup.value = false;
    }
  }

  Future<void> activateAccount(String otp) async {
    if (otp.length != 4) {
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
          'Invalid OTP',
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
      return;
    }

    try {
      isLoadingverify.value = true;

      if (frompage.value == "signup") {
        final success = await _authProvider.activateAccount(
          emailController.text.trim(),
          otp,
        );
        if (success) {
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
              'Account activated successfully',
              style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
            ),
            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),
            borderRadius: BorderRadius.circular(12),
            showProgressBar: true,
          );
          refreshAllData();
          Get.offAll(Setup(), transition: Transition.rightToLeft);
        } else {
          throw 'Account activation failed';
        }
      } else {
        final success = await _authProvider.otpActivate(
          emailController.text.trim(),
          otp,
        );
        if (success) {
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
              'Password reset successful',
              style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
            ),
            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),
            borderRadius: BorderRadius.circular(12),
            showProgressBar: true,
          );
          Get.to(Passconfirmation(), transition: Transition.rightToLeft);
        } else {
          throw 'Account activation failed';
        }
      }
    } catch (e) {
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
      isLoadingverify.value = false;
    }
  }

  Future<void> resendOtp() async {
    try {
      isLoadingresend.value = true;

      final success = await _authProvider.resendOtp(
        emailController.text.trim(),
      );

      if (success) {
        toastification.show(
          type: ToastificationType.info,
          style: ToastificationStyle.fillColored,
          primaryColor: AppColor.green16A34A,
          foregroundColor: Colors.white,
          title: Text(
            'OTP Sent',
            style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
          ),
          description: Text(
            'Check your email for the OTP',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
      } else {
        throw 'Failed to resend OTP';
      }
    } catch (e) {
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
      isLoadingresend.value = false;
    }
  }

  Future<void> resetPasswordRequest(String email) async {
    try {
      isLoadingpass.value = true;
      registeredEmail = email;
      final success = await _authProvider.resetPassword(registeredEmail);

      if (success) {
        toastification.show(
          type: ToastificationType.info,
          style: ToastificationStyle.fillColored,
          primaryColor: AppColor.green16A34A,
          foregroundColor: Colors.white,
          title: Text(
            'OTP Sent',
            style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
          ),
          description: Text(
            'OTP sent for password reset',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
      } else {
        throw 'Password reset request failed';
      }
    } catch (e) {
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
      isLoadingpass.value = false;
    }
  }

  Future<void> setNewPassword() async {
    emailController.text = registeredEmail;
    _validateInputs(isLogin: true);

    try {
      isLoadingnewpass.value = true;

      final success = await _authProvider.setNewPassword(
        registeredEmail,
        passwordController.text.trim(),
      );
      if (success) {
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
            'Password reset successfully',
            style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 4),
          borderRadius: BorderRadius.circular(12),
          showProgressBar: true,
        );
      } else {
        throw 'Password reset failed';
      }
    } catch (e) {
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
      isLoadingnewpass.value = false;
    }
  }

  Future<bool> passwordResetConfirm({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    return await _authProvider.passwordResetConfirm(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
  }

  void refreshAllData() {
    try {
      // 1. Profile Data
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchProfile();
      }

      // 2. Home Content
      if (Get.isRegistered<HomeController>()) {
        final home = Get.find<HomeController>();
        home.fetchAllArticles();
        home.fetchWorkoutVideos();
        home.fetchActivities();
        home.loadProgress();
        home.fetchRecommendedWorkouts();
      }

      // 3. Workouts
      if (Get.isRegistered<WorkoutController>()) {
        Get.find<WorkoutController>().loadAllWorkouts();
      }

      // 5. Setup Data (Coaches, etc)
      if (Get.isRegistered<SetupController>()) {
        Get.find<SetupController>().fetchCoaches();
      }

      // 6. Navigation (Reset to Home)
      if (Get.isRegistered<NavController>()) {
        Get.find<NavController>().currentIndex.value = 0;
      }

      // 7. FitTracker (Gallery)
      if (Get.isRegistered<GalleryController>()) {
        final gallery = Get.find<GalleryController>();
        gallery.fetchGalleryDashboard();
        gallery.fetchGalleryImages();
      }

      // 8. Nutrition
      if (Get.isRegistered<NutritionController>()) {
        Get.find<NutritionController>().fetchNutritionData();
      }

      // 9. Search
      if (Get.isRegistered<SearchController2>()) {
        Get.find<SearchController2>().performSearch("");
      }
    } catch (e) {
      print("Error refreshing data: $e");
    }
  }

  void logout() {
    try {
      // 1. Clear Token
      storage.remove('loginToken');
    storage.remove('session_password');
      storage.remove('refreshToken');

      // 2. Clear other controllers data
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().profile.value = ProfileModel();
      }
      if (Get.isRegistered<HomeController>()) {
        final home = Get.find<HomeController>();
        home.articles.clear();
        home.activities.clear();
        home.recommendedWorkouts.clear();
        home.progress.value = null;
      }
      if (Get.isRegistered<WorkoutController>()) {
        Get.find<WorkoutController>().workoutsByDifficulty.clear();
      }
      if (Get.isRegistered<SetupController>()) {
        Get.find<SetupController>().coaches.clear();
      }
      if (Get.isRegistered<NavController>()) {
        Get.find<NavController>().currentIndex.value = 0;
      }

      // 3b. Clear Gallery & Nutrition
      if (Get.isRegistered<GalleryController>()) {
        final gallery = Get.find<GalleryController>();
        gallery.dashboardData.value = null;
        gallery.galleryImages.clear();
      }
      if (Get.isRegistered<NutritionController>()) {
        final nutrition = Get.find<NutritionController>();
        nutrition.nutritionData.value = null;
      }

      // 3. Clear Auth Controllers if not checked
      if (!ischecked.value) {
        emailController.clear();
        passwordController.clear();
      }

      // 4. Navigate to Login
      Get.offAll(() => Login(), transition: Transition.rightToLeft);
    } catch (e) {
      print("Error during logout: $e");
      // Still attempt to navigate if something fails
      Get.offAll(() => Login(), transition: Transition.rightToLeft);
    }
  }
}
