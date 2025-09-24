part of 'playlist_bloc.dart';

abstract class PlaylistState extends Equatable {
  const PlaylistState();

  @override
  List<Object?> get props => [];
}

class PlaylistInitial extends PlaylistState {}

class PlaylistLoading extends PlaylistState {
  final String loadingMessage;
  const PlaylistLoading({this.loadingMessage = 'Loading...'});

  @override
  List<Object?> get props => [loadingMessage];
}

class UserPlaylistsLoaded extends PlaylistState {
  final List<Playlist> playlists;
  final bool hasReachedMax;
  final int currentPageSize;
  final bool isLoadingMore;

  const UserPlaylistsLoaded({
    required this.playlists,
    required this.hasReachedMax,
    required this.currentPageSize,
    this.isLoadingMore = false,
  });

  UserPlaylistsLoaded copyWith({
    List<Playlist>? playlists,
    bool? hasReachedMax,
    int? currentPageSize,
    bool? isLoadingMore,
  }) {
    return UserPlaylistsLoaded(
      playlists: playlists ?? this.playlists,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPageSize: currentPageSize ?? this.currentPageSize,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [playlists, hasReachedMax, currentPageSize, isLoadingMore];
}

class PlaylistOperationSuccess extends PlaylistState {
  final Playlist playlist;
  final String successMessage;
  const PlaylistOperationSuccess(this.playlist, {required this.successMessage});

  @override
  List<Object?> get props => [playlist, successMessage];
}

class PlaylistDeletionSuccess extends PlaylistState {
  final String playlistId;
  final String successMessage;
  const PlaylistDeletionSuccess({required this.playlistId, required this.successMessage});

  @override
  List<Object?> get props => [playlistId, successMessage];
}

class PlaylistFailure extends PlaylistState {
  final String reason;
  const PlaylistFailure(this.reason);

  @override
  List<Object?> get props => [reason];
}