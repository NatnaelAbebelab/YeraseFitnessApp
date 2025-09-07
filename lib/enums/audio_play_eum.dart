import 'package:equatable/equatable.dart';

enum PlaybackStatusType {
  idle,
  buffering,
  playing,
  paused,
  error,
}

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

  const PlaybackStatus.idle()
      : type = PlaybackStatusType.idle,
        itemId = null,
        errorMessage = null,
        playbackRequestId = null;

  const PlaybackStatus.buffering({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.buffering,
        errorMessage = null;

  const PlaybackStatus.playing({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.playing,
        errorMessage = null;

  const PlaybackStatus.paused({
    required this.itemId,
    required this.playbackRequestId,
  })  : type = PlaybackStatusType.paused,
        errorMessage = null;

  const PlaybackStatus.error({
    required this.itemId,
    required this.errorMessage,
    required this.playbackRequestId,
  }) : type = PlaybackStatusType.error;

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
