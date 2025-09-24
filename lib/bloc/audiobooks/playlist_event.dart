// lib/bloc/playlist/playlist_event.dart
part of 'playlist_bloc.dart'; // Assuming playlist_bloc.dart is in the same folder

abstract class PlaylistEvent extends Equatable {
  const PlaylistEvent();

  @override
  List<Object?> get props => [];
}

// Event to load the initial list of playlists or refresh it
class LoadUserPlaylists extends PlaylistEvent {
  final bool isInitialLoad; // To distinguish first load from user-triggered refresh
  final bool isRefresh; // Add this parameter
  const LoadUserPlaylists({this.isInitialLoad = true, this.isRefresh = false});

  @override
  List<Object?> get props => [isInitialLoad];
}

// Event to load more playlists (increase page_size)
class LoadMoreUserPlaylists extends PlaylistEvent {
  const LoadMoreUserPlaylists();
}

// Event to get details for a single playlist
class LoadPlaylistDetails extends PlaylistEvent {
  final String playlistId;
  const LoadPlaylistDetails(this.playlistId);

  @override
  List<Object?> get props => [playlistId];
}

// Event to create a new playlist
class CreateNewPlaylist extends PlaylistEvent {
  final String name;
  final List<String> audioIds;
  const CreateNewPlaylist({required this.name, this.audioIds = const []});

  @override
  List<Object?> get props => [name, audioIds];
}

// Event to add an audio track to an existing playlist
class AddAudioToExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  final String audioIdToAdd;
  final String currentPlaylistName; // Needed if API requires name for update or for success message
  final List<String> currentAudioIdsInPlaylist; // The full list of audio IDs currently in the playlist

  const AddAudioToExistingPlaylist({
    required this.playlistId,
    required this.audioIdToAdd,
    required this.currentPlaylistName,
    required this.currentAudioIdsInPlaylist,
  });

  @override
  List<Object?> get props => [playlistId, audioIdToAdd, currentPlaylistName, currentAudioIdsInPlaylist];
}

// Event to remove an audio track from an existing playlist
class RemoveAudioFromExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  final String audioIdToRemove;
  // If your API needs more context (like current playlist name for success message), add here
  const RemoveAudioFromExistingPlaylist({
    required this.playlistId,
    required this.audioIdToRemove,
  });

  @override
  List<Object?> get props => [playlistId, audioIdToRemove];
}

// Event to delete an entire playlist
class DeleteExistingPlaylist extends PlaylistEvent {
  final String playlistId;
  const DeleteExistingPlaylist(this.playlistId);

  @override
  List<Object?> get props => [playlistId];
}

