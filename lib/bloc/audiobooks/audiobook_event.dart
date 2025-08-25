import 'package:equatable/equatable.dart';

abstract class AudioBookEvent extends Equatable {
  const AudioBookEvent();

  @override
  List<Object?> get props => [];
}

class LoadAudioBooks extends AudioBookEvent {}

class TogglePlayPause extends AudioBookEvent {
  final String audioBookId;

  const TogglePlayPause(this.audioBookId);

  @override
  List<Object?> get props => [audioBookId];
}

// Private event for internal use only in bloc
class _AudioCompleted extends AudioBookEvent {}
