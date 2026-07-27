import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_bloc.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_event.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_state.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/meal_plan_model.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/utils/string_utils.dart';

import '../../bloc/course/course_bloc.dart';
import '../../config/router.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import '../../data/course_model.dart';
import '../modals/meal_plans_filter_modal.dart';

class MealPlanFilterOptions {
  String? selectedCourseName;
  RangeValues? recipeCountRange;

  MealPlanFilterOptions({
    this.selectedCourseName,
    this.recipeCountRange,
  });

  bool get isAnyFilterActive =>
      selectedCourseName != null ||
      (recipeCountRange != null &&
          (recipeCountRange!.start > 0 || recipeCountRange!.end < 50));

  MealPlanFilterOptions copyWith({
    String? selectedCourseName,
    bool clearCourseName = false,
    RangeValues? recipeCountRange,
    bool clearRecipeCountRange = false,
  }) {
    return MealPlanFilterOptions(
      selectedCourseName: clearCourseName
          ? null
          : selectedCourseName ?? this.selectedCourseName,
      recipeCountRange: clearRecipeCountRange
          ? null
          : recipeCountRange ?? this.recipeCountRange,
    );
  }
}

class MealPlanListScreen extends StatefulWidget {
  const MealPlanListScreen({super.key});

  @override
  State<MealPlanListScreen> createState() => _MealPlanListScreenState();
}

class _MealPlanListScreenState extends State<MealPlanListScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;

  MealPlanFilterOptions _activeFilters = MealPlanFilterOptions();

  List<String> _availableCourseNameFiltersForDropdown = [];
  List<Course> _fetchedCoursesForFilter = [];

  static const double _RECIPE_FILTER_MIN = 0.0;
  static const double _RECIPE_FILTER_MAX = 50.0;

  final int _uiInitialPageSize = 10;
  final int _uiLoadMoreIncrement = 10;
  bool _isUiLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchInitialData();
    _fetchCoursesForFilterDropdown();
  }

  String? _getCourseIdFromName(String? courseName) {
    if (courseName == null ||
        courseName.isEmpty ||
        _fetchedCoursesForFilter.isEmpty) return null;
    try {
      final selectedCourse = _fetchedCoursesForFilter
          .firstWhere((course) => course.title == courseName);
      return selectedCourse.id;
    } catch (e) {
      log("MealPlanListScreen: Could not find courseId for courseName: $courseName (fetched courses count: ${_fetchedCoursesForFilter.length})",
          name: "MealPlanListScreen");
      return null;
    }
  }

  void _fetchCoursesForFilterDropdown({bool forceRefresh = false}) {
    if (forceRefresh || _availableCourseNameFiltersForDropdown.isEmpty) {
      log("MealPlanListScreen: Fetching courses for filter dropdown (forceRefresh: $forceRefresh, listEmpty: ${_availableCourseNameFiltersForDropdown.isEmpty})",
          name: "MealPlanListScreen");
      context.read<CourseBloc>().add(FetchCourses(
            pageSizeConfig: 50,
            isInitialFetch: true,
          ));
    } else {
      log("MealPlanListScreen: Courses for filter dropdown already populated. Skipping fetch.",
          name: "MealPlanListScreen");
    }
  }

  Future<void> _fetchInitialData({bool isRefresh = false}) async {
    if (!mounted) return;

    final String? selectedCourseId =
        _getCourseIdFromName(_activeFilters.selectedCourseName);
    int? minRecipesToSend;
    int? maxRecipesToSend;

    if (_activeFilters.recipeCountRange != null &&
        (_activeFilters.recipeCountRange!.start > _RECIPE_FILTER_MIN ||
            _activeFilters.recipeCountRange!.end < _RECIPE_FILTER_MAX)) {
      minRecipesToSend = _activeFilters.recipeCountRange!.start.round();
      maxRecipesToSend = _activeFilters.recipeCountRange!.end.round();
    }

    log("MealPlanListScreen: Fetching initial data. PageSizeConfig: $_uiInitialPageSize. Filters: Course='${_activeFilters.selectedCourseName}', MinRecipes='${minRecipesToSend ?? 'N/A'}', MaxRecipes='${maxRecipesToSend ?? 'N/A'}'",
        name: "MealPlanListScreen");

    context.read<MealPlanBloc>().add(FetchMealPlanList(
          pageSizeConfig: _uiInitialPageSize,
          isInitialFetch: true,
          courseId: selectedCourseId,
          minRecipes: minRecipesToSend,
          maxRecipes: maxRecipesToSend,
        ));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    if (_scrollController.offset > 70 && !_showAppBarTitle) {
      setState(() => _showAppBarTitle = true);
    } else if (_scrollController.offset <= 70 && _showAppBarTitle) {
      setState(() => _showAppBarTitle = false);
    }

    final mealPlanBloc = context.read<MealPlanBloc>();
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        mealPlanBloc.canCurrentlyLoadMoreMealPlans &&
        mealPlanBloc.state is! MealPlanLoading &&
        !_isUiLoadingMore) {
      _triggerLoadMoreMealPlans();
    }
  }

  void _triggerLoadMoreMealPlans() {
    if (!mounted) return;
    final mealPlanBloc = context.read<MealPlanBloc>();
    if (mealPlanBloc.canCurrentlyLoadMoreMealPlans && !_isUiLoadingMore) {
      setState(() {
        _isUiLoadingMore = true;
      });

      int? minRecipesToSend;
      int? maxRecipesToSend;
      if (_activeFilters.recipeCountRange != null &&
          (_activeFilters.recipeCountRange!.start > _RECIPE_FILTER_MIN ||
              _activeFilters.recipeCountRange!.end < _RECIPE_FILTER_MAX)) {
        minRecipesToSend = _activeFilters.recipeCountRange!.start.round();
        maxRecipesToSend = _activeFilters.recipeCountRange!.end.round();
      }

      final String? selectedCourseId =
          _getCourseIdFromName(_activeFilters.selectedCourseName);
      log("MealPlanListScreen: Triggering 'load more'. PageSizeIncrement: $_uiLoadMoreIncrement. Filters: Course='${_activeFilters.selectedCourseName}', MinRecipes='${minRecipesToSend ?? 'N/A'}', MaxRecipes='${maxRecipesToSend ?? 'N/A'}'",
          name: "MealPlanListScreen");

      mealPlanBloc.add(FetchMealPlanList(
        pageSizeConfig: _uiLoadMoreIncrement,
        isInitialFetch: false,
        courseId: selectedCourseId,
        minRecipes: minRecipesToSend,
        maxRecipes: maxRecipesToSend,
      ));
    }
  }

  void _applyFiltersAndRefresh(MealPlanFilterOptions newFilters) {
    if (!mounted) return;
    setState(() {
      _activeFilters = newFilters;
    });
    _fetchInitialData();
  }

  void _populateCourseNameFilterOptionsFromCourses(List<Course> courses) {
    if (!mounted) return;
    setState(() {
      _fetchedCoursesForFilter = List.from(courses);
      _availableCourseNameFiltersForDropdown = courses
          .map((course) => course.title)
          .where((title) => title.isNotEmpty)
          .toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    });
    log("MealPlanListScreen: Updated available course names from CourseBloc. Count: ${_availableCourseNameFiltersForDropdown.length}",
        name: "MealPlanListScreen");
  }

  void _showFilterModal() {
    if (!mounted) return;

    log("MealPlanListScreen: Filter button clicked. Forcing refresh of course filter options.",
        name: "MealPlanListScreen");
    _fetchCoursesForFilterDropdown(forceRefresh: true);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext modalContext) {
        return MealPlanFilterModal(
          currentFilters: _activeFilters,
          availableCourseNames: _availableCourseNameFiltersForDropdown,
          minPossibleRecipes: _RECIPE_FILTER_MIN,
          maxPossibleRecipes: _RECIPE_FILTER_MAX,
          onApplyFilters: (updatedFilters) {
            _applyFiltersAndRefresh(updatedFilters);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color appBarActiveBackgroundColor =
        ColorName.darkColor.withValues(alpha: 0.85);

    return MultiBlocListener(
      listeners: [
        BlocListener<MealPlanBloc, MealPlanState>(
          listener: (context, state) {
            if (!mounted) return;
            if (_isUiLoadingMore &&
                (state is MealPlansLoaded || state is MealPlanError)) {
              setState(() => _isUiLoadingMore = false);
            }
            if (state is MealPlanError) {
              app_snackbar.showSnackBar(
                  context, state.message ?? "Error loading meal plans",
                  isError: true);
            }
            if (state is MealPlansLoaded) {
              log("MealPlanListScreen: MealPlansLoaded with ${state.mealPlans.length} plans. CanLoadMore: ${context.read<MealPlanBloc>().canCurrentlyLoadMoreMealPlans}",
                  name: "MealPlanListScreen");
            }
          },
        ),
        BlocListener<CourseBloc, CourseState>(
          listener: (context, courseState) {
            if (courseState is CourseLoaded) {
              _populateCourseNameFilterOptionsFromCourses(courseState.courses);
            } else if (courseState is CourseError) {
              log("MealPlanListScreen: Error loading courses for filter from CourseBloc: ${courseState.reason}",
                  name: "MealPlanListScreen");
              if (mounted) {
                setState(() {
                  _fetchedCoursesForFilter = [];
                  _availableCourseNameFiltersForDropdown = [];
                });
              }
            }
          },
        ),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: _showAppBarTitle
              ? const TextWidget(
                  text: 'Meal Plans',
                  color: Colors.white,
                  fontSize: 20,
                  weight: FontWeight.w600)
              : null,
          backgroundColor: _showAppBarTitle
              ? appBarActiveBackgroundColor
              : Colors.transparent,
          elevation: _showAppBarTitle ? 2.0 : 0.0,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            RefreshIndicator(
              onRefresh: () async => _fetchInitialData(isRefresh: true),
              color: ColorName.primaryColor,
              backgroundColor: ColorName.darkColor,
              child: BlocBuilder<MealPlanBloc, MealPlanState>(
                builder: (context, state) {
                  List<MealPlan> mealPlansToDisplay = [];
                  bool showPageLoader = false;

                  if (state is MealPlanInitial) {
                    showPageLoader = true;
                  } else if (state is MealPlanLoading) {
                    final blocInstance = context.read<MealPlanBloc>();
                    if (!_isUiLoadingMore) {
                      bool wasPreviouslyEmptyOrInitial = true;
                      final previousState = blocInstance.state;
                      if (previousState is MealPlansLoaded) {
                        wasPreviouslyEmptyOrInitial =
                            previousState.mealPlans.isEmpty;
                      } else if (previousState is! MealPlanInitial) {
                        wasPreviouslyEmptyOrInitial = false;
                      }
                      if (wasPreviouslyEmptyOrInitial) showPageLoader = true;
                    }
                  }

                  if (state is MealPlansLoaded) {
                    mealPlansToDisplay = state.mealPlans;
                  }

                  return CustomScrollView(
                    controller: _scrollController,
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: SafeArea(
                          bottom: false,
                          child: AnimatedOpacity(
                            opacity: _showAppBarTitle ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: 16.0,
                                right: 16.0,
                                top: kToolbarHeight +
                                    MediaQuery.of(context).padding.top +
                                    10,
                                bottom: 8.0,
                              ),
                              child: _showAppBarTitle
                                  ? const SizedBox.shrink()
                                  : TextWidget(
                                      text: 'All Meal Plans',
                                      fontSize: 30,
                                      weight: FontWeight.bold,
                                      color: ColorName.primaryColor,
                                    ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.filter_list_outlined,
                                color: ColorName.darkColor),
                            label: TextWidget(
                                text: 'Apply Filters',
                                color: ColorName.darkColor,
                                weight: FontWeight.w600),
                            onPressed: _showFilterModal,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorName.primaryColor,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ),
                      if (showPageLoader && mealPlansToDisplay.isEmpty)
                        const SliverFillRemaining(
                            child: Center(
                                child: CircularProgressIndicator(
                                    color: ColorName.primaryColor)))
                      else if (state is MealPlanError &&
                          mealPlansToDisplay.isEmpty)
                        SliverFillRemaining(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: state.message ??
                                    'Failed to load meal plans. Pull to refresh.',
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else if (mealPlansToDisplay.isEmpty &&
                          state is! MealPlanLoading &&
                          !_isUiLoadingMore)
                        SliverFillRemaining(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: _activeFilters.isAnyFilterActive
                                    ? 'No meal plans match your current filters.'
                                    : 'No meal plans available yet. Pull to refresh.',
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 12.0),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext context, int index) {
                                final mealPlan = mealPlansToDisplay[index];
                                return _buildVerticalMealPlanCard(
                                    context, mealPlan);
                              },
                              childCount: mealPlansToDisplay.length,
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Builder(builder: (sliverContext) {
                          final mealPlanBlocInstance =
                              sliverContext.read<MealPlanBloc>();
                          bool canShowLoadMoreButton = mealPlanBlocInstance
                                  .canCurrentlyLoadMoreMealPlans &&
                              mealPlansToDisplay.isNotEmpty &&
                              state is! MealPlanLoading &&
                              !_isUiLoadingMore;

                          if (_isUiLoadingMore &&
                              mealPlansToDisplay.isNotEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.0),
                                child: CircularProgressIndicator(
                                    color: ColorName.primaryColor),
                              ),
                            );
                          } else if (canShowLoadMoreButton) {
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16.0),
                                child: ElevatedButton.icon(
                                  icon: Icon(Icons.downloading_outlined,
                                      color: ColorName.darkColor),
                                  label: TextWidget(
                                    text: 'Load More',
                                    color: ColorName.darkColor,
                                    weight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  onPressed: _triggerLoadMoreMealPlans,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ColorName.primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ),
                            );
                          } else if (mealPlansToDisplay.isNotEmpty &&
                              !mealPlanBlocInstance
                                  .canCurrentlyLoadMoreMealPlans) {
                            return Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 20.0),
                              alignment: Alignment.center,
                              child: TextWidget(
                                text:
                                    "You've reached the end! No more meal plans.",
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            );
                          }
                          return const SizedBox(height: 30);
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalMealPlanCard(BuildContext context, MealPlan mealPlan) {
    final String courseCategory =
        mealPlan.courseName.isNotEmpty ? mealPlan.courseName : "General";
    return GestureDetector(
      onTap: () {
        context.pushNamed(
          RouteName.mealPlanDetail,
          pathParameters: {
            'mealPlanId': mealPlan.id.toString(),
          },
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        margin: const EdgeInsets.only(bottom: 16.0),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: getMealPlanThumbnailUrl + mealPlan.thumbnail,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                        color: Colors.grey[800],
                        child: const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ColorName.primaryColor))),
                    errorWidget: (context, url, error) => Container(
                        color: Colors.grey[700],
                        child: Center(
                            child: Icon(Icons.broken_image_outlined,
                                color: Colors.white54, size: 50))),
                  ),
                ),
                Positioned(
                  top: 8.0,
                  right: 8.0,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextWidget(
                        text: capitalizeWords(courseCategory),
                        fontSize: 10,
                        weight: FontWeight.w600,
                        color: ColorName.darkColor),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.7),
                            Colors.black.withValues(alpha: 0.0)
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          stops: const [0.0, 0.9]),
                    ),
                    child: TextWidget(
                        text: capitalizeWords(mealPlan.name),
                        fontSize: 18,
                        weight: FontWeight.bold,
                        color: Colors.white,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mealPlan.overview.isNotEmpty) ...[
                    TextWidget(
                      text: mealPlan.overview.capitalizeFirstLetter(),
                      fontSize: 13,
                      color: Colors.black.withValues(alpha: 0.75),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(Icons.restaurant_menu_outlined,
                          size: 16, color: ColorName.primaryColor),
                      const SizedBox(width: 5),
                      TextWidget(
                        text: '${mealPlan.recipeCount} recipes',
                        fontSize: 12,
                        weight: FontWeight.w500,
                        color: Colors.black.withValues(alpha: 0.8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
