import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class CourseCardWidget extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;
  final int duration;
  final bool isCourse;
  final Function() onTab;

  const CourseCardWidget({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.duration,
    required this.onTab,
    this.isCourse = false,
  });

  String formatDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final seconds = 0; // Or set to any value if available

    // '${hours}h ${minutes}m ${seconds}s'
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTab,
      child: Container(
        width: 190,
        padding: const EdgeInsets.only(bottom: 10),
        margin: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: isCourse ? ColorName.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.antiAlias,
              children: [
                CachedNetworkImage(
                  imageUrl: imagePath,
                  height: 200,
                  width: 190,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Image.asset(
                    Assets.images.course1.path,
                    height: 200,
                    width: 190,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Container(
                    width: 80,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: isCourse ? Colors.white : ColorName.primaryColor,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        TextWidget(
                          text: '${formatDuration(duration)}',
                          fontSize: 11,
                          weight: FontWeight.w400,
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWidget(
                    text: title,
                    fontSize: 14,
                    weight: isCourse ? FontWeight.w700 : FontWeight.w600,
                  ),
                  TextWidget(
                    text: description,
                    fontSize: isCourse ? 12 : 10,
                    weight: isCourse ? FontWeight.w400 : FontWeight.w300,
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
