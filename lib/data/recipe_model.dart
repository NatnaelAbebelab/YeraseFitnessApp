import 'package:equatable/equatable.dart';

class Recipe extends Equatable {
  final String id;
  final String name;
  final String thumbnail;
  final String duration;
  final String description;
  final String videoLink;
  final bool isLocked;

  const Recipe({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.duration,
    required this.description,
    required this.videoLink,
    this.isLocked = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Recipe',
      thumbnail: json['thumbnail'] as String? ?? '',
      duration: json['duration'] as String? ?? '0',
      description: json['description'] as String? ?? '',
      videoLink: json['video_link'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'thumbnail': thumbnail,
      'duration': duration,
      'description': description,
      'video_link': videoLink,
      'is_locked': isLocked,
    };
  }

  @override
  List<Object?> get props => [id, name, thumbnail, duration, description, videoLink, isLocked];
  int get durationInMinutes {
    return int.tryParse(duration) ?? 0;
  }
}
