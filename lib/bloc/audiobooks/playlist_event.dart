part of 'playlist_bloc.dart';

abstract class PlaylistEvent extends Equatable {
  const PlaylistEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserPlaylists extends PlaylistEvent {
  final bool isInitialLoad;
  final bool isRefresh;
  const LoadUserPlaylists({this.isInitialLoad = true, this.isRefresh = false});

  @override
  List<Object?> get props => [isInitialLoad];
}

class LoadMoreUserPlaylists extends PlaylistEvent {
  const LoadMoreUserPlaylists();
}

class LoadPlaylistDetails extends PlaylistEvent {
  final String playlistId;
  const LoadPlaylistDetails(this.playlistId);

  @override
  List<Object?> get props => [playlistId];
}

class CreateNewPlaylist extends PlaylistEvent {
  final String name;
  final List<String> audioIds;
  const CreateNewPlaylist({required this.name, this.audioIds = const []});

  @override
  List<Object?> get props => [name, audioIds];
}

class AddAudioToExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  final String audioIdToAdd;
  final String currentPlaylistName;
  final List<String> currentAudioIdsInPlaylist;

  const AddAudioToExistingPlaylist({
    required this.playlistId,
    required this.audioIdToAdd,
    required this.currentPlaylistName,
    required this.currentAudioIdsInPlaylist,
  });

  @override
  List<Object?> get props => [playlistId, audioIdToAdd, currentPlaylistName, currentAudioIdsInPlaylist];
}

class RemoveAudioFromExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  final String audioIdToRemove;
  const RemoveAudioFromExistingPlaylist({
    required this.playlistId,
    required this.audioIdToRemove,
  });

  @override
  List<Object?> get props => [playlistId, audioIdToRemove];
}

class DeleteExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  const DeleteExistingPlaylist(this.playlistId);

  @override
  List<Object?> get props => [playlistId];
}

