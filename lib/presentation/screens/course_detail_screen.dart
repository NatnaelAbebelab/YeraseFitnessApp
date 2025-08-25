import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/course_video_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: 100.sw,
                height: 80.sh,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
              ),
            ),
            const BackgroundImageWidget(),
            Positioned(
              top: 50,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      context.pop();
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: ColorName.primaryColor,
                    ),
                  ),
                  Container(
                    width: 75.sw,
                    alignment: Alignment.center,
                    child: Assets.images.yearseLogo.image(
                      width: 130,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: 100.sw,
                height: 90.sh,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          TextWidget(
                            text: 'Fat Burning',
                            fontSize: 24,
                            weight: FontWeight.w600,
                          ),
                          Container(
                            alignment: Alignment.bottomRight,
                            child: Assets.images.course1.image(
                              width: 170,
                              height: 145,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 90.sw,
                        height: 1,
                        color: Color(0xFF00FF05),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      CourseVideoWidget(),
                      CourseVideoWidget(),
                      CourseVideoWidget(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
