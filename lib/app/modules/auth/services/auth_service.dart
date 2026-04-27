import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../constants/appconstants.dart';

import '../models/signupmodel.dart';
import '../models/usermodel.dart';

class AuthProvider {
  final String _baseUrl = AppConstants.baseUrl;
  final GetStorage box = GetStorage();
  final RxString emaill = "".obs;
  final RxString password = "".obs;
  final String refreshtoken = ""; // single storage instance

  // login
  Future<String> login(UserModel user) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toJson()),
      );

      print(response.statusCode);
      print(response.body);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['access'];
        final refresh = data['refresh'];

        if (token != null) box.write('loginToken', token);
        if (refresh != null) box.write('refreshToken', refresh);

        return "success"; // 👉 CLEAR SUCCESS FLAG
      }

      // 🔥 RETURN SERVER ERROR MESSAGE IF EXISTS
      if (data is Map && data.containsKey('detail')) {
        return data['detail']; // e.g. "No active account found"
      }

      // fallback error
      return "Login failed. Please try again.";
    } catch (e) {
      print('Login error: $e');
      return e.toString();
    }
  }

  Future<bool> refreshAccessToken() async {
    final refreshToken = box.read('refreshToken');
    print(refreshToken);

    if (refreshToken == null) {
      print('No refresh token found');
      return false;
    }
    print(refreshToken);
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );
      print(response.statusCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access'];
        final refreshToken = data['refresh'];

        if (newAccessToken != null) {
          box.write('loginToken', newAccessToken);
          box.write('refreshToken', refreshToken);
          print('Access token refreshed successfully');
          return true;
        }
      } else {
        print('Failed to refresh token: ${response.body}');
      }
    } catch (e) {
      print('Token refresh error: $e');
    }
    return false;
  }

  // register
  Future<bool> register(SignupModel newuser) async {
    try {
      print(_baseUrl);
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(newuser.toJson()),
      );
      emaill.value = newuser.email;
      password.value = newuser.password;
      return response.statusCode == 201;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  Future<bool> activateAccount(String email, String otp) async {
    try {
      print("this is for activation response : $otp");
      print("this is for activation response : $email");
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/verify-email/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'otp': otp}),
      );
      print(response.statusCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await login(UserModel(email: emaill.value, password: password.value));
        print("this is for activation response : ${response.body}");
        return true;
      }
      print('Activation failed: ${response.body}');
      return false;
    } catch (e) {
      print('Activation error: $e');
      return false;
    }
  }

  // otpactivate
  Future<bool> otpActivate(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/verify_otp/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'action': "password_reset",
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['action_token'];
        print(token);
        if (token != null) box.write('actionToken', token);
        return true;
      }
      print('OTP Activation failed: ${response.body}');
      return false;
    } catch (e) {
      print('OTP Activation error: $e');
      return false;
    }
  }

  // resend otp
  Future<bool> resendOtp(String email) async {
    print("this is the email : $email");
    final r = await http.post(
      Uri.parse('$_baseUrl/accounts/password-reset/'),
      body: {'email': email, 'purpose': 'password_reset'},
    );
    print("Resend OTP response: ${r.statusCode}");
    print("Resend OTP response: ${r.body}");
    return r.statusCode == 200;
  }

  // reset pass req
  Future<bool> resetPassword(String email) async {
    print("this is email for reset pass : $email");
    final r = await http.post(
      Uri.parse('$_baseUrl/accounts/password-reset/'),
      body: {'email': email, 'purpose': 'password_reset'},
    );
    print("this is response for reset pass : ${r.statusCode}");
    print("this is response for reset pass : ${r.body}");
    return r.statusCode == 200;
  }

  // set new password
  Future<bool> setNewPassword(String email, String newPassword) async {
    final token = box.read("actionToken");
    print(token);
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/reset_password/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "email": email,
        "new_password": newPassword,
        "action_token": token,
      }),
    );

    if (response.statusCode == 200) {
      print('Password reset successful');
      final data = jsonDecode(response.body);
      if (data['access_token'] != null) {
        box.write('loginToken', data['access_token']);
      }
      return true;
    }
    print('Set password failed: ${response.body}');
    return false;
  }

  // password reset confirm
  Future<bool> passwordResetConfirm({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/password-reset-confirm/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "email": email,
          "otp": otp,
          "new_password": newPassword,
        }),
      );

      print("Password reset confirm status: ${response.statusCode}");
      print("Password reset confirm response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      print('Password reset confirm error: $e');
      return false;
    }
  }
}
