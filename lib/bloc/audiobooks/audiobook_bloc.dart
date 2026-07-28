import 'dart:async';
import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:collection/collection.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../../repositories/audiobook_repository.dart';
import 'audiobook_event.dart';
import 'audiobook_state.dart';

class AudioBookBloc extends Bloc<AudioBookEvent, AudioBookState> {
  final AudioBookRepository repository;
  final ap.AudioPlayer _audioPlayer;

  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _completeSubscription;
  StreamSubscription? _playerErrorLogSubscription;

  String? _currentlyPlayingAudiobookId;
  AudioSourceType? _currentlyPlayingSourceType;

  AudioBookBloc({required this.repository})
      : _audioPlayer = ap.AudioPlayer(
            playerId:
                "yerase_audiobook_player_${DateTime.now().millisecondsSinceEpoch}"),
        super(AudioBookInitial()) {
    _audioPlayer.setReleaseMode(ap.ReleaseMode.stop);

    on<LoadAudioBooks>(_onLoadAudioBooks);
    on<TogglePlayPause>(_onTogglePlayPause);
    on<SeekAudio>(_onSeekAudio);
    on<StopAudio>(_onStopAudio);
    on<AudioCompleted>(_onAudioCompleted);
    on<InternalPlayerStateChanged>(_onInternalPlayerStateChanged);
    on<InternalPositionChanged>(_onInternalPositionChanged);
    on<InternalPlayerError>(_onInternalPlayerError);
    on<InternalDurationChanged>(_onInternalDurationChanged);

    _playerStateSubscription =
        _audioPlayer.onPlayerStateChanged.listen((playerState) {
      add(InternalPlayerStateChanged(playerState,
          activeAudioId: _currentlyPlayingAudiobookId));
    });

    _durationSubscription = _audioPlayer.onDurationChanged.listen((duration) {
      log("[AudioBookBloc] onDurationChanged: Received duration = $duration for player's current source. BLoC believes active is ID: $_currentlyPlayingAudiobookId, Type: $_currentlyPlayingSourceType",
          name: "AudioBookBloc");
      add(InternalDurationChanged(duration));
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      if (state is AudioBookLoaded) {
        final s = state as AudioBookLoaded;
        if (s.activeAudioId == _currentlyPlayingAudiobookId &&
            s.activeAudioSourceType == _currentlyPlayingSourceType &&
            s.playbackStatus == PlaybackUiStatus.playing) {
          add(InternalPositionChanged(s.activeAudioId!, position));
        }
      }
    });

    _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (state is AudioBookLoaded) {
        final s = state as AudioBookLoaded;
        if (s.activeAudioId == _currentlyPlayingAudiobookId &&
            s.activeAudioSourceType == _currentlyPlayingSourceType) {
          add(const AudioCompleted());
        }
      }
    });

    _playerErrorLogSubscription = _audioPlayer.onLog.listen((logMessage) {
      if (logMessage.toLowerCase().contains("error") ||
          logMessage.toLowerCase().contains("exception")) {
        log("AudioPlayer Error Log: $logMessage", name: "AudioBookBloc");
        if (state is AudioBookLoaded) {
          final s = state as AudioBookLoaded;
          if (s.activeAudioId == _currentlyPlayingAudiobookId &&
              (s.playbackStatus == PlaybackUiStatus.loading ||
                  s.playbackStatus == PlaybackUiStatus.playing)) {
            add(InternalPlayerError("Playback error logged. Please try again.",
                audioId: s.activeAudioId));
          }
        }
      }
    });
  }

  Future<void> _onLoadAudioBooks(
      LoadAudioBooks event, Emitter<AudioBookState> emit) async {
    log("[AudioBookBloc] _onLoadAudioBooks triggered. ForceFullRefresh: ${event.forceFullRefresh}",
        name: "AudioBookBloc");
    AudioBookLoaded? previousLoadedState;
    bool hasExistingData = false;

    if (state is AudioBookLoaded) {
      previousLoadedState = state as AudioBookLoaded;
      hasExistingData = previousLoadedState.audioBooks.isNotEmpty;
    }
    if (event.forceFullRefresh ||
        !hasExistingData ||
        state is AudioBookInitial) {
      if (!emit.isDone) {
        log("[AudioBookBloc] Emitting AudioBookLoading(). ForceRefresh: ${event.forceFullRefresh}, HasExisting: $hasExistingData, IsInitial: ${state is AudioBookInitial}",
            name: "AudioBookBloc");
        emit(AudioBookLoading());
      } else {
        log("[AudioBookBloc] Emitter already done before emitting AudioBookLoading.",
            name: "AudioBookBloc");
        return;
      }
    } else if (hasExistingData &&
        previousLoadedState != null &&
        !event.forceFullRefresh) {
      log("[AudioBookBloc] Data exists and not forcing refresh. Re-emitting previous loaded state.",
          name: "AudioBookBloc");
      if (!emit.isDone) emit(previousLoadedState);
    }

    final result = await repository.getAllAudioBooks();

    if (emit.isDone) {
      log("[AudioBookBloc] Emitter became done after repository.getAllAudioBooks(). Cannot proceed.",
          name: "AudioBookBloc");
      return;
    }

    result.fold(
      (failure) {
        log("[AudioBookBloc] Error loading audiobooks: ${failure.reason}",
            name: "AudioBookBloc");
        if (!emit.isDone) {
          emit(AudioBookError(failure.reason));
        } else {
          log("[AudioBookBloc] Emitter was done. Could not emit AudioBookError.",
              name: "AudioBookBloc");
        }
      },
      (audioBooks) async {
        log("[AudioBookBloc] Audiobooks list fetched. Count: ${audioBooks.length}",
            name: "AudioBookBloc");

        if (emit.isDone) {
          log("[AudioBookBloc] Emitter became done just before processing fetched audiobooks within fold. Cannot emit new state.",
              name: "AudioBookBloc");
          return;
        }

        AudioBookLoaded resultingState;

        if (previousLoadedState != null) {
          final currentlyPlayingIdBeforeStop = _currentlyPlayingAudiobookId;
          final currentlyPlayingTypeBeforeStop = _currentlyPlayingSourceType;

          final stillActiveBook = audioBooks.firstWhereOrNull(
              (b) => b.id == previousLoadedState?.activeAudioId);

          bool resetActiveAudio = false;

          if (stillActiveBook == null ||
              (currentlyPlayingTypeBeforeStop == AudioSourceType.full &&
                  (stillActiveBook.audio.isEmpty)) ||
              (currentlyPlayingTypeBeforeStop == AudioSourceType.sliced &&
                  (stillActiveBook.slicedAudio.isEmpty))) {
            resetActiveAudio = true;

            if (currentlyPlayingIdBeforeStop != null &&
                currentlyPlayingIdBeforeStop ==
                    previousLoadedState.activeAudioId) {
              log("[AudioBookBloc] Active audiobook (ID: $currentlyPlayingIdBeforeStop) removed or its source became unavailable after refresh. Stopping player.",
                  name: "AudioBookBloc");
              await _audioPlayer.stop();
              _currentlyPlayingAudiobookId = null;
              _currentlyPlayingSourceType = null;
              log("[AudioBookBloc] Player stopped. _currentlyPlayingAudiobookId is now null.",
                  name: "AudioBookBloc");

              if (emit.isDone) {
                log("[AudioBookBloc] WARNING: Emitter became done AFTER _audioPlayer.stop() but before final state construction. State might not reflect UI if a new event came in.",
                    name: "AudioBookBloc");
              }
            }
          }

          if (resetActiveAudio) {
            log("[AudioBookBloc] Resetting active audio due to unavailability or removal (Path 1).",
                name: "AudioBookBloc");
            resultingState = previousLoadedState.copyWith(
              audioBooks: audioBooks,
              activeAudioId: null,
              clearActiveAudioId: true,
              activeAudiobookObject: null,
              clearActiveAudiobookObject: true,
              playbackStatus: PlaybackUiStatus.initial,
              currentPosition: Duration.zero,
              clearCurrentPosition: true,
              totalDuration: Duration.zero,
              clearTotalDuration: true,
              currentTimedText: const [],
              clearCurrentTimedText: true,
              currentHighlightedSegmentIndex: null,
              clearCurrentHighlightedSegmentIndex: true,
              activeAudioSourceType: null,
              clearActiveAudioSourceType: true,
              playbackError: null,
              clearPlaybackError: true,
            );
          } else if (stillActiveBook != null) {
            log("[AudioBookBloc] Active audio (ID: ${stillActiveBook.id}) still available. Updating list and object.",
                name: "AudioBookBloc");
            resultingState = previousLoadedState.copyWith(
                audioBooks: audioBooks, activeAudiobookObject: stillActiveBook);
          } else {
            log("[AudioBookBloc] Previously active book (ID: ${previousLoadedState.activeAudioId}, but not playing) is no longer available. Resetting active fields (Path 2).",
                name: "AudioBookBloc");
            resultingState = previousLoadedState.copyWith(
              audioBooks: audioBooks,
              activeAudioId: null,
              clearActiveAudioId: true,
              activeAudiobookObject: null,
              clearActiveAudiobookObject: true,
              playbackStatus: PlaybackUiStatus.initial,
              currentPosition: Duration.zero,
              clearCurrentPosition: true,
              totalDuration: Duration.zero,
              clearTotalDuration: true,
              currentTimedText: const [],
              clearCurrentTimedText: true,
              currentHighlightedSegmentIndex: null,
              clearCurrentHighlightedSegmentIndex: true,
              activeAudioSourceType: null,
              clearActiveAudioSourceType: true,
              playbackError: null,
              clearPlaybackError: true,
            );
          }
        } else {
          log("[AudioBookBloc] No previous loaded state. Creating new AudioBookLoaded.",
              name: "AudioBookBloc");
          resultingState = AudioBookLoaded(audioBooks: audioBooks);
        }

        if (!emit.isDone) {
          log("[AudioBookBloc] Emitting final AudioBookLoaded state. ActiveID: ${resultingState.activeAudioId}, NumBooks: ${resultingState.audioBooks.length}",
              name: "AudioBookBloc");
          emit(resultingState);
        } else {
          log("[AudioBookBloc] Emitter was already done before final emit attempt in success callback. State NOT emitted.",
              name: "AudioBookBloc");
        }
      },
    );
  }

  Future<void> _onTogglePlayPause(
      TogglePlayPause event, Emitter<AudioBookState> emit) async {
    log("--- _onTogglePlayPause START (BLoC) ---", name: "AudioBookBloc");
    if (state is! AudioBookLoaded) {
      log("_onTogglePlayPause: State is not AudioBookLoaded, returning.",
          name: "AudioBookBloc");
      return;
    }
    final currentState = state as AudioBookLoaded;
    final selectedAudiobook = event.audiobook;
    final selectedAudiobookId = event.audioBookId;

    AudioSourceType typeToPlay = event.sourceType ?? AudioSourceType.full;

    log("[AudioBookBloc] TogglePlayPause for ID: $selectedAudiobookId, EventSourceType: ${event.sourceType}, Determined typeToPlay: $typeToPlay",
        name: "AudioBookBloc");

    String audioUrlToPlay;
    String baseForNonHttp;

    if (typeToPlay == AudioSourceType.sliced) {
      if (selectedAudiobook.slicedAudio.isEmpty) {
        log("_onTogglePlayPause: ERROR - Sliced audio URL is empty for $selectedAudiobookId.",
            name: "AudioBookBloc");
        emit(currentState.copyWith(
            activeAudioId: selectedAudiobookId,
            activeAudiobookObject: selectedAudiobook,
            activeAudioSourceType: typeToPlay,
            playbackStatus: PlaybackUiStatus.error,
            playbackError: "Preview audio not available."));
        return;
      }
      audioUrlToPlay = selectedAudiobook.slicedAudio;
      baseForNonHttp = getAudiobookSlicedAudio;
    } else {
      if (selectedAudiobook.audio.isEmpty) {
        log("_onTogglePlayPause: ERROR - Full audio URL is empty for $selectedAudiobookId.",
            name: "AudioBookBloc");
        emit(currentState.copyWith(
            activeAudioId: selectedAudiobookId,
            activeAudiobookObject: selectedAudiobook,
            activeAudioSourceType: typeToPlay,
            playbackStatus: PlaybackUiStatus.error,
            playbackError: "Full audio not available."));
        return;
      }
      audioUrlToPlay = selectedAudiobook.audio;
      baseForNonHttp = getAudiobookFullAudio;
    }

    final String playbackUrl = audioUrlToPlay.startsWith('http')
        ? audioUrlToPlay
        : '$baseForNonHttp$audioUrlToPlay';

    log("[AudioBookBloc] Player Current State: ${_audioPlayer.state}. BLoC state: activeID=${currentState.activeAudioId}, status=${currentState.playbackStatus}, type=${currentState.activeAudioSourceType}",
        name: "AudioBookBloc");

    if (currentState.activeAudioId == selectedAudiobookId &&
        currentState.activeAudioSourceType == typeToPlay) {
      log("[AudioBookBloc] Toggling existing track. Player state: ${_audioPlayer.state}",
          name: "AudioBookBloc");
      if (_audioPlayer.state == ap.PlayerState.playing) {
        await _audioPlayer.pause();
      } else if (_audioPlayer.state == ap.PlayerState.paused) {
        await _audioPlayer.resume();
      } else if (_audioPlayer.state == ap.PlayerState.completed ||
          currentState.playbackStatus == PlaybackUiStatus.completed) {
        log("[AudioBookBloc] Replaying completed track: $selectedAudiobookId",
            name: "AudioBookBloc");
        emit(currentState.copyWith(
          playbackStatus: PlaybackUiStatus.loading,
          currentPosition: Duration.zero,
          clearCurrentPosition: true,
          playbackError: null,
          clearPlaybackError: true,
        ));
        try {
          _currentlyPlayingAudiobookId = selectedAudiobookId;
          _currentlyPlayingSourceType = typeToPlay;
          await _audioPlayer.play(ap.UrlSource(playbackUrl),
              position: Duration.zero);
          log("[AudioBookBloc] Replay initiated for $playbackUrl",
              name: "AudioBookBloc");
        } catch (e, s) {
          log("[AudioBookBloc] Error replaying audio: $e\n$s",
              name: "AudioBookBloc", error: e, stackTrace: s);
          emit(currentState.copyWith(
              playbackStatus: PlaybackUiStatus.error,
              playbackError: "Error replaying audio."));
          _currentlyPlayingAudiobookId = null;
          _currentlyPlayingSourceType = null;
        }
      } else {
        log("[AudioBookBloc] Player was stopped/initial for current track. Starting playback for $selectedAudiobookId",
            name: "AudioBookBloc");
        emit(currentState.copyWith(
            playbackStatus: PlaybackUiStatus.loading,
            currentPosition: Duration.zero,
            clearCurrentPosition: true,
            totalDuration: Duration.zero,
            clearTotalDuration: true,
            playbackError: null,
            clearPlaybackError: true,
            activeAudioId: selectedAudiobookId,
            activeAudiobookObject: selectedAudiobook,
            activeAudioSourceType: typeToPlay));
        try {
          _currentlyPlayingAudiobookId = selectedAudiobookId;
          _currentlyPlayingSourceType = typeToPlay;
          await _audioPlayer.play(ap.UrlSource(playbackUrl));
          log("[AudioBookBloc] Play (from stopped/initial) initiated for $playbackUrl",
              name: "AudioBookBloc");
        } catch (e, s) {
          log("[AudioBookBloc] Error playing audio (from stopped/initial): $e\n$s",
              name: "AudioBookBloc", error: e, stackTrace: s);
          emit(currentState.copyWith(
              playbackStatus: PlaybackUiStatus.error,
              playbackError: "Error starting audio."));
          _currentlyPlayingAudiobookId = null;
          _currentlyPlayingSourceType = null;
        }
      }
    } else {
      log("[AudioBookBloc] Starting new track or different source type: $selectedAudiobookId, Type: $typeToPlay",
          name: "AudioBookBloc");
      await _audioPlayer.stop();

      emit(currentState.copyWith(
        activeAudioId: selectedAudiobookId,
        activeAudiobookObject: selectedAudiobook,
        activeAudioSourceType: typeToPlay,
        playbackStatus: PlaybackUiStatus.loading,
        currentPosition: Duration.zero,
        clearCurrentPosition: true,
        totalDuration: Duration.zero,
        clearTotalDuration: true,
        currentTimedText: const [],
        clearCurrentTimedText: true,
        currentHighlightedSegmentIndex: null,
        clearCurrentHighlightedSegmentIndex: true,
        playbackError: null,
        clearPlaybackError: true,
      ));

      try {
        _currentlyPlayingAudiobookId = selectedAudiobookId;
        _currentlyPlayingSourceType = typeToPlay;
        await _audioPlayer.play(ap.UrlSource(playbackUrl));
        log("[AudioBookBloc] Play (new track/source) initiated for $playbackUrl",
            name: "AudioBookBloc");
      } catch (e, s) {
        log("[AudioBookBloc] Error playing new audio: $e\n$s",
            name: "AudioBookBloc", error: e, stackTrace: s);
        emit((state as AudioBookLoaded).copyWith(
            playbackStatus: PlaybackUiStatus.error,
            playbackError: "Could not start audio playback."));
        _currentlyPlayingAudiobookId = null;
        _currentlyPlayingSourceType = null;
      }
    }
    log("--- _onTogglePlayPause END (BLoC) ---", name: "AudioBookBloc");
  }

  Future<void> _onSeekAudio(
      SeekAudio event, Emitter<AudioBookState> emit) async {
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      if (s.activeAudioId != null &&
          (s.playbackStatus == PlaybackUiStatus.playing ||
              s.playbackStatus == PlaybackUiStatus.paused ||
              s.playbackStatus == PlaybackUiStatus.completed)) {
        log("[AudioBookBloc] Seeking to ${event.position}. Current totalDuration: ${s.totalDuration}",
            name: "AudioBookBloc");
        final seekPosition =
            event.position.inMilliseconds < s.totalDuration.inMilliseconds
                ? event.position
                : s.totalDuration - const Duration(milliseconds: 100);
        await _audioPlayer
            .seek(seekPosition.isNegative ? Duration.zero : seekPosition);
        emit(s.copyWith(
            currentPosition:
                seekPosition.isNegative ? Duration.zero : seekPosition));
      }
    }
  }

  Future<void> _onStopAudio(
      StopAudio event, Emitter<AudioBookState> emit) async {
    log("[AudioBookBloc] StopAudio event received. Player state: ${_audioPlayer.state}",
        name: "AudioBookBloc");
    await _audioPlayer.stop();
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      if (s.activeAudioId != null ||
          s.playbackStatus != PlaybackUiStatus.initial) {
        emit(s.copyWith(
          playbackStatus: PlaybackUiStatus.stopped,
        ));
      }
    }
    _currentlyPlayingAudiobookId = null;
    _currentlyPlayingSourceType = null;
  }

  void _onAudioCompleted(AudioCompleted event, Emitter<AudioBookState> emit) {
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      log("[AudioBookBloc] AudioCompleted event for ID: ${s.activeAudioId}. Current total: ${s.totalDuration}",
          name: "AudioBookBloc");
      emit(s.copyWith(
        playbackStatus: PlaybackUiStatus.completed,
        currentPosition: s.totalDuration,
      ));
    }
  }

  void _onInternalPlayerStateChanged(
      InternalPlayerStateChanged event, Emitter<AudioBookState> emit) {
    if (state is! AudioBookLoaded) return;
    final s = state as AudioBookLoaded;

    if (event.activeAudioId != s.activeAudioId || event.activeAudioId == null) {
      log("[AudioBookBloc] InternalPlayerStateChanged: Discarding event for ${event.activeAudioId} as BLoC active is ${s.activeAudioId}. Player state: ${event.playerState}",
          name: "AudioBookBloc");
      return;
    }
    log("[AudioBookBloc] InternalPlayerStateChanged for ID: ${event.activeAudioId}. Player raw state: ${event.playerState}. BLoC current status: ${s.playbackStatus}",
        name: "AudioBookBloc");

    PlaybackUiStatus newStatus = s.playbackStatus;
    switch (event.playerState) {
      case ap.PlayerState.playing:
        newStatus = PlaybackUiStatus.playing;
        break;
      case ap.PlayerState.paused:
        newStatus = PlaybackUiStatus.paused;
        break;
      case ap.PlayerState.stopped:
        if (s.playbackStatus != PlaybackUiStatus.error &&
            s.playbackStatus != PlaybackUiStatus.stopped) {
          newStatus = PlaybackUiStatus.stopped;
        }
        break;
      case ap.PlayerState.completed:
        return;
      default:
        log("[AudioBookBloc] Unhandled player state: ${event.playerState}",
            name: "AudioBookBloc");
        break;
    }

    if (s.playbackStatus != newStatus) {
      log("[AudioBookBloc] Emitting new PlaybackUiStatus: $newStatus (was ${s.playbackStatus}) for ID: ${s.activeAudioId}",
          name: "AudioBookBloc");
      emit(s.copyWith(
          playbackStatus: newStatus,
          playbackError: null,
          clearPlaybackError: newStatus != PlaybackUiStatus.error));
    }
  }

  void _onInternalPositionChanged(
      InternalPositionChanged event, Emitter<AudioBookState> emit) {
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      if (s.activeAudioId == event.audioId &&
          s.playbackStatus == PlaybackUiStatus.playing) {
        int? newHighlightedIndex = s.currentHighlightedSegmentIndex;
        if (s.currentTimedText.isNotEmpty) {
          newHighlightedIndex = s.currentTimedText.lastIndexWhere((segment) =>
              event.position.inMilliseconds >=
                  segment.startTime.inMilliseconds &&
              event.position.inMilliseconds < segment.endTime.inMilliseconds);
          if (newHighlightedIndex == -1) newHighlightedIndex = null;
        }

        emit(s.copyWith(
            currentPosition: event.position,
            currentHighlightedSegmentIndex: newHighlightedIndex,
            clearCurrentHighlightedSegmentIndex: newHighlightedIndex == null &&
                s.currentHighlightedSegmentIndex != null));
      }
    }
  }

  void _onInternalPlayerError(
      InternalPlayerError event, Emitter<AudioBookState> emit) {
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      if (s.activeAudioId == event.audioId ||
          event.audioId == _currentlyPlayingAudiobookId) {
        log("[AudioBookBloc] InternalPlayerError: ${event.error} for ID: ${s.activeAudioId}",
            name: "AudioBookBloc", error: event.error);
        emit(s.copyWith(
            playbackStatus: PlaybackUiStatus.error,
            playbackError: event.error,
            currentPosition: (s.playbackStatus == PlaybackUiStatus.loading)
                ? Duration.zero
                : s.currentPosition,
            clearCurrentPosition:
                (s.playbackStatus == PlaybackUiStatus.loading)));
      } else {
        log("[AudioBookBloc] InternalPlayerError: Discarding error for ${event.audioId} as BLoC active is ${s.activeAudioId}",
            name: "AudioBookBloc");
      }
    }
  }

  void _onInternalDurationChanged(
      InternalDurationChanged event, Emitter<AudioBookState> emit) {
    if (state is AudioBookLoaded) {
      final s = state as AudioBookLoaded;
      if (s.activeAudioId == _currentlyPlayingAudiobookId &&
          s.activeAudioSourceType == _currentlyPlayingSourceType &&
          event.duration > Duration.zero) {
        if (s.totalDuration != event.duration) {
          log("[AudioBookBloc] onDurationChanged: EMITTING new totalDuration = ${event.duration} for activeAudioId: ${s.activeAudioId}",
              name: "AudioBookBloc");
          emit(s.copyWith(totalDuration: event.duration));
        } else {
          log("[AudioBookBloc] onDurationChanged: Duration ${event.duration} is same as current state's totalDuration. No emit.",
              name: "AudioBookBloc");
        }
      }
    }
  }

  @override
  Future<void> close() {
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _completeSubscription?.cancel();
    _playerErrorLogSubscription?.cancel();
    _audioPlayer.dispose();
    log("[AudioBookBloc] BLoC closed and player disposed.",
        name: "AudioBookBloc");
    return super.close();
  }
}
