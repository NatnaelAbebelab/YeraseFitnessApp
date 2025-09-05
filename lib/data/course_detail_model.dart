// Helper model for the nested "course" object in the detail response
import 'category_model.dart';
import 'course_model.dart';
import 'lessons_model.dart';
import 'meal_plan_model.dart';

class CourseInfo {
  final String? id; // If the nested course object itself has an _id. Not in your snippet.
  final String title;
  final String thumbnail;
  final String overview;
  final String description;
  final List<String> objectives;
  final String intro;
  final int totalDuration;
  final String level;
  final bool isCertificated;
  final String language;
  // Add other fields if present in the nested "course" object from your API
  // e.g., is_deleted, created_at, updated_at, record_time
  final bool? isDeleted;
  final String? createdAt;
  final String? updatedAt;
  final String? recordTime;


  CourseInfo({
    this.id,
    required this.title,
    required this.thumbnail,
    required this.overview,
    required this.description,
    this.objectives = const [],
    required this.intro,
    this.totalDuration = 0,
    this.level = 'Unknown',
    this.isCertificated = false,
    this.language = '',
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.recordTime,
  });

  factory CourseInfo.fromJson(Map<String, dynamic> json) {
    // 'json' here is the map from "content.course"
    return CourseInfo(
      id: json['_id'] as String?, // If your nested course object has an _id
      title: json['title'] as String? ?? 'No Title',
      thumbnail: json['thumbnail'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      description: json['description'] as String? ?? '',
      objectives: (json['objectives'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      intro: json['intro'] as String? ?? '',
      totalDuration: (json['total_duration'] is String)
          ? (int.tryParse(json['total_duration'] as String) ?? 0)
          : (json['total_duration'] as num?)?.toInt() ?? 0,
      level: json['level'] as String? ?? 'Unknown',
      isCertificated: (json['isCertificated'] as String?)?.toLowerCase() == 'yes',
      language: json['language'] as String? ?? '',
      // Assuming these might also be in the nested course object
      isDeleted: json['is_deleted'] as bool?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      recordTime: json['record_time'] as String?,
    );
  }
}


class CourseDetail {
  final String id;
  final bool? isUserSubscribed;
  final CategoryModel category; // Uses your CategoryModel
  final CourseInfo course;     // Uses the new CourseInfo model for nested course data
  final List<Lesson> lessons;
  final List<MealPlan> mealPlans;

  // Convenience getters
  String get title => course.title;
  String get thumbnail => course.thumbnail;
  String get overview => course.overview;
  // ... (other getters for CourseInfo fields as you had them)
  String get description => course.description;
  List<String> get objectives => course.objectives;
  String get intro => course.intro;
  int get totalDuration => course.totalDuration;
  String get level => course.level;
  bool get isCertificated => course.isCertificated;
  String get language => course.language;
  int get lessonCount => lessons.length;

  String get categoryName => category.name; // Assumes CategoryModel has 'name'
  String? get categoryColor => category.color; // Assumes CategoryModel has 'color'
  String? get categoryIcon => category.icon;   // Assumes CategoryModel has 'icon'


  CourseDetail({
    required this.id,
    this.isUserSubscribed,
    required this.category,
    required this.course,
    this.lessons = const [],
    this.mealPlans = const [],
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json, {String? courseIdFromUrl}) {
    // 'json' is the 'content' object from the API response for get-course detail

    String determinedId = courseIdFromUrl ??
        (json['course'] as Map<String, dynamic>?)?['_id'] as String? ?? // ID from nested course object
        json['_id'] as String? ?? // ID from content root (if it ever exists)
        '';

    return CourseDetail(
      id: determinedId,
      isUserSubscribed: (json['isSubscribed'] as String?)?.toLowerCase() == 'true',
      category: CategoryModel.fromJson(json['category'] as Map<String, dynamic>? ?? {}),
      course: CourseInfo.fromJson(json['course'] as Map<String, dynamic>? ?? {}), // Use CourseInfo.fromJson
      lessons: (json['lessons'] as List<dynamic>? ?? [])
          .map((x) => Lesson.fromJson(x as Map<String, dynamic>))
          .toList(),
      mealPlans: (json['meal_plans'] as List<dynamic>? ?? [])
          .map((x) => MealPlan.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }

  // toCourse method to convert CourseDetail to your *original* Course model
  // This needs to be adapted to use fields from CourseInfo
  Course toCourse() { // Assuming 'Course' is your original model for list items
    return Course( // This refers to your original Course model constructor
      id: id,
      title: course.title,
      // categoryId in your original Course model was a String.
      // If CategoryModel has an 'id' field:
      categoryId: category.id ?? '', // Assuming CategoryModel has an 'id' field for the original Course model's categoryId
      thumbnail: course.thumbnail,
      overview: course.overview,
      description: course.description,
      objectives: course.objectives,
      intro: course.intro,
      lessonCount: lessons.length, // Derived
      totalDuration: course.totalDuration,
      level: course.level,
      isCertificated: course.isCertificated,
      language: course.language,
      // Fields from original Course model that might be in CourseInfo
      isDeleted: course.isDeleted ?? false,
      createdAt: course.createdAt ?? '',
      updatedAt: course.updatedAt ?? '',
      recordTime: course.recordTime ?? '',
      // Category details from CategoryModel
      categoryName: category.name,
      categoryColor: category.color ?? '',
      categoryIcon: category.icon ?? '',
      lessons: lessons,
      mealPlans: mealPlans,
      isUserSubscribed: isUserSubscribed,
    );
  }
}