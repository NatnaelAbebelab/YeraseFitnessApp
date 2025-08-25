class Course {
  final String id;
  final String title;
  final String categoryId;
  final String thumbnail;
  final String overview;
  final String description;
  final String intro;
  final String categoryName;
  final int duration;

  Course({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.thumbnail,
    required this.overview,
    required this.description,
    required this.intro,
    required this.categoryName,
    required this.duration
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['_id'],
      title: json['title'],
      categoryId: json['category'],
      thumbnail: json['thumbnail'],
      overview: json['overview'],
      description: json['description'],
      intro: json['intro'],
      categoryName: json['category_name'],
      duration: json['total_duration']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category_id': categoryId,
      'thumbnail': thumbnail,
      'overview': overview,
      'description': description,
      'intro': intro,
      'category_name': categoryName,
    };
  }
}
