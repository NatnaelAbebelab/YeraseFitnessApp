import 'package:equatable/equatable.dart';
import '../../data/audiobook_model.dart';
import '../../data/get_me_model.dart';
import '../../data/subscription_models.dart';
import 'audiobook_event.dart';

enum PlaybackUiStatus {
  initial,
  loading,
  playing,
  paused,
  stopped,
  completed,
  error,
}

abstract class AudioBookState extends Equatable {
  const AudioBookState();
  @override
  List<Object?> get props => [];
}

class AudioBookInitial extends AudioBookState {}

class AudioBookLoading extends AudioBookState {}

class AudioBookLoaded extends AudioBookState {
  final List<AudioBook> audioBooks;
  final AudioSourceType? activeAudioSourceType;

  final String? activeAudioId;
  final AudioBook? activeAudiobookObject;

  final PlaybackUiStatus playbackStatus;
  final Duration currentPosition;
  final Duration totalDuration;
  final String? playbackError;
  final List<TimedTextSegment> currentTimedText;
  final int? currentHighlightedSegmentIndex;
  final UserProfile? currentUser;
  final SubscriptionDetail? activeSubscription;
  final bool isLoadingUserData;
  final String? userDataError;


  const AudioBookLoaded({
    required this.audioBooks,
    this.activeAudioId,
    this.activeAudiobookObject,
    this.playbackStatus = PlaybackUiStatus.initial,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    this.playbackError,
    this.activeAudioSourceType,
    this.currentTimedText = const [],
    this.currentHighlightedSegmentIndex,
    this.currentUser,
    this.activeSubscription,
    this.isLoadingUserData = false,
    this.userDataError,
  });

  @override
  List<Object?> get props => [
    audioBooks,
    activeAudioId,
    activeAudiobookObject,
    playbackStatus,
    currentPosition,
    totalDuration,
    playbackError,
    currentTimedText,
    currentHighlightedSegmentIndex,
    activeAudioSourceType,
    currentUser,
    activeSubscription,
    isLoadingUserData,
    userDataError,
  ];

  AudioBookLoaded copyWith({
    List<AudioBook>? audioBooks,
    String? activeAudioId,
    bool clearActiveAudioId = false,
    AudioBook? activeAudiobookObject,
    bool clearActiveAudiobookObject = false,
    PlaybackUiStatus? playbackStatus,
    Duration? currentPosition,
    bool clearCurrentPosition = false,
    Duration? totalDuration,
    bool clearTotalDuration = false,
    String? playbackError,
    bool clearPlaybackError = false,
    List<TimedTextSegment>? currentTimedText,
    bool clearCurrentTimedText = false,
    int? currentHighlightedSegmentIndex,
    bool clearCurrentHighlightedSegmentIndex = false,
    AudioSourceType? activeAudioSourceType,
    bool clearActiveAudioSourceType = false,
    UserProfile? currentUser,
    bool clearCurrentUser = false,
    SubscriptionDetail? activeSubscription,
    bool clearActiveSubscription = false,
    bool? isLoadingUserData,
    String? userDataError,
    bool clearUserDataError = false,
  }) {
    return AudioBookLoaded(
      audioBooks: audioBooks ?? this.audioBooks,
      activeAudioId: clearActiveAudioId ? null : activeAudioId ?? this.activeAudioId,
      activeAudiobookObject: clearActiveAudiobookObject ? null : activeAudiobookObject ?? this.activeAudiobookObject,
      playbackStatus: playbackStatus ?? this.playbackStatus,
      currentPosition: clearCurrentPosition ? Duration.zero : currentPosition ?? this.currentPosition,
      totalDuration: clearTotalDuration ? Duration.zero : totalDuration ?? this.totalDuration,
      playbackError: clearPlaybackError ? null : playbackError ?? this.playbackError,
      currentTimedText: clearCurrentTimedText ? const [] : currentTimedText ?? this.currentTimedText,
      currentHighlightedSegmentIndex: clearCurrentHighlightedSegmentIndex ? null : currentHighlightedSegmentIndex ?? this.currentHighlightedSegmentIndex,
      activeAudioSourceType: clearActiveAudioSourceType ? null : activeAudioSourceType ?? this.activeAudioSourceType,
      currentUser: clearCurrentUser ? null : currentUser ?? this.currentUser,
      activeSubscription: clearActiveSubscription ? null : activeSubscription ?? this.activeSubscription,
      isLoadingUserData: isLoadingUserData ?? this.isLoadingUserData,
      userDataError: clearUserDataError ? null : userDataError ?? this.userDataError,
    );
  }
}

class AudioBookError extends AudioBookState {
  final String message;
  const AudioBookError(this.message);
  @override
  List<Object> get props => [message];
}

