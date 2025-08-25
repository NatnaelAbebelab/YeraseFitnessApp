import 'package:equatable/equatable.dart';

/// Enum to represent the playback status types.
enum PlaybackStatusType {
  idle,
  buffering,
  playing,
  paused,
  error,
}

/// A generic class representing the playback status of a media item.
///
/// [ItemIdType] is the type used for the identifier of the media item (e.g., String or int).
/// This class encapsulates the state (such as playing, buffering, paused), the related item ID,
/// any error message, and a unique playback request id to track the playback session.
class PlaybackStatus<ItemIdType> extends Equatable {
  final PlaybackStatusType type;
  final ItemIdType? itemId;
  final String? errorMessage;
  final String? playbackRequestId;

  const PlaybackStatus._({
    required this.type,
    this.itemId,
    this.errorMessage,
    this.playbackRequestId,
  });

  /// Idle state: no item is playing or buffering.
  const PlaybackStatus.idle()
      : type = PlaybackStatusType.idle,
        itemId = null,
        errorMessage = null,
        playbackRequestId = null;

  /// Buffering state: media is currently buffering/loading.
  const PlaybackStatus.buffering({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.buffering,
        errorMessage = null;

  /// Playing state: media is currently playing.
  const PlaybackStatus.playing({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.playing,
        errorMessage = null;

  /// Paused state: media playback is paused.
  const PlaybackStatus.paused({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.paused,
        errorMessage = null;

  /// Error state: playback encountered an error.
  const PlaybackStatus.error({
    required this.itemId,
    required this.errorMessage,
    required this.playbackRequestId,
  }) : type = PlaybackStatusType.error;

  /// Creates a copy of this instance with optional new values.
  PlaybackStatus<ItemIdType> copyWith({
    PlaybackStatusType? type,
    ItemIdType? itemId,
    String? errorMessage,
    String? playbackRequestId,
  }) {
    return PlaybackStatus<ItemIdType>._(
      type: type ?? this.type,
      itemId: itemId ?? this.itemId,
      errorMessage: errorMessage ?? this.errorMessage,
      playbackRequestId: playbackRequestId ?? this.playbackRequestId,
    );
  }

  @override
  List<Object?> get props => [type, itemId, errorMessage, playbackRequestId];

  @override
  String toString() {
    return 'PlaybackStatus{type: $type, itemId: $itemId, errorMessage: $errorMessage, playbackRequestId: $playbackRequestId}';
  }
}
