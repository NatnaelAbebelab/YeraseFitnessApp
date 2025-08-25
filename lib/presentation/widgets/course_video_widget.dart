import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class CourseVideoWidget extends StatelessWidget {
  const CourseVideoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              blurRadius: 10,
              spreadRadius: 3,
              color: Colors.black26,
            )
          ]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextWidget(
            text: '30 min Full Body Fat Burn HIIT (NO JUMPING)',
            fontSize: 14,
            weight: FontWeight.w600,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Assets.images.videoDemo.image(
                width: 240,
                height: 150,
              ),
              const SizedBox(width: 10),
              const TextWidget(
                text: '▸Ab, Core, Arm \n▸Back, Leg\n▸Thigh & Cardio',
                fontSize: 12,
              )
            ],
          ),
        ],
      ),
    );
  }
}
