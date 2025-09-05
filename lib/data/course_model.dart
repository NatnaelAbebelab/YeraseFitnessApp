import 'lessons_model.dart'; // Ensure correct path - might not be used if list items don't have lessons
import 'meal_plan_model.dart'; // Ensure correct path - might not be used

class Course {
  final String id;
  final String title;
  final String categoryId; // This is the 'category' field from the JSON (an ID string)
  final String thumbnail;
  final String overview;
  final String description;
  final List<String> objectives;
  final String intro;
  final int lessonCount;
  final int totalDuration;
  final String level;
  final bool isCertificated;
  final String language;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;

  // These are the denormalized category details present in the list item
  final String categoryName;
  final String categoryColor;
  final String categoryIcon;

  // These fields are typically NOT in the list item format, so they'll default
  final List<Lesson> lessons;
  final List<MealPlan> mealPlans;
  final bool? isUserSubscribed;

  Course({
    required this.id,
    required this.title,
    required this.categoryId, // Changed to required as it's directly in the list JSON
    required this.thumbnail,
    required this.overview,
    required this.description,
    this.objectives = const [],
    required this.intro,
    required this.lessonCount,
    this.totalDuration = 0,
    this.level = 'Unknown',
    this.isCertificated = false, // Default to false if 'no'
    this.language = 'english',
    this.isDeleted = false,
    this.createdAt = '',
    this.updatedAt = '',
    this.recordTime = '',
    required this.categoryName,
    this.categoryColor = '',
    this.categoryIcon = '',
    this.lessons = const [], // Default to empty list for list view
    this.mealPlans = const [], // Default to empty list for list view
    this.isUserSubscribed,   // Typically null for list view item
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    // This 'json' map is one object from the array:
    // e.g., {"_id": "...", "title": "...", ... }
    return Course(
      id: json['_id'] as String? ?? '', // Good
      title: json['title'] as String? ?? 'No Title', // Good
      categoryId: json['category'] as String? ?? '', // Good: 'category' is a String ID here
      thumbnail: json['thumbnail'] as String? ?? '', // Good
      overview: json['overview'] as String? ?? '',   // Good
      description: json['description'] as String? ?? '', // Good
      objectives: (json['objectives'] as List<dynamic>?)?.map((x) => x.toString()).toList() ?? [], // Good
      intro: json['intro'] as String? ?? '', // Good
      lessonCount: (json['lesson_count'] as num?)?.toInt() ?? 0, // Good (handle num for safety)
      totalDuration: (json['total_duration'] as num?)?.toInt() ?? 0, // Good (handle num for safety)
      level: json['level'] as String? ?? 'Unknown', // Good
      isCertificated: (json['is_certificated']?.toString().toLowerCase() ?? 'no') == 'yes', // Good
      language: json['language'] as String? ?? '', // Good
      isDeleted: json['is_deleted'] as bool? ?? false, // Good
      createdAt: json['created_at'] as String? ?? '', // Good
      updatedAt: json['updated_at'] as String? ?? '', // Good
      recordTime: json['record_time'] as String? ?? '', // Good
      categoryName: json['category_name'] as String? ?? 'Unknown Category', // Good
      categoryColor: json['category_color'] as String? ?? '#000000',     // Good
      categoryIcon: json['category_icon'] as String? ?? '',           // Good

      // These are not expected in the list item JSON, so they'll take constructor defaults
      lessons: [], // Explicitly empty for this format
      mealPlans: [], // Explicitly empty for this format
      isUserSubscribed: null, // Explicitly null for this format
    );
  }

  // toJson method can remain largely the same, but ensure it reflects
  // what you'd send if you were to create/update a course using this model.
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'category': categoryId, // Sends the category ID
      'thumbnail': thumbnail,
      'overview': overview,
      'description': description,
      'objectives': objectives,
      'intro': intro,
      'lesson_count': lessonCount,
      'total_duration': totalDuration,
      'level': level,
      'is_certificated': isCertificated ? 'yes' : 'no', // Convert bool back to string if API expects "yes"/"no"
      'language': language,
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
      'category_name': categoryName,
      'category_color': categoryColor,
      'category_icon': categoryIcon,
      // You might not send these back if they are derived or detail-specific
      // 'lessons': lessons.map((x) => x.toJson()).toList(), // If Lesson has toJson
      // 'meal_plans': mealPlans.map((x) => x.toJson()).toList(), // If MealPlan has toJson
      // 'isSubscribed': isUserSubscribed,
    };
  }

  // Convenience getters that your UI might already use
  List<Lesson> get lessonsList => lessons; // If your UI used `lessonsList`
// If your original Course model had lessons and mealPlans directly, the above fields are fine.
}

