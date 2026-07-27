import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/presentation/widgets/course_card_widgets.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:go_router/go_router.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/course/course_bloc.dart';
import '../../config/router.dart';
import '../../core/constants/url_constants.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import '../../data/course_model.dart';
import '../../data/category_model.dart';
import '../modals/filter_modal.dart';
import '../widgets/background_image_widget.dart';

class FilterOptions {
  String? selectedCategory;
  RangeValues? selectedDurationRange;
  bool? wantsCertification;
  String? selectedLanguage;

  FilterOptions({
    this.selectedCategory,
    this.selectedDurationRange,
    this.wantsCertification,
    this.selectedLanguage,
  });

  bool get isAnyFilterActive =>
      selectedCategory != null ||
      selectedDurationRange != null ||
      wantsCertification != null ||
      selectedLanguage != null;

  FilterOptions copyWith({
    String? selectedCategory,
    bool clearCategory = false,
    RangeValues? selectedDurationRange,
    bool clearDuration = false,
    bool? wantsCertification,
    bool clearCertification = false,
    String? selectedLanguage,
    bool clearLanguage = false,
  }) {
    return FilterOptions(
      selectedCategory:
          clearCategory ? null : selectedCategory ?? this.selectedCategory,
      selectedDurationRange: clearDuration
          ? null
          : selectedDurationRange ?? this.selectedDurationRange,
      wantsCertification: clearCertification
          ? null
          : wantsCertification ?? this.wantsCertification,
      selectedLanguage:
          clearLanguage ? null : selectedLanguage ?? this.selectedLanguage,
    );
  }
}

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  List<CategoryModel> _availableFilterCategories = [];
  FilterOptions _activeFilters = FilterOptions();

  final int _uiInitialPageSize = 10;
  final int _uiLoadMoreIncrement = 10;

  final List<String> _staticLanguages = ["English", "Amharic"];
  bool _isUiLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    if (!mounted) return;
    context.read<CategoryBloc>().add(GetFilterCategories());

    log("CourseListScreen: Fetching initial data. PageSizeConfig (initial): $_uiInitialPageSize",
        name: "CourseListScreen");
    context.read<CourseBloc>().add(FetchCourses(
          page: 1,
          pageSizeConfig: _uiInitialPageSize,
          isInitialFetch: true,
          categoryId: _getCategoryIdFromName(_activeFilters.selectedCategory),
          minDuration: _activeFilters.selectedDurationRange?.start.round(),
          maxDuration: _activeFilters.selectedDurationRange?.end.round(),
          isCertificated: _activeFilters.wantsCertification == null
              ? null
              : (_activeFilters.wantsCertification! ? 'yes' : 'no'),
          languageCode: _getLanguageCode(_activeFilters.selectedLanguage),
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

    final courseBloc = context.read<CourseBloc>();
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        courseBloc.canCurrentlyLoadMore &&
        courseBloc.state is! CourseLoading &&
        !_isUiLoadingMore) {
      log("CourseListScreen: Scroll triggered load more.",
          name: "CourseListScreen");
      _triggerLoadMoreCourses();
    }
  }

  String? _getCategoryIdFromName(String? categoryName) {
    if (categoryName == null ||
        categoryName.isEmpty ||
        _availableFilterCategories.isEmpty) return null;
    try {
      final selectedCatModel = _availableFilterCategories
          .firstWhere((cat) => cat.name == categoryName);
      return selectedCatModel.id.isNotEmpty ? selectedCatModel.id : null;
    } catch (e) {
      log("Error finding category ID for name '$categoryName': $e",
          name: "CourseListScreen");
      return null;
    }
  }

  String? _getLanguageCode(String? languageName) {
    if (languageName == null || languageName.isEmpty) {
      return null;
    }
    return languageName.toLowerCase();
  }

  void _triggerLoadMoreCourses() {
    if (!mounted) return;
    final courseBloc = context.read<CourseBloc>();
    if (courseBloc.canCurrentlyLoadMore && !_isUiLoadingMore) {
      setState(() {
        _isUiLoadingMore = true;
      });
      log("CourseListScreen: Triggering 'load more'. PageSizeIncrement: $_uiLoadMoreIncrement",
          name: "CourseListScreen");
      courseBloc.add(FetchCourses(
        page: 1,
        pageSizeConfig: _uiLoadMoreIncrement,
        isInitialFetch: false,
        categoryId: _getCategoryIdFromName(_activeFilters.selectedCategory),
        minDuration: _activeFilters.selectedDurationRange?.start.round(),
        maxDuration: _activeFilters.selectedDurationRange?.end.round(),
        isCertificated: _activeFilters.wantsCertification == null
            ? null
            : (_activeFilters.wantsCertification! ? 'yes' : 'no'),
        languageCode: _getLanguageCode(_activeFilters.selectedLanguage),
      ));
    } else {
      log("CourseListScreen: Load more not triggered. CanLoad: ${courseBloc.canCurrentlyLoadMore}, UILoading: $_isUiLoadingMore",
          name: "CourseListScreen");
    }
  }

  void _applyFiltersAndRefresh(FilterOptions newFilters) {
    if (!mounted) return;
    setState(() {
      _activeFilters = newFilters;
    });
    log("CourseListScreen: Applying filters. PageSizeConfig (initial): $_uiInitialPageSize",
        name: "CourseListScreen");
    context.read<CourseBloc>().add(FetchCourses(
          page: 1,
          pageSizeConfig: _uiInitialPageSize,
          isInitialFetch: true,
          categoryId: _getCategoryIdFromName(_activeFilters.selectedCategory),
          minDuration: _activeFilters.selectedDurationRange?.start.round(),
          maxDuration: _activeFilters.selectedDurationRange?.end.round(),
          isCertificated: _activeFilters.wantsCertification == null
              ? null
              : (_activeFilters.wantsCertification! ? 'yes' : 'no'),
          languageCode: _getLanguageCode(_activeFilters.selectedLanguage),
        ));
  }

  void _showFilterModal() {
    if (!mounted) return;
    final categoryState = BlocProvider.of<CategoryBloc>(context).state;
    bool areCategoriesReady = categoryState is CategorySuccess &&
        _availableFilterCategories.isNotEmpty;
    bool areCategoriesLoading = categoryState is CategoryLoading;

    if (areCategoriesLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Filter options are loading... Please wait.')),
      );
      return;
    }
    if (!areCategoriesReady && !areCategoriesLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Filter options not available. Please try again later.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return FilterModal(
          currentFilters: _activeFilters,
          dummyCategories:
              _availableFilterCategories.map((cat) => cat.name).toList(),
          dummyLanguages: _staticLanguages,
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
        BlocListener<CategoryBloc, CategoryState>(
          listener: (context, categoryState) {
            if (!mounted) return;
            if (categoryState is CategorySuccess) {
              setState(() {
                _availableFilterCategories = categoryState.categories;
              });
              log('Filter Categories updated from CategoryBloc: ${_availableFilterCategories.length}',
                  name: "CourseListScreen");
            } else if (categoryState is CategoryFailure) {
              log('Failed to load filter options: ${categoryState.message}',
                  name: "CourseListScreen", error: categoryState.message);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'Failed to load filter options: ${categoryState.message ?? 'Unknown error'}')),
              );
            }
          },
        ),
        BlocListener<CourseBloc, CourseState>(
          listener: (context, courseState) {
            if (!mounted) return;
            if (_isUiLoadingMore &&
                (courseState is CourseLoaded || courseState is CourseError)) {
              log("CourseListScreen: CourseBloc finished a load more attempt. Resetting _isUiLoadingMore.",
                  name: "CourseListScreen");
              setState(() {
                _isUiLoadingMore = false;
              });
            }
            if (courseState is CourseError) {
              log("CourseListScreen: CourseBloc emitted CourseError: ${courseState.reason}",
                  name: "CourseListScreen", error: courseState.reason);
              app_snackbar.showSnackBar(
                context,
                courseState.reason,
                isError: true,
              );
            }
            if (courseState is CourseLoaded) {
              log("CourseListScreen: CourseBloc emitted CourseLoaded with ${courseState.courses.length} courses. CanLoadMore: ${context.read<CourseBloc>().canCurrentlyLoadMore}",
                  name: "CourseListScreen");
            }
          },
        ),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: _showAppBarTitle
              ? const TextWidget(
                  text: 'Courses',
                  color: Colors.white,
                  fontSize: 20,
                  weight: FontWeight.w600,
                )
              : null,
          backgroundColor: _showAppBarTitle
              ? appBarActiveBackgroundColor
              : Colors.transparent,
          elevation: _showAppBarTitle ? 2.0 : 0.0,
          shadowColor: Colors.black.withValues(alpha: 0.3),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: _showAppBarTitle ? 3.0 : 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_outlined, color: Colors.white),
            onPressed: () => context.goNamed(RouteName.shellHome),
          ),
        ),
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            RefreshIndicator(
              onRefresh: () async {
                if (mounted) {
                  context.read<CategoryBloc>().add(GetFilterCategories());
                  log("CourseListScreen: RefreshIndicator triggered. PageSizeConfig (initial): $_uiInitialPageSize",
                      name: "CourseListScreen");
                  context.read<CourseBloc>().add(FetchCourses(
                        page: 1,
                        pageSizeConfig: _uiInitialPageSize,
                        isInitialFetch: true,
                        categoryId: _getCategoryIdFromName(
                            _activeFilters.selectedCategory),
                        minDuration:
                            _activeFilters.selectedDurationRange?.start.round(),
                        maxDuration:
                            _activeFilters.selectedDurationRange?.end.round(),
                        isCertificated:
                            _activeFilters.wantsCertification == null
                                ? null
                                : (_activeFilters.wantsCertification!
                                    ? 'yes'
                                    : 'no'),
                        languageCode:
                            _getLanguageCode(_activeFilters.selectedLanguage),
                      ));
                }
              },
              color: ColorName.primaryColor,
              backgroundColor: ColorName.darkColor,
              child: BlocBuilder<CourseBloc, CourseState>(
                builder: (context, courseState) {
                  List<Course> coursesToDisplay = [];
                  bool showPageLoader = false;

                  if (courseState is CourseInitial) {
                    showPageLoader = true;
                  } else if (courseState is CourseLoading) {
                    if (!_isUiLoadingMore) {
                      final blocCurrentState = context.read<CourseBloc>().state;
                      if (blocCurrentState is CourseLoaded &&
                          blocCurrentState.courses.isEmpty) {
                        showPageLoader = true;
                      } else if (blocCurrentState is! CourseLoaded) {
                        showPageLoader = true;
                      }
                    }
                  }

                  if (courseState is CourseLoaded) {
                    coursesToDisplay = courseState.courses;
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
                                      text: 'Courses',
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
                            icon: Icon(Icons.filter_list,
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
                              textStyle: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                      if (showPageLoader && coursesToDisplay.isEmpty)
                        const SliverFillRemaining(
                          child: Center(
                              child: CircularProgressIndicator(
                                  color: ColorName.primaryColor)),
                        )
                      else if (courseState is CourseError &&
                          coursesToDisplay.isEmpty)
                        SliverFillRemaining(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: courseState.reason ??
                                    'Failed to load courses. Pull to refresh.',
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else if (coursesToDisplay.isEmpty &&
                          courseState is! CourseLoading &&
                          !_isUiLoadingMore)
                        SliverFillRemaining(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: _activeFilters.isAnyFilterActive
                                    ? 'No courses match your current filters.'
                                    : 'No courses available yet. Pull to refresh.',
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.all(12.0),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 12.0,
                              mainAxisSpacing: 12.0,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext context, int index) {
                                final course = coursesToDisplay[index];
                                return CourseCardWidgets(
                                  imagePath: course.thumbnail.startsWith('http')
                                      ? course.thumbnail
                                      : '$domain/media/course/thumbnail/${course.thumbnail}',
                                  title: course.title,
                                  categoryName: course.categoryName,
                                  durationInMinutes: course.totalDuration,
                                  overview: course.overview,
                                  lessonCount: course.lessonCount,
                                  onTab: () {
                                    context.pushNamed(
                                      RouteName.courseDetail,
                                      pathParameters: {
                                        'courseId': course.id.toString()
                                      },
                                    );
                                  },
                                );
                              },
                              childCount: coursesToDisplay.length,
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Builder(builder: (sliverContext) {
                          final courseBlocInstance =
                              sliverContext.read<CourseBloc>();
                          bool canShowLoadMoreButton =
                              courseBlocInstance.canCurrentlyLoadMore &&
                                  coursesToDisplay.isNotEmpty &&
                                  courseState is! CourseLoading &&
                                  !_isUiLoadingMore;

                          if (_isUiLoadingMore && coursesToDisplay.isNotEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(
                                    color: ColorName.primaryColor),
                              ),
                            );
                          } else if (canShowLoadMoreButton) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: ElevatedButton.icon(
                                  icon: Icon(Icons.downloading_outlined,
                                      color: ColorName.darkColor),
                                  label: TextWidget(
                                    text: 'Load More',
                                    color: ColorName.darkColor,
                                    weight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  onPressed: _triggerLoadMoreCourses,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ColorName.primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                  ),
                                ),
                              ),
                            );
                          } else if (coursesToDisplay.isNotEmpty &&
                              !courseBlocInstance.canCurrentlyLoadMore) {
                            return SizedBox(
                              height: 40,
                              child: Center(
                                child: TextWidget(
                                  text:
                                      "You've reached the end! No more course available.",
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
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
}
