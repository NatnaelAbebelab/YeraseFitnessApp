import 'package:equatable/equatable.dart';
import 'dart:developer';

class Playlist extends Equatable {
  final String id;
  final PlaylistUser user;
  final String name;
  final List<PlaylistAudioItem> audios;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;

  const Playlist({
    required this.id,
    required this.user,
    required this.name,
    required this.audios,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    List<PlaylistAudioItem> parsedAudios = [];
    if (json['audios'] != null && json['audios'] is List) {
      for (var audioJson in (json['audios'] as List)) {
        if (audioJson is Map<String, dynamic>) {
          try {
            parsedAudios.add(PlaylistAudioItem.fromJson(audioJson));
          } catch (e) {
            log("Error parsing a PlaylistAudioItem within playlist: $e. Item: $audioJson");
          }
        }
      }
    }

    return Playlist(
      id: json['_id'] as String,
      user: PlaylistUser.fromJson(json['user'] as Map<String, dynamic>),
      name: json['name'] as String,
      audios: parsedAudios,
      isDeleted: json['is_deleted'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      recordTime: json['record_time'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user': user.toJson(),
      'name': name,
      'audios': audios.map((audioItem) => audioItem.id).toList(),
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
    };
  }

  @override
  List<Object?> get props =>
      [id, user, name, audios, isDeleted, createdAt, updatedAt, recordTime];

  Playlist copyWith({
    String? id,
    PlaylistUser? user,
    String? name,
    List<PlaylistAudioItem>? audios,
    bool? isDeleted,
    String? createdAt,
    String? updatedAt,
    String? recordTime,
  }) {
    return Playlist(
      id: id ?? this.id,
      user: user ?? this.user,
      name: name ?? this.name,
      audios: audios ?? this.audios,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      recordTime: recordTime ?? this.recordTime,
    );
  }
}

class PlaylistUser extends Equatable {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String? role;

  const PlaylistUser({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.role,
  });

  factory PlaylistUser.fromJson(Map<String, dynamic> json) {
    return PlaylistUser(
      id: json['id'] as int,
      username: json['username'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      role: json['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role,
    };
  }

  @override
  List<Object?> get props => [id, username, firstName, lastName, email, role];
}

class PlaylistAudioItem extends Equatable {
  final String id;
  final String title;
  final String audio;
  final String thumbnail;
  final int duration;

  const PlaylistAudioItem({
    required this.id,
    required this.title,
    required this.audio,
    required this.thumbnail,
    required this.duration,
  });

  factory PlaylistAudioItem.fromJson(Map<String, dynamic> json) {
    return PlaylistAudioItem(
      id: json['_id'] as String,
      title: json['title'] as String,
      audio: json['audio'] as String,
      thumbnail: json['thumbnail'] as String,
      duration: int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'audio': audio,
      'thumbnail': thumbnail,
      'duration': duration.toString(),
    };
  }

  @override
  List<Object?> get props => [id, title, audio, thumbnail, duration];
}