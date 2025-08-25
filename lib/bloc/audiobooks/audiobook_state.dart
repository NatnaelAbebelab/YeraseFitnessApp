// audiobook_state.dart

import 'package:equatable/equatable.dart';

import '../../data/audiobook_model.dart';

abstract class AudioBookState extends Equatable {
  const AudioBookState();

  @override
  List<Object?> get props => [];
}

class AudioBookInitial extends AudioBookState {}

class AudioBookLoading extends AudioBookState {} // This is for the initial list loading

class AudioBookLoaded extends AudioBookState {
  final List<AudioBook> audioBooks;
  final String? currentlyPlayingAudioId;
  final String? bufferingAudioId; // <-- Add this

  const AudioBookLoaded({
    required this.audioBooks,
    this.currentlyPlayingAudioId,
    this.bufferingAudioId, // <-- Add this
  });

  @override
  List<Object?> get props => [audioBooks, currentlyPlayingAudioId, bufferingAudioId];

  AudioBookLoaded copyWith({
    List<AudioBook>? audioBooks,
    String? currentlyPlayingAudioId,
    String? bufferingAudioId, // Use nullable for clearing
  }) {
    return AudioBookLoaded(
      audioBooks: audioBooks ?? this.audioBooks,
      currentlyPlayingAudioId: currentlyPlayingAudioId, // Allow null to be passed
      bufferingAudioId: bufferingAudioId, // Allow null to be passed
    );
  }
}

class AudioBookError extends AudioBookState {
  final String message;

  const AudioBookError(this.message);

  @override
  List<Object> get props => [message];
}
