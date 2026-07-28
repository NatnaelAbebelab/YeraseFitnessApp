import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/audiobook_model.dart';
import 'package:yerase/bloc/audiobooks/audiobook_state.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';

String _formatAudioDurationListItem(Duration duration) {
  if (duration <= Duration.zero) return '0:00';
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (duration.inHours > 0) {
    return '${duration.inHours}:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

class AudiobookListItemWidget extends StatelessWidget {
  final AudioBook audiobook;
  final String? imageBaseUrl;
  final bool isActive;
  final PlaybackUiStatus playbackStatus;
  final VoidCallback onPlayPauseTapped;
  final String? buttonText;

  const AudiobookListItemWidget({
    super.key,
    required this.audiobook,
    this.imageBaseUrl,
    required this.isActive,
    required this.playbackStatus,
    required this.onPlayPauseTapped,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPlaying =
        isActive && playbackStatus == PlaybackUiStatus.playing;
    final bool isPaused = isActive && playbackStatus == PlaybackUiStatus.paused;
    final bool isLoading =
        isActive && playbackStatus == PlaybackUiStatus.loading;
    final bool isCompleted =
        isActive && playbackStatus == PlaybackUiStatus.completed;

    IconData iconData;
    Color iconColor = Colors.white70;
    double iconSize = 36;

    if (isLoading) {
      iconData = Icons.hourglass_empty_rounded;
      iconColor = ColorName.primaryColor.withValues(alpha: 0.7);
    } else if (isPlaying) {
      iconData = Icons.pause_circle_filled_rounded;
      iconColor = ColorName.primaryColor;
      iconSize = 40;
    } else if (isPaused || isCompleted) {
      iconData = Icons.play_circle_fill_rounded;
      iconColor = ColorName.primaryColor;
      iconSize = 40;
    } else {
      iconData = Icons.play_circle_outline_rounded;
      iconColor = Colors.grey[400]!;
    }

    final String thumbnailUrl = audiobook.thumbnail.startsWith('http')
        ? audiobook.thumbnail
        : getAudiobookThumbnailUrl + audiobook.thumbnail;

    return Card(
      key: ValueKey(audiobook.id),
      color: isActive
          ? ColorName.darkColor.withValues(alpha: 0.9)
          : ColorName.darkColor.withValues(alpha: 0.7),
      elevation: isActive ? 5 : 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isActive
              ? ColorName.primaryColor.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isLoading ? null : onPlayPauseTapped,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              SizedBox(
                width: 75,
                height: 75,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: CachedNetworkImage(
                    imageUrl: thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: Colors.grey[850]),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[800],
                      child: const Icon(Icons.music_note_rounded,
                          color: Colors.white30, size: 40),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      text: capitalizeWords(audiobook.title),
                      color: Colors.white,
                      weight: FontWeight.w600,
                      fontSize: 17,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        color: ColorName.primaryColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: TextWidget(
                        text: capitalizeWords(audiobook.category.name),
                        color: ColorName.darkColor,
                        fontSize: 12,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextWidget(
                      text:
                          'Duration: ${_formatAudioDurationListItem(Duration(seconds: audiobook.duration))}',
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12.5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (isLoading)
                Container(
                  padding: const EdgeInsets.all(8),
                  width: iconSize + 4,
                  height: iconSize + 4,
                  child: const CircularProgressIndicator(
                      strokeWidth: 2.5, color: ColorName.primaryColor),
                )
              else
                IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(iconData, color: iconColor, size: iconSize),
                  onPressed: onPlayPauseTapped,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
