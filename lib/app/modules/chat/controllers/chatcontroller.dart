// lib/app/modules/chat/controllers/chatcontroller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kenzeno/app/modules/setting/controller/profilecontroller.dart';
import 'package:kenzeno/app/modules/setup/controllers/setup_controller.dart';
import 'package:kenzeno/app/res/assets/asset.dart';
import '../service/chat_service.dart';
import 'package:toastification/toastification.dart';
import 'package:kenzeno/app/res/fonts/textstyle.dart';
import 'package:kenzeno/app/res/colors/colors.dart';

class Message {
  final String text;
  final String time;
  final bool isUser;

  Message({required this.text, required this.time, required this.isUser});
}

class ChatController extends GetxController {
  final ChatService _chatService = ChatService();

  var messages = <Message>[].obs;
  var isLoading = false.obs;

  var coachName = 'Salma'.obs;
  var coachTagline = "I'm Here To Assist You".obs;
  var coachImage = ''.obs;

  final TextEditingController textController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadCoachInfo();
    loadConversation();
  }

  void loadCoachInfo() {
    final box = GetStorage();
    
    // 1. Try to get from Profile and Setup Controllers (Server Truth)
    String? name;
    String? behavior;
    String? image;

    try {
      if (Get.isRegistered<ProfileController>() && Get.isRegistered<SetupController>()) {
        final profile = Get.find<ProfileController>().profile.value;
        final setup = Get.find<SetupController>();
        
        if (profile.coachType != null) {
          final coach = setup.coaches.firstWhereOrNull((c) => c.id == profile.coachType);
          if (coach != null) {
            name = coach.name;
            behavior = coach.behavior;
            image = switch (coach.id) {
              1 => ImageAssets.img_11,
              2 => ImageAssets.img_12,
              3 => ImageAssets.img_13,
              4 => ImageAssets.img_14,
              _ => ImageAssets.img_11,
            };
          }
        }
      }
    } catch (e) {
      print("Error fetching coach from controllers: $e");
    }

    // 2. Fallback to GetStorage (Local Selection)
    coachName.value = name ?? box.read('coach_name') ?? 'Salma';
    coachTagline.value = behavior ?? box.read('coach_behavior') ?? "I'm Here To Assist You";
    coachImage.value = image ?? box.read('coach_image') ?? ImageAssets.img_12;
  }

  Future<void> loadConversation() async {
    try {
      isLoading.value = true;
      final convo = await _chatService.getConversation();

      final DateFormat formatter = DateFormat('h:mm a');

      // Load messages: newest at top (index 0) → perfect for reverse: true
      messages.assignAll(
        convo.messages.reversed.map((m) {
          return Message(
            text: m.message,
            time: formatter.format(m.timestamp.toLocal()),
            isUser: m.isUser,
          );
        }).toList(),
      );
    } catch (e) {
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
          "Could not load chat history",
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
      print("Load error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage() async {
    final text = textController.text.trim();
    if (text.isEmpty || isLoading.value) return;

    final now = DateTime.now();
    final timeString = DateFormat('h:mm a').format(now);

    // Show user message immediately
    messages.insert(0, Message(text: text, time: timeString, isUser: true));
    textController.clear();

    isLoading.value = true;

    try {
      await _chatService.sendMessage(text);
      await loadConversation(); // Refresh with real AI reply (even if it's an error)
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        primaryColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text(
          "Failed",
          style: AppTextStyles.poppinsBold.copyWith(color: Colors.white),
        ),
        description: Text(
          "Could not send message",
          style: AppTextStyles.poppinsRegular.copyWith(color: Colors.white),
        ),
        alignment: Alignment.topRight,
        autoCloseDuration: const Duration(seconds: 4),
        borderRadius: BorderRadius.circular(12),
        showProgressBar: true,
      );
      messages.removeAt(0); // remove failed message
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
