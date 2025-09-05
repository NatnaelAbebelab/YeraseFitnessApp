import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../data/lessons_model.dart';
import 'vimeo_player_placeholder.dart'; // Your Vimeo player

class LessonAccordionItem extends StatelessWidget {
  final Lesson lesson;
  final bool isExpanded; // To control initial expansion or interaction

  const LessonAccordionItem({
    super.key,
    required this.lesson,
    this.isExpanded = false, // Not used directly here if ExpansionTile handles it
  });

  String _formatDuration(int totalMinutes) {
    if (totalMinutes < 0) return 'N/A';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
      color: ColorName.darkColor.withOpacity(0.3), // Slightly transparent card
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lesson.isLocked)
              Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8)
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.lock, color: ColorName.primaryColor, size: 40),
                        const SizedBox(height: 8),
                        TextWidget(text: "This lesson is locked.", color: Colors.white, fontSize: 16),
                      ],
                    ),
                  )
              )
            else
              VimeoPlayerPlaceholder( // NEW - Use the correct class name
                videoUrlOrId: lesson.videoId, // Or lesson.videoUrl
                showOverlayPlayButtonInitially: true, // Or false based on your preference
                // isMiniPlayer: ...
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextWidget(
                    text: lesson.title,
                    color: Colors.white,
                    fontSize: 17,
                    weight: FontWeight.w600,
                  ),
                ),
                TextWidget(
                  text: _formatDuration(lesson.durationInMinutes),
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextWidget(
              text: lesson.description,
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
