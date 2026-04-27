// lib/app/modules/setup/widgets/trainercard.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/setup_controller.dart';
import '../models/coach_model.dart'; // import added

class TrainerCard extends StatelessWidget {
  final Coach coach;
  final String imagePath;
  final SetupController controller = Get.find();

  TrainerCard({
    Key? key,
    required this.coach,
    required this.imagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isSelected = controller.selectedCoachId.value == coach.id;

      return GestureDetector(
        onTap: () async {
          await controller.registerAndSelectCoach(coach, imagePath);
        },
        child: Container(
          width: 360.w,
          height: 400.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: isSelected ? Colors.blueAccent : Colors.transparent,
              width: 3.w,
            ),
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h, left: 5.w, right: 5.w),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      coach.name, // fixed
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      coach.behavior, // fixed
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
