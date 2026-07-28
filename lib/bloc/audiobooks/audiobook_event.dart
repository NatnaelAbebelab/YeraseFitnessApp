import 'package:equatable/equatable.dart';
import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:yerase/data/audiobook_model.dart';

abstract class AudioBookEvent extends Equatable {
  const AudioBookEvent();

  @override
  List<Object?> get props => [];
}

class LoadAudioBooks extends AudioBookEvent {
  final bool forceFullRefresh;
  const LoadAudioBooks({this.forceFullRefresh = false});

  @override
  List<Object> get props => [forceFullRefresh];
}

enum AudioSourceType { sliced, full }

class TogglePlayPause extends AudioBookEvent {
  final String audioBookId;
  final AudioBook audiobook;
  final AudioSourceType? sourceType;

  const TogglePlayPause({
    required this.audioBookId,
    required this.audiobook,
    this.sourceType = AudioSourceType.full,
  });

  @override
  List<Object?> get props => [audioBookId, audiobook, sourceType];
}

class SeekAudio extends AudioBookEvent {
  final Duration position;
  const SeekAudio(this.position);
  @override
  List<Object?> get props => [position];
}

class AudioCompleted extends AudioBookEvent {
  const AudioCompleted();
}

class AudioBufferingError extends AudioBookEvent {
  final String audioIdWithError;
  const AudioBufferingError(this.audioIdWithError);
  @override
  List<Object?> get props => [audioIdWithError];
}

class AudioPlaybackStarted extends AudioBookEvent {
  final String audioId;
  final Duration totalDuration;
  const AudioPlaybackStarted(this.audioId, this.totalDuration);
  @override
  List<Object?> get props => [audioId, totalDuration];
}

class InternalPlayerStateChanged extends AudioBookEvent {
  final ap.PlayerState playerState;
  final String? activeAudioId;

  const InternalPlayerStateChanged(this.playerState, {this.activeAudioId});
  @override
  List<Object?> get props => [playerState, activeAudioId];
}

class InternalPositionChanged extends AudioBookEvent {
  final String audioId;
  final Duration position;
  const InternalPositionChanged(this.audioId, this.position);
  @override
  List<Object?> get props => [audioId, position];
}

class InternalPlayerError extends AudioBookEvent {
  final String error;
  final String? audioId;
  const InternalPlayerError(this.error, {this.audioId});
  @override
  List<Object?> get props => [error, audioId];
}

class InternalDurationChanged extends AudioBookEvent {
  final Duration duration;
  const InternalDurationChanged(this.duration);
  @override
  List<Object?> get props => [duration];
}

class StopAudio extends AudioBookEvent {
  const StopAudio();
}

