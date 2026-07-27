import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../core/exceptions/failure.dart';
import '../data/playlist_model.dart';

class PlaylistRepository {
  final InterceptedClient client;

  PlaylistRepository({required this.client});

  Future<Either<Failure, List<Playlist>>> getUserPlaylists({
    required int page,
    required int pageSize,
  }) async {
    final uri = Uri.parse(getAllPlaylists).replace(queryParameters: {
      'page': page.toString(),
      'page_size': pageSize.toString(),
    });
    log('[PlaylistRepository] Fetching user playlists from: $uri');

    try {
      final response = await client.get(uri);
      log('[PlaylistRepository] getUserPlaylists Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseBody = utf8.decode(response.bodyBytes);
        final responseData = jsonDecode(responseBody) as Map<String, dynamic>;

        if (responseData['result'] == 'success' && responseData.containsKey('content')) {
          final contentData = responseData['content'] as Map<String, dynamic>?;

          if (contentData != null && contentData.containsKey('results') && contentData['results'] is List) {
            final resultsList = contentData['results'] as List<dynamic>;

            final playlists = resultsList
                .map((item) {
              try {
                return Playlist.fromJson(item as Map<String, dynamic>);
              } catch (e, s) {
                log('[PlaylistRepository] Error parsing playlist item: $item, Error: $e, Stacktrace: $s');
                return null;
              }
            })
                .whereType<Playlist>()
                .toList();
            return Right(playlists);
          } else {
            log('[PlaylistRepository] getUserPlaylists: "results" field missing, not a list, or "content" is null. Data: $responseData');
            return Left(Failure('Failed to parse playlists: Malformed response structure.'));
          }
        } else {
          final message = responseData['message'] as String? ?? 'Failed to load playlists: API error.';
          log('[PlaylistRepository] getUserPlaylists: "result" not "success" or "content" field missing. Message: "$message" Data: $responseData');
          return Left(Failure(message));
        }
      } else {
        String errorMessage = 'Failed to load playlists. Status: ${response.statusCode}';
        try {
          final errorData = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
          errorMessage = errorData['message'] as String? ?? errorData['detail'] as String? ?? errorMessage;
        } catch (_) {
          log('[PlaylistRepository] getUserPlaylists: Could not parse error body for status ${response.statusCode}. Body: ${response.body}');
        }
        log('[PlaylistRepository] getUserPlaylists Error: $errorMessage');
        return Left(Failure(errorMessage));
      }
    } catch (e, s) {
      log('[PlaylistRepository] Exception in getUserPlaylists: $e', stackTrace: s);
      if (e is FormatException) {
        return Left(Failure('Failed to parse server response: Invalid format.'));
      }
      return Left(Failure(Failure.userMessage('An unexpected error occurred: $e')));
    }
  }

  Future<Either<Failure, Playlist>> getPlaylistDetails(String playlistId) async {
    final uri = Uri.parse(getPlaylist).replace(queryParameters: {'id': playlistId});
    log('Fetching playlist details from: $uri');
    try {
      final response = await client.get(uri);
      log('getPlaylistDetails Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success' && data.containsKey('content') && data['content'] is Map<String, dynamic>) {
          final content = data['content'] as Map<String, dynamic>?;
          if (content == null) {
            return Left(Failure('No playlist content found for id $playlistId'));
          }
          final playlist = Playlist.fromJson(content);
          return Right(playlist);
        } else {
          log('getPlaylistDetails: "content" field is missing, not a map, or result was not success in response data: $data');
          return Left(Failure('Failed to parse playlist details: Malformed response.'));
        }
      } else {
        log('getPlaylistDetails Error: Status Code ${response.statusCode}, Body: ${response.body}');
        return Left(Failure(
            'Failed to load playlist details: Status code ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Error in getPlaylistDetails: $e', stackTrace: s);
      return Left(Failure(Failure.userMessage('Failed to load playlist details: $e')));
    }
  }

  Future<Either<Failure, Playlist>> createPlaylist({
    required String name,
    required List<String> audioIds,
  }) async {
    final uri = Uri.parse(createPlaylists);
    final payload = {'name': name, 'audios': audioIds};
    final body = jsonEncode(payload);
    log('Creating playlist at: $uri with payload: $body');

    try {
      final response = await client.post(
        uri,
        body: body,
        headers: {'Content-Type': 'application/json'},
      );
      log('createPlaylist Response Status: ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200 || response.statusCode == 409) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success' && data.containsKey('content') && data['content'] is Map<String, dynamic>) {
          final content = data['content'] as Map<String, dynamic>?;
          if (content == null) {
            return Left(Failure('Playlist created but no content returned.'));
          }
          final playlist = Playlist.fromJson(content);
          return Right(playlist);
        } else {
          log('createPlaylist: "content" field is missing or result not success: $data');
          return Left(Failure(data['message'] as String? ?? 'Failed to create playlist: Malformed response.'));
        }
      } else {
        log('createPlaylist Error: Status Code ${response.statusCode}, Body: ${response.body}');
        return Left(Failure(
            'Failed to create playlist: Status code ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Error in createPlaylist: $e', stackTrace: s);
      return Left(Failure(Failure.userMessage('Failed to create playlist: $e')));
    }
  }

  Future<Either<Failure, Playlist>> addAudioToPlaylist({
    required String playlistId,
    required String currentPlaylistName,
    required List<String> updatedAudioIds,
  }) async {
    final uri = Uri.parse(addAudiosToPlaylist);
    final payload = {
      '_id': playlistId,
      'name': currentPlaylistName,
      'audios': updatedAudioIds,
    };
    final body = jsonEncode(payload);
    log('Updating (add audio) playlist at: $uri with payload: $body');

    try {
      final response = await client.patch(
        uri,
        body: body,
        headers: {'Content-Type': 'application/json'},
      );
      log('addAudioToPlaylist Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success' && data.containsKey('content') && data['content'] is Map<String, dynamic>) {
          final content = data['content'] as Map<String, dynamic>?;
          if (content == null) {
            return Left(Failure('Playlist updated but no content returned.'));
          }
          final playlist = Playlist.fromJson(content);
          return Right(playlist);
        } else {
          log('addAudioToPlaylist: "content" field is missing or result not success: $data');
          return Left(Failure(data['message'] as String? ?? 'Failed to update playlist: Malformed response.'));
        }
      } else {
        log('addAudioToPlaylist Error: Status Code ${response.statusCode}, Body: ${response.body}');
        return Left(Failure(
            'Failed to add audio to playlist: Status code ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Error in addAudioToPlaylist: $e', stackTrace: s);
      return Left(Failure(Failure.userMessage('Failed to add audio to playlist: $e')));
    }
  }

  Future<Either<Failure, Playlist>> removeAudioFromPlaylist({
    required String playlistId,
    required String audioIdToRemove,
  }) async {
    final uri = Uri.parse(removeAudiosFromPlaylist).replace(
      queryParameters: {'id': playlistId, 'audio': audioIdToRemove},
    );
    log('Removing audio from playlist: $uri');

    try {
      final response = await client.delete(uri);
      log('removeAudioFromPlaylist Response Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success' && data.containsKey('content') && data['content'] is Map<String, dynamic>) {
          final content = data['content'] as Map<String, dynamic>?;
          if (content == null) {
            return Left(Failure('Audio removed but no updated playlist content returned.'));
          }
          final playlist = Playlist.fromJson(content);
          return Right(playlist);
        } else {
          log('removeAudioFromPlaylist: "content" field is missing or result not success: $data');
          return Left(Failure(data['message'] as String? ?? 'Failed to remove audio: Malformed response.'));
        }
      } else {
        log('removeAudioFromPlaylist Error: Status Code ${response.statusCode}, Body: ${response.body}');
        return Left(Failure(
            'Failed to remove audio from playlist: Status code ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Error in removeAudioFromPlaylist: $e', stackTrace: s);
      return Left(Failure(Failure.userMessage('Failed to remove audio from playlist: $e')));
    }
  }

  Future<Either<Failure, Unit>> deletePlaylist(String playlistId) async {
    final uri = Uri.parse(deletePlaylists).replace(queryParameters: {'id': playlistId});
    log('Deleting playlist: $uri');

    try {
      final response = await client.delete(uri);
      log('deletePlaylist Response Status: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success') {
          return const Right(unit);
        } else {
          log('deletePlaylist: result was not "success": $data');
          return Left(Failure(data['message'] as String? ?? 'Failed to delete playlist: Malformed success response.'));
        }
      } else {
        log('deletePlaylist Error: Status Code ${response.statusCode}, Body: ${response.body}');
        return Left(Failure(
            'Failed to delete playlist: Status code ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Error in deletePlaylist: $e', stackTrace: s);
      return Left(Failure(Failure.userMessage('Failed to delete playlist: $e')));
    }
  }
}

