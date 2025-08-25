class MealPlan {
  final String id;
  final String name;
  final String overview;
  final String description;
  final String course;
  final String thumbnail;
  final int recipeCount;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;
  final String courseName;

  MealPlan({
    required this.id,
    required this.name,
    required this.overview,
    required this.description,
    required this.course,
    required this.thumbnail,
    required this.recipeCount,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
    required this.courseName,
  });

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['_id'] as String,
      name: json['name'] as String,
      overview: json['overview'] as String,
      description: json['description'] as String,
      course: json['course'] as String,
      thumbnail: json['thumbnail'] as String,
      recipeCount: json['recipe_count'] as int,
      isDeleted: json['is_deleted'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      recordTime: json['record_time'] as String,
      courseName: json['course_name'] as String,
    );
  }
}
