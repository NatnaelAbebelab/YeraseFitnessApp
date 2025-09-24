// lib/bloc/playlist/playlist_bloc.dart
import 'dart:async';
import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/repositories/playlist_repository.dart';
import 'package:yerase/data/playlist_model.dart';

part 'playlist_event.dart';
part 'playlist_state.dart';

const int initialPageSize = 10;
const int pageSizeIncrement = 10;

class PlaylistBloc extends Bloc<PlaylistEvent, PlaylistState> {
  final PlaylistRepository _playlistRepository;

  PlaylistBloc({required PlaylistRepository playlistRepository})
      : _playlistRepository = playlistRepository,
        super(PlaylistInitial()) {
    on<LoadUserPlaylists>(_onLoadUserPlaylists);
    on<LoadMoreUserPlaylists>(_onLoadMoreUserPlaylists);
    on<LoadPlaylistDetails>(_onLoadPlaylistDetails);
    on<CreateNewPlaylist>(_onCreateNewPlaylist);
    on<AddAudioToExistingPlaylist>(_onAddAudioToExistingPlaylist);
    on<RemoveAudioFromExistingPlaylist>(_onRemoveAudioFromExistingPlaylist);
    on<DeleteExistingPlaylist>(_onDeleteExistingPlaylist);
  }

  Future<void> _onLoadUserPlaylists(
      LoadUserPlaylists event,
      Emitter<PlaylistState> emit,
      ) async {
    // Determine if a full-screen loading indicator is appropriate
    final bool showFullScreenLoading = event.isInitialLoad || (state is! UserPlaylistsLoaded);

    if (showFullScreenLoading) {
      emit(const PlaylistLoading(loadingMessage: 'Loading playlists...'));
    }
    // If it's a refresh of an existing list, you might emit a modified UserPlaylistsLoaded state
    // with an `isLoading` flag, but for simplicity, a full load is handled here.

    final failureOrPlaylists = await _playlistRepository.getUserPlaylists(
      page: 1, // As per requirement, page is always 1
      pageSize: initialPageSize,
    );

    failureOrPlaylists.fold(
          (failure) => emit(PlaylistFailure(failure.reason)),
          (playlists) {
        emit(UserPlaylistsLoaded(
          playlists: playlists,
          hasReachedMax: playlists.length < initialPageSize,
          currentPageSize: initialPageSize,
        ));
      },
    );
  }

  Future<void> _onLoadMoreUserPlaylists(
      LoadMoreUserPlaylists event,
      Emitter<PlaylistState> emit,
      ) async {
    final currentState = state;
    if (currentState is UserPlaylistsLoaded && !currentState.hasReachedMax && !currentState.isLoadingMore) {
      final newPageSize = currentState.currentPageSize + pageSizeIncrement;
      log('[PlaylistBloc] Loading more playlists. Current page_size: ${currentState.currentPageSize}, Requesting new page_size: $newPageSize');

      // Optionally, emit a state indicating loading more data without clearing existing items
      // For example: emit(currentState.copyWith(isLoadingMore: true));
      // This would require adding `isLoadingMore` to the UserPlaylistsLoaded state.

      final failureOrNewPlaylists = await _playlistRepository.getUserPlaylists(
        page: 1, // Page is always 1
        pageSize: newPageSize,
      );

      failureOrNewPlaylists.fold(
            (failure) {
              emit(currentState.copyWith(isLoadingMore: false));
              emit(PlaylistFailure('${failure.reason} (Could not load more playlists)'));
        },
            (newPlaylists) {
          // Since the API returns all items up to the new page_size,
          // newPlaylists is the complete, updated list.
          emit(UserPlaylistsLoaded(
            playlists: newPlaylists, // Replace current list with the newly fetched complete list
            hasReachedMax: newPlaylists.length < newPageSize,
            currentPageSize: newPageSize,
            isLoadingMore: false,
          ));
        },
      );
    } else if (currentState is UserPlaylistsLoaded && currentState.hasReachedMax) {
      log('[PlaylistBloc] Already reached maximum playlists.');
      // No need to do anything, or you could emit a specific "no more items" state if desired.
    }
  }

  Future<void> _onLoadPlaylistDetails(
      LoadPlaylistDetails event,
      Emitter<PlaylistState> emit,
      ) async {
    emit(const PlaylistLoading(loadingMessage: 'Loading playlist details...'));
    final failureOrPlaylist = await _playlistRepository.getPlaylistDetails(event.playlistId);
    failureOrPlaylist.fold(
          (failure) => emit(PlaylistFailure(failure.reason)),
          (playlist) => emit(PlaylistOperationSuccess(playlist, successMessage: 'Playlist details loaded.')),
    );
  }

  Future<void> _onCreateNewPlaylist(
      CreateNewPlaylist event,
      Emitter<PlaylistState> emit,
      ) async {
    emit(const PlaylistLoading(loadingMessage: 'Creating playlist...'));
    final failureOrPlaylist = await _playlistRepository.createPlaylist(
      name: event.name,
      audioIds: event.audioIds,
    );

    failureOrPlaylist.fold(
          (failure) => emit(PlaylistFailure(failure.reason)),
          (playlist) {
        emit(PlaylistOperationSuccess(playlist, successMessage: 'Playlist "${playlist.name}" created successfully!'));
        add(const LoadUserPlaylists(isInitialLoad: true)); // Refresh the entire list
      },
    );
  }

  Future<void> _onAddAudioToExistingPlaylist(
      AddAudioToExistingPlaylist event,
      Emitter<PlaylistState> emit,
      ) async {
    emit(const PlaylistLoading(loadingMessage: 'Adding audio...'));

    // Construct the complete list of audio IDs to send to the repository
    final List<String> updatedAudioIds = List<String>.from(event.currentAudioIdsInPlaylist);
    if (!updatedAudioIds.contains(event.audioIdToAdd)) {
      updatedAudioIds.add(event.audioIdToAdd);
    } // else: audio already in the list, API might handle this gracefully or repository might

    final failureOrPlaylist = await _playlistRepository.addAudioToPlaylist(
      playlistId: event.playlistId,
      currentPlaylistName: event.currentPlaylistName,
      updatedAudioIds: updatedAudioIds, // Send the full, updated list
    );

    failureOrPlaylist.fold(
          (failure) => emit(PlaylistFailure(failure.reason)),
          (playlist) {
        emit(PlaylistOperationSuccess(playlist, successMessage: 'Audio added to "${playlist.name}".'));
        add(const LoadUserPlaylists(isInitialLoad: true)); // Refresh the entire list
      },
    );
  }

  Future<void> _onRemoveAudioFromExistingPlaylist(
      RemoveAudioFromExistingPlaylist event,
      Emitter<PlaylistState> emit,
      ) async {
    emit(const PlaylistLoading(loadingMessage: 'Removing audio...'));
    final failureOrPlaylist = await _playlistRepository.removeAudioFromPlaylist(
      playlistId: event.playlistId,
      audioIdToRemove: event.audioIdToRemove,
    );

    failureOrPlaylist.fold(
          (failure) {
        emit(PlaylistFailure(failure.reason));
        // If the repository indicates a refresh is needed (e.g., due to a 204 response without content)
        if (failure.reason.toLowerCase().contains("refresh")) {
          add(const LoadUserPlaylists(isInitialLoad: true));
        }
      },
          (playlist) {
        emit(PlaylistOperationSuccess(playlist, successMessage: 'Audio removed from "${playlist.name}".'));
        add(const LoadUserPlaylists(isInitialLoad: true)); // Refresh the entire list
      },
    );
  }

  Future<void> _onDeleteExistingPlaylist(
      DeleteExistingPlaylist event,
      Emitter<PlaylistState> emit,
      ) async {
    emit(const PlaylistLoading(loadingMessage: 'Deleting playlist...'));
    final failureOrSuccess = await _playlistRepository.deletePlaylist(event.playlistId);

    failureOrSuccess.fold(
          (failure) => emit(PlaylistFailure(failure.reason)),
          (_) { // Success is Unit
        emit(PlaylistDeletionSuccess(
          playlistId: event.playlistId,
          successMessage: 'Playlist deleted successfully.',
        ));
        add(const LoadUserPlaylists(isInitialLoad: true)); // Refresh the entire list
      },
    );
  }
}
