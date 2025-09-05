import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class CourseCardWidgets extends StatelessWidget {
  final String imagePath;
  final String title;
  final String categoryName;
  final int durationInMinutes;
  final String overview;
  final int lessonCount;
  final Function() onTab;

  const CourseCardWidgets({
    super.key,
    required this.imagePath,
    required this.title,
    required this.categoryName,
    required this.durationInMinutes,
    required this.overview,
    required this.lessonCount,
    required this.onTab,
  });

  String _capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word.isEmpty
        ? ''
        : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  String formatDuration(int totalMinutes) {
    if (totalMinutes < 0) return '0';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else if (minutes > 0) {
      return '${minutes}m';
    }
    return '0';
  }

  @override
  Widget build(BuildContext context) {
    double cardWidth = MediaQuery.of(context).size.width * 0.48;
    if (MediaQuery.of(context).size.width > 600) {
      cardWidth = 240;
    }
    if (cardWidth < 200) cardWidth = 200;

    const double imageHeight = 150;

    return GestureDetector(
      onTap: onTab,
      child: Container(
        width: cardWidth,
        margin: const EdgeInsets.only(right: 16, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column( // Outermost Column: responsible for Card's overall vertical structure
          mainAxisSize: MainAxisSize.min, // Card height wraps its content
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack( // Image and its overlays
              children: [
                CachedNetworkImage(
                  imageUrl: imagePath,
                  height: imageHeight,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: imageHeight,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Image.asset(
                    Assets.images.course1.path,
                    height: imageHeight,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _capitalizeWords(categoryName),
                      style: TextStyle(
                        color: ColorName.darkColor, // Ensure this contrasts
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined,
                            size: 12, color: ColorName.darkColor),
                        const SizedBox(width: 4),
                        TextWidget(
                          text: formatDuration(durationInMinutes),
                          fontSize: 10,
                          weight: FontWeight.w500,
                          color: ColorName.darkColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // This Column now contains title, overview, a Spacer, and lessonCount
            // It is wrapped by Padding for overall content spacing.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  TextWidget(
                    text: _capitalizeWords(title),
                    fontSize: 15,
                    weight: FontWeight.w700,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.black87,
                  ),
                  const SizedBox(height: 4),
                  TextWidget(
                    text: overview,
                    fontSize: 12,
                    weight: FontWeight.w400,
                    color: Colors.grey[700],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // If you want the content above to define its height, and then
                  // lesson count to be at the bottom of THIS Column, use Spacer.
                  // However, for this to reliably push to the "bottom of the card content area",
                  // this inner Column would need to expand, which brings back the error
                  // if the outer Column is MainAxisSize.min.

                  // Let's ensure a minimum space, then the lesson count.
                  // This won't "fix" it to the card's visual bottom if title/overview are short,
                  // but it avoids the layout error.
                  const SizedBox(height: 8), // Minimum space before lesson count

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextWidget(
                      text: '$lessonCount lessons',
                      fontSize: 11,
                      weight: FontWeight.w400,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
