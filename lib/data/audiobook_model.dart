class AudioBook {
  final String id;
  final String title;
  final Category category;
  final String overview;
  final String description;
  final String audio;
  final String slicedAudio;
  final int duration;
  final String thumbnail;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime recordTime;

  AudioBook({
    required this.id,
    required this.title,
    required this.category,
    required this.overview,
    required this.description,
    required this.audio,
    required this.slicedAudio,
    required this.duration,
    required this.thumbnail,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });

  factory AudioBook.fromJson(Map<String, dynamic> json) {
    return AudioBook(
      id: json['_id'] as String,
      title: json['title'] as String,
      category: Category.fromJson(json['category'] as Map<String, dynamic>),
      overview: json['overview'] as String,
      description: json['description'] as String,
      audio: json['audio'] as String,
      slicedAudio: json['sliced_audio'] as String,
      duration: int.tryParse(json['duration']?.toString() ?? '') ?? 0,
      thumbnail: json['thumbnail'] as String,
      isDeleted: json['is_deleted'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      recordTime: DateTime.parse(json['record_time'] as String),
    );
  }
}

class Category {
  final String id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}

class TimedTextSegment {
  final String text;
  final Duration startTime;
  final Duration endTime;

  TimedTextSegment({required this.text, required this.startTime, required this.endTime});
}