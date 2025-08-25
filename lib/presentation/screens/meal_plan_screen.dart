import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/meal_video_widget.dart';

import '../../gen/assets.gen.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/text_widget.dart';

class MealPlanScreen extends StatelessWidget {
  const MealPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 15, right: 15, top: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextWidget(
                            text: 'Diet Plans',
                            fontSize: 24,
                            weight: FontWeight.w600,
                          ),
                          Container(
                            alignment: Alignment.bottomRight,
                            child: Assets.images.diet1.image(
                              width: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 90.sw,
                        height: 1,
                        color: Color(0xFF00FF05),
                      ),
                    ),
                    SingleChildScrollView(
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 10),
                          MealVideoWidget(),
                          MealVideoWidget(),
                          MealVideoWidget(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // return Scaffold(
    //   body: Stack(
    //     fit: StackFit.expand,
    //     children: [
    //       Positioned.fill(
    //         top: 0,
    //         child: Stack(
    //           children: [
    //             Positioned(
    //               top: 40,
    //               left: 10,
    //               child: Row(
    //                 children: [
    //                   IconButton(
    //                     onPressed: () {
    //                       context.pop();
    //                     },
    //                     icon: const Icon(
    //                       Icons.arrow_back_ios_new,
    //                       color: ColorName.primaryColor,
    //                     ),
    //                   ),
    //                   const SizedBox(width: 50),
    //                   Assets.images.yearseLogo.image(
    //                     width: 150,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //             Positioned(
    //               top: 0,
    //               bottom: 60,
    //               left: 0,
    //               right: 50,
    //               child: Align(
    //                 child: Assets.images.yearseLogo.image(
    //                   width: 100,
    //                 ),
    //               ),
    //             ),
    //             Positioned(
    //               bottom: 0,
    //               child: Align(
    //                 child: Container(
    //                   height: 80.sh,
    //                   width: 100.sw,
    //                   decoration: const BoxDecoration(
    //                     color: Colors.white,
    //                     borderRadius: BorderRadius.only(
    //                       topLeft: Radius.circular(20),
    //                       topRight: Radius.circular(20),
    //                     ),
    //                   ),
    //                   child: Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       const Padding(
    //                         padding: EdgeInsets.symmetric(
    //                             horizontal: 15, vertical: 15),
    //                         child: TextWidget(
    //                           text: '30 Days meal plan',
    //                           fontSize: 24,
    //                           weight: FontWeight.w600,
    //                         ),
    //                       ),
    //                       Expanded(
    //                         child: Stack(
    //                           children: [
    //                             Assets.images.background.image(
    //                               fit: BoxFit.cover,
    //                             ),
    //                             SingleChildScrollView(
    //                               child: const Column(
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: [
    //                                   SizedBox(height: 10),
    //                                   MealVideoWidget(),
    //                                   MealVideoWidget(),
    //                                   MealVideoWidget(),
    //                                 ],
    //                               ),
    //                             )
    //                           ],
    //                         ),
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //               ),
    //             ),
    //             Positioned(
    //               right: 0,
    //               top: 100,
    //               child: Assets.images.diet1.image(
    //                 width: 150,
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }
}
