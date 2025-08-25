import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../../bloc/audiobooks/audiobook_bloc.dart';
import '../../bloc/audiobooks/audiobook_event.dart';
import '../../bloc/audiobooks/audiobook_state.dart';

import 'audio_books_widget.dart'; // The AudioBookCardWidget from above

class AudioBooksList extends StatelessWidget {
  const AudioBooksList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioBookBloc, AudioBookState>(
      builder: (context, state) {
        if (state is AudioBookInitial) {
          // Dispatch event to load audiobooks if in initial state
          context.read<AudioBookBloc>().add(LoadAudioBooks());
          // Show a loader while the event is processed
          return _buildLoadingPlaceholder();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            const TextWidget(
              text: 'Audiobooks',
              weight: FontWeight.w700,
              fontSize: 18,
              color: Colors.white,
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 100, // Fixed height for the horizontal list
              child: _buildAudioListContent(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingPlaceholder() {
    return const SizedBox(
      height: 100 + 25 + 18 + 16, // Approximate height of the full section
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildAudioListContent(BuildContext context, AudioBookState state) {
    if (state is AudioBookLoading && state is! AudioBookLoaded) { // Show loader if specifically only loading
      return const Center(child: CircularProgressIndicator());
    } else if (state is AudioBookLoaded) {
      if (state.audioBooks.isEmpty) {
        return const Center(
          child: Text(
            "No audiobooks available",
            style: TextStyle(color: Colors.white70), // Adapts to dark background
          ),
        );
      }

      return ListView.builder( // Changed from ListView.separated for simplicity with padding
        scrollDirection: Axis.horizontal,
        itemCount: state.audioBooks.length,
        //padding: const EdgeInsets.symmetric(horizontal: 16.0), // Padding for the list itself
        itemBuilder: (context, index) {
          final book = state.audioBooks[index];

          final bool isThisBookActuallyPlaying =
              state.currentlyPlayingAudioId == book.id && state.bufferingAudioId != book.id;
          final bool isThisBookBuffering = state.bufferingAudioId == book.id;

          // Make sure your `book` object has these fields:
          // book.id (String)
          // book.thumbnail (String - path segment for URL)
          // book.title (String)
          // book.category.name (String - assuming category is an object with a name)
          // book.overview (String)
          // book.slicedAudio (String - path segment for URL)

          return AudioBookCardWidget(
            // Ensure your base URLs are correct or construct them as needed
            thumbnailUrl: 'https://dev.yerasefitness.com/media/audiobook/thumbnail/${book.thumbnail}',
            title: book.title,
            category: book.category.name, // Adjust if your model structure is different
            overview: book.overview,
            slicedAudioUrl: 'https://dev.yerasefitness.com/media/audiobook/audiobook-sliced-audio/${book.slicedAudio}',
            isPlaying: isThisBookActuallyPlaying,
            isBuffering: isThisBookBuffering,
            onPlayPauseTapped: () {
              if (!isThisBookBuffering) { // Prevent action if item is buffering
                log('Play/pause tapped for ${book.title}, ID: ${book.id}');
                context.read<AudioBookBloc>().add(TogglePlayPause(book.id));
              }
            },
          );
        },
      );
    } else if (state is AudioBookError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "Error: ${state.message}",
            style: const TextStyle(color: Colors.redAccent),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    // Fallback: Could be initial after the first check, or some other unhandled state
    return const Center(child: Text("Loading audiobooks...", style: TextStyle(color: Colors.white70)));
  }
}
