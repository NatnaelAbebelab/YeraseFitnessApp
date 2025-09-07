
class MealPlan {
  final String id;
  final String name;
  final String overview;
  final String description;
  final String? course;
  final String thumbnail;
  final String? intro;
  final int recipeCount;
  final bool isDeleted;
  final String? createdAt;
  final String? updatedAt;
  final String? recordTime;
  final String courseName;

  MealPlan({
    required this.id,
    required this.name,
    required this.overview,
    required this.description,
    this.course,
    required this.thumbnail,
    this.intro,
    required this.recipeCount,
    required this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.recordTime,
    this.courseName = 'General',
  });

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Meal Plan',
      overview: json['overview'] as String? ?? '',
      description: json['description'] as String? ?? '',

      course: json['course'] as String?,

      thumbnail: json['thumbnail'] as String? ?? '',
      intro: json['intro'] as String?,
      recipeCount: json['recipe_count'] as int? ?? 0,

      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      recordTime: json['record_time'] as String? ?? '',
      courseName: json['course_name'] as String? ?? 'General',
    );
  }
}