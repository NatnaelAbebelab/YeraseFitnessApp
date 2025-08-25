import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/core/constants/url_constants.dart';

import '../data/audiobook_model.dart';

class AudioBookRepository {
  final InterceptedClient client;

  AudioBookRepository({required this.client});

  /// Fetch all audiobooks
  Future<Either<Failure, List<AudioBook>>> getAllAudioBooks() async {
    try {
      final response = await client.get(Uri.parse(getAllAudioBook));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final contentList = data['content'] as List<dynamic>?;

        if (contentList == null) {
          return const Right([]);
        }

        final audioBooks = contentList
            .map((item) => AudioBook.fromJson(item as Map<String, dynamic>))
            .toList();

        return Right(audioBooks);
      } else {
        return Left(Failure(
            'Failed to load audiobooks: status code ${response.statusCode}'));
      }
    } catch (e) {
      return Left(Failure('Failed to load audiobooks: $e'));
    }
  }

  /// Fetch single audiobook by id
  Future<Either<Failure, AudioBook>> getAudioBookById(String id) async {
    try {
      // Construct Uri with query parameters
      final uri = Uri.parse(getAudiobook).replace(queryParameters: {'id': id});
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['content'] as Map<String, dynamic>?;

        if (content == null) {
          return Left(Failure('No audiobook found for id $id'));
        }

        final audioBook = AudioBook.fromJson(content);
        return Right(audioBook);
      } else {
        return Left(Failure('Failed to load audiobook: status code ${response.statusCode}'));
      }
    } catch (e) {
      return Left(Failure('Failed to load audiobook: $e'));
    }
  }
}
