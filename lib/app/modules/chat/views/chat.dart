// lib/app/modules/chat/views/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kenzeno/app/res/assets/asset.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../res/colors/colors.dart';
import '../../../res/fonts/textstyle.dart';
import '../controllers/chatcontroller.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String assistantImagePath;

  const MessageBubble({
    super.key,
    required this.message,
    required this.assistantImagePath,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bgColor = isUser ? AppColor.customPurple : AppColor.white;
    final textColor = isUser ? AppColor.white : AppColor.black111214;
    final timeColor = isUser ? AppColor.purpleCCC2FF : AppColor.gray9CA3AF;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          top: 8.h,
          bottom: 5.h,
          left: isUser ? 50.w : 10.w,
          right: isUser ? 5.w : 50.w,
        ),
        child: Row(
          mainAxisAlignment: isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser)
              CircleAvatar(
                radius: 16.r,
                backgroundImage: AssetImage(assistantImagePath),
                backgroundColor: AppColor.customPurple,
              ),

            if (!isUser) SizedBox(width: 10.w),

            Flexible(
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: BoxConstraints(maxWidth: 250.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30.r),
                        topRight: Radius.circular(30.r),
                        bottomLeft: isUser
                            ? Radius.circular(30.r)
                            : Radius.circular(5.r),
                        bottomRight: isUser
                            ? Radius.circular(5.r)
                            : Radius.circular(30.r),
                      ),
                    ),
                    child: Text(
                      message.text,
                      style: AppTextStyles.poppinsRegular.copyWith(
                        fontSize: 14.sp,
                        color: textColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    message.time,
                    style: AppTextStyles.poppinsRegular.copyWith(
                      fontSize: 10.sp,
                      color: timeColor,
                    ),
                  ),
                ],
              ),
            ),

            if (isUser) SizedBox(width: 20.w),
          ],
        ),
      ),
    );
  }
}

// ─── ChatScreen converted to StatefulWidget ───────────────────────────────────
// Root cause of the blank-on-first-open bug:
// Using Get.put(ChatController()) inside build() means:
//   - On first visit → controller created, onInit() fires, messages load ✅
//   - Navigate away → GetX auto-disposes the controller (linked to widget)
//   - Come back → Get.put finds the tag already registered but disposed,
//     so onInit() does NOT fire again → messages stay empty until hot reload ❌
//
// Fix: StatefulWidget + initState creates a fresh controller with a unique tag
// each time the screen is mounted, and dispose() cleans it up properly.
// ─────────────────────────────────────────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const String _tag = 'chat_screen';

  late ChatController controller;

  @override
  void initState() {
    super.initState();
    // Delete any stale instance first so onInit always fires fresh
    Get.delete<ChatController>(tag: _tag, force: true);
    controller = Get.put(ChatController(), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<ChatController>(tag: _tag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.black111214,
      appBar: AppBar(
        backgroundColor: AppColor.black111214,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Obx(() => Row(
              children: [
                SizedBox(width: 10.w),
                CircleAvatar(
                  radius: 20.r,
                  backgroundImage: controller.coachImage.value.isNotEmpty
                      ? AssetImage(controller.coachImage.value)
                      : const AssetImage(ImageAssets.img_12),
                  backgroundColor: AppColor.customPurple,
                ),
                SizedBox(width: 10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.coachName.value,
                      style: AppTextStyles.poppinsBold.copyWith(
                        color: AppColor.white,
                        fontSize: 18.sp,
                      ),
                    ),
                    Text(
                      controller.coachTagline.value,
                      style: AppTextStyles.poppinsRegular.copyWith(
                        color: AppColor.gray9CA3AF,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ],
            )),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Obx(() {
                  if (controller.isLoading.value &&
                      controller.messages.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColor.customPurple,
                      ),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    itemCount: controller.messages.length,
                    itemBuilder: (context, index) {
                      final message = controller.messages[index];
                      return Obx(() => MessageBubble(
                            message: message,
                            assistantImagePath:
                                controller.coachImage.value.isNotEmpty
                                    ? controller.coachImage.value
                                    : ImageAssets.img_12,
                          ));
                    },
                  );
                }),
                Obx(() {
                  if (controller.isLoading.value &&
                      controller.messages.isNotEmpty) {
                    return Positioned(
                      bottom: 10.h,
                      left: 10.w,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CircleAvatar(
                            radius: 16.r,
                            backgroundImage:
                                controller.coachImage.value.isNotEmpty
                                    ? AssetImage(controller.coachImage.value)
                                    : const AssetImage(ImageAssets.img_12),
                            backgroundColor: AppColor.customPurple,
                          ),
                          SizedBox(width: 10.w),
                          LoadingAnimationWidget.staggeredDotsWave(
                            color: AppColor.customPurple,
                            size: 30.w,
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: const BoxDecoration(color: AppColor.black111214),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                decoration: BoxDecoration(
                  color: AppColor.white30,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: TextField(
                  controller: controller.textController,
                  enabled: !controller.isLoading.value,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTextStyles.poppinsRegular.copyWith(
                    color: AppColor.white,
                    fontSize: 14.sp,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Write Here...',
                    hintStyle: AppTextStyles.poppinsRegular.copyWith(
                      color: AppColor.gray9CA3AF,
                      fontSize: 14.sp,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => controller.sendMessage(),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            GestureDetector(
              onTap: controller.isLoading.value ? null : controller.sendMessage,
              child: Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: controller.isLoading.value
                      ? AppColor.gray9CA3AF
                      : AppColor.customPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: AppColor.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
