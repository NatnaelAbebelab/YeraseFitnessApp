import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';

class AudioBookCardWidget extends StatelessWidget {
  final String thumbnailUrl;
  final String title;
  final String category;
  final String overview;
  final String slicedAudioUrl;
  final bool isPlaying;
  final bool isBuffering;
  final VoidCallback onPlayPauseTapped;

  const AudioBookCardWidget({
    super.key,
    required this.thumbnailUrl,
    required this.title,
    required this.category,
    required this.overview,
    required this.slicedAudioUrl,
    required this.isPlaying,
    required this.isBuffering,
    required this.onPlayPauseTapped,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = ColorName.primaryColor;

    const cardHeight = 100.0;

    return Container(
      width: 280,
      height: cardHeight,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: cardHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    child: Image.network(
                      thumbnailUrl,
                      width: 100,
                      height: cardHeight,
                      fit: BoxFit.cover,
                      loadingBuilder: (BuildContext context, Widget child,
                          ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: 100,
                          height: cardHeight,
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (BuildContext context, Object error,
                          StackTrace? stackTrace) {
                        return Container(
                          width: 100,
                          height: cardHeight,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.audiotrack_outlined,
                            size: 40,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: isBuffering ? null : onPlayPauseTapped,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: primaryColor.withValues(alpha: 0.85),
                    child: isBuffering
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: ColorName.darkColor,
                            size: 28,
                          ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      capitalizeWords(category),
                      style: TextStyle(
                        color: ColorName.darkColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    capitalizeWords(title),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    overview.capitalizeFirstLetter(),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[700],
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
