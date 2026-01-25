import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../bloc/audiobooks/audiobook_bloc.dart';
import '../../bloc/audiobooks/audiobook_event.dart';
import '../../bloc/audiobooks/audiobook_state.dart';
import '../../config/router.dart';
import '../../gen/colors.gen.dart';
import 'audio_books_widget.dart';

class AudioBooksList extends StatelessWidget {
  const AudioBooksList({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.watch<AudioBookBloc>().state is AudioBookInitial) {
      context.read<AudioBookBloc>().add(LoadAudioBooks());
    }

    return BlocBuilder<AudioBookBloc, AudioBookState>(
      builder: (context, state) {
        if (state is AudioBookInitial) {
          return _buildLoadingPlaceholder();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const TextWidget(
                  text: 'Audiobooks',
                  weight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.white,
                ),
                InkWell(
                  onTap: () {
                    context.pushNamed(RouteName.audioBooks);
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextWidget(
                          text: 'See more',
                          fontSize: 12,
                          color: ColorName.primaryColor),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: ColorName.primaryColor,
                        size: 12,
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 100,
              child: _buildAudioListContent(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingPlaceholder() {
    return const SizedBox(
      height: 100 + 25 + 18 + 16,
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildContentError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Text(
          "Error: $message",
          style: const TextStyle(color: Colors.redAccent),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }


  Widget _buildAudioListContent(BuildContext context, AudioBookState state) {
    if (state is AudioBookLoading && state is! AudioBookLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    else if (state is AudioBookError) {
      return _buildContentError(state.message);
    }
    else if (state is AudioBookLoaded) {
      if (state.audioBooks.isEmpty) {
        return const Center(
          child: Text(
            "No audiobooks available",
            style: TextStyle(color: Colors.white70),
          ),
        );
      }
      
      return ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.audioBooks.length,
        itemBuilder: (context, index) {
          final book = state.audioBooks[index];
          final bool isThisBookActive = state.activeAudioId == book.id;
          final bool isThisBookActuallyPlaying = isThisBookActive && state.playbackStatus == PlaybackUiStatus.playing;
          final bool isThisBookBuffering = isThisBookActive && state.playbackStatus == PlaybackUiStatus.loading;
          return AudioBookCardWidget(
            thumbnailUrl: getAudiobookThumbnailUrl + book.thumbnail,
            title: book.title,
            category: book.category.name,
            overview: book.overview,
            slicedAudioUrl: getAudiobookSlicedAudio + book.slicedAudio,

            isPlaying: isThisBookActuallyPlaying,
            isBuffering: isThisBookBuffering,

            onPlayPauseTapped: () {
              if (!isThisBookBuffering) {
                log('Play/pause tapped for ${book.title}, ID: ${book.id}');
                context.read<AudioBookBloc>().add(TogglePlayPause(audioBookId: book.id, audiobook: book, sourceType: AudioSourceType.sliced));
              }
            },
          );
        },
      );
    }
    return const Center(child: Text("Loading audiobooks...", style: TextStyle(color: Colors.white70)));
  }
}
