import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:collection/collection.dart';
import '../../repositories/audiobook_repository.dart';
import 'audiobook_event.dart';
import 'audiobook_state.dart';

class AudioBookBloc extends Bloc<AudioBookEvent, AudioBookState> {
  final AudioBookRepository repository;
  final AudioPlayer _audioPlayer = AudioPlayer();

  String? _currentlyPlayingAudioId;

  AudioBookBloc({required this.repository}) : super(AudioBookInitial()) {
    on<LoadAudioBooks>(_onLoadAudioBooks);
    on<TogglePlayPause>(_onTogglePlayPause);
    on<_AudioCompleted>(_onAudioCompleted);
    on<_AudioBufferingError>(_onAudioBufferingError);
    on<_AudioPlaybackStarted>(_onAudioPlaybackStarted);

    _audioPlayer.onPlayerComplete.listen((_) {
      if (state is AudioBookLoaded) { // Only add if relevant
        add(_AudioCompleted());
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (state is AudioBookLoaded) {
        final currentState = state as AudioBookLoaded;
        final bufferingId = currentState.bufferingAudioId;

        if (playerState == PlayerState.playing && bufferingId != null) {
          // Instead of emitting directly, add an event
          add(_AudioPlaybackStarted(bufferingId)); // <--- CHANGE HERE
        } else if ((playerState == PlayerState.stopped || playerState == PlayerState.completed) && bufferingId != null) {
          // This part is okay as it adds an event
          if (currentState.currentlyPlayingAudioId == null) {
            add(_AudioBufferingError(bufferingId));
          }
        }
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (state is AudioBookLoaded) { // Only add if relevant
        add(_AudioCompleted());
      }
    });
  }

  Future<void> _onLoadAudioBooks(
      LoadAudioBooks event, Emitter<AudioBookState> emit) async {
    emit(AudioBookLoading());
    final result = await repository.getAllAudioBooks();

    result.fold(
          (failure) => emit(AudioBookError(failure.reason)),
          (audioBooks) => emit(AudioBookLoaded(
        audioBooks: audioBooks,
        currentlyPlayingAudioId: _currentlyPlayingAudioId,
        bufferingAudioId: null, // Initialize bufferingAudioId
      )),
    );
  }

  Future<void> _onAudioPlaybackStarted(
      _AudioPlaybackStarted event,
      Emitter<AudioBookState> emit,
      ) async {
    if (state is AudioBookLoaded) {
      final currentState = state as AudioBookLoaded;
      // Ensure we only update if the audio that started is the one we were buffering
      if (currentState.bufferingAudioId == event.audioId) {
        emit(currentState.copyWith(
          currentlyPlayingAudioId: event.audioId,
          bufferingAudioId: null,
        ));
      }
    }
  }

  static const baseAudioUrl =
      'https://dev.yerasefitness.com/media/audiobook/audiobook-sliced-audio/';

  Future<void> _onTogglePlayPause(
      TogglePlayPause event,
      Emitter<AudioBookState> emit,
      ) async {
    if (state is! AudioBookLoaded) return;

    final currentState = state as AudioBookLoaded;
    final selectedAudioId = event.audioBookId;

    final audioBook = currentState.audioBooks.firstWhereOrNull(
          (audio) => audio.id == selectedAudioId,
    );

    if (audioBook == null) return;

    final fullAudioUrl = baseAudioUrl + audioBook.slicedAudio;

    try {
      if (_currentlyPlayingAudioId == selectedAudioId) {
        // User tapped pause when this audio is playing currently
        await _audioPlayer.pause();
        _currentlyPlayingAudioId = null;
        emit(currentState.copyWith(
          currentlyPlayingAudioId: null,
          bufferingAudioId: null,
        ));
      } else {
        // Stop currently playing or paused audio (if any)
        if (_audioPlayer.state == PlayerState.playing || _audioPlayer.state == PlayerState.paused) {
          await _audioPlayer.stop();
        }
        _currentlyPlayingAudioId = null;

        // Set buffering state for new audio, currentlyPlayingAudioId null until playing begins
        emit(currentState.copyWith(
          bufferingAudioId: selectedAudioId,
          currentlyPlayingAudioId: null,
        ));

        // Start playing audio, will trigger onPlayerStateChanged to set playing state
        await _audioPlayer.play(UrlSource(fullAudioUrl));

        // Set internal currently playing id when play is triggered.
        _currentlyPlayingAudioId = selectedAudioId;
      }
    } catch (e) {
      log('Error playing audio: $e');
      _currentlyPlayingAudioId = null;
      emit(AudioBookError('Failed to play audio.'));
      emit(currentState.copyWith(
        currentlyPlayingAudioId: null,
        bufferingAudioId: null,
      ));
    }
  }

  Future<void> _onAudioCompleted(
      _AudioCompleted event, Emitter<AudioBookState> emit) async {
    if (state is AudioBookLoaded) {
      final currentState = state as AudioBookLoaded;
      _currentlyPlayingAudioId = null;
      emit(currentState.copyWith(
        currentlyPlayingAudioId: null,
        bufferingAudioId: null, // Ensure buffering is also cleared
      ));
    }
  }

  Future<void> _onAudioBufferingError(
      _AudioBufferingError event, Emitter<AudioBookState> emit) async {
    if (state is AudioBookLoaded) {
      final currentState = state as AudioBookLoaded;
      // Only clear buffering if it was for the audio that had an error
      if (currentState.bufferingAudioId == event.audioIdWithError) {
        emit(currentState.copyWith(bufferingAudioId: null));
        // Optionally, you might want to show a specific error message
        // emit(AudioBookError("Error buffering ${event.audioIdWithError}"));
      }
    }
  }


  @override
  Future<void> close() {
    _audioPlayer.dispose();
    return super.close();
  }
}

// Private internal event for handling audio completion
class _AudioCompleted extends AudioBookEvent {}

// Private internal event for handling buffering errors
class _AudioBufferingError extends AudioBookEvent {
  final String audioIdWithError;
  _AudioBufferingError(this.audioIdWithError);
}
class _AudioPlaybackStarted extends AudioBookEvent {
  final String audioId;
  _AudioPlaybackStarted(this.audioId);
}

