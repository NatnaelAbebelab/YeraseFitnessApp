class Lesson {
  final String id;
  final String title;
  final String thumbnail;
  final String duration; // API returns as string, might want to parse to int
  final String description;
  final String videoId;
  final bool isLocked;

  Lesson({
    required this.id,
    required this.title,
    this.thumbnail = '',
    this.duration = '',
    required this.description,
    this.videoId = '',
    this.isLocked = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'No Title',
      thumbnail: json['thumbnail'] ?? '',
      duration: json['duration']?.toString() ?? '0',
      description: json['description'] ?? '',
      videoId: json['video_id'] ?? '',
    );
  }
  // Helper to parse duration to int if needed
  int get durationInMinutes {
    return int.tryParse(duration) ?? 0;
  }
}