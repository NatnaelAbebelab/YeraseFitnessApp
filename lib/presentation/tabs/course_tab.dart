import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../../bloc/category/category_bloc.dart';

class CourseTab extends StatefulWidget {
  const CourseTab({super.key});

  @override
  State<CourseTab> createState() => _CourseTabState();
}

class _CourseTabState extends State<CourseTab> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(GetCategories());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          child: Stack(
            children: [
              Assets.images.courseBackground.image(),
              Positioned(
                top: 0,
                bottom: 60,
                left: 0,
                right: 50,
                child: Align(
                  child: Assets.images.yearseLogo.image(
                    width: 100,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          child: Align(
            child: Container(
              height: 65.sh,
              width: 100.sw,
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TextWidget(
                    text: 'Courses',
                    fontSize: 24,
                    weight: FontWeight.w600,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Assets.images.background.image(
                          fit: BoxFit.cover,
                        ),
                        BlocBuilder<CategoryBloc, CategoryState>(
                            builder: (context, state) {
                          if (state is CategorySuccess) {
                            return SizedBox(
                              width: 100.sw,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    for (int i = 0;
                                        i < state.categories.length;
                                        i++)
                                      _buildButton(
                                        title: state.categories[i].name,
                                        description:
                                            state.categories[i].description,
                                        imagePath: Assets.images.course1.path,
                                        isRight: i % 2 == 0,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            spacing: 20,
                            children: [
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  height: 100,
                                  width: 100.sw,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 10,
                                        spreadRadius: 3,
                                        color: Colors.black12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  height: 100,
                                  width: 100.sw,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 10,
                                        spreadRadius: 3,
                                        color: Colors.black12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  height: 100,
                                  width: 100.sw,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 10,
                                        spreadRadius: 3,
                                        color: Colors.black12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        })
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
      ],
    );
  }

  _buildButton({
    required String title,
    required String description,
    required String imagePath,
    required bool isRight,
  }) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(RouteName.courseDetail);
      },
      child: Stack(
        children: [
          Container(
            width: 100.sw,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(vertical: 15),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  blurRadius: 10,
                  spreadRadius: 3,
                  color: Colors.black12,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment:
                  isRight ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                TextWidget(
                  text: title,
                  fontSize: 20,
                  weight: FontWeight.w600,
                ),
                SizedBox(
                  width: 45.sw,
                  child: TextWidget(
                    text: description,
                    fontSize: 11,
                    weight: FontWeight.w300,
                  ),
                )
              ],
            ),
          ),
          Positioned(
            right: isRight ? 0 : null,
            top: 0,
            bottom: 10,
            child: Image.asset(
              imagePath,
              width: 144,
              height: 115,
            ),
          ),
        ],
      ),
    );
  }
}
