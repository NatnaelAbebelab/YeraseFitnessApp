import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../bloc/course/course_detail_bloc.dart';

import '../../config/router.dart';
import '../../core/settings/settings.dart';
import '../../data/course_detail_model.dart';
import '../../data/course_model.dart';
import '../../data/lessons_model.dart';
import '../../data/meal_plan_model.dart';
import '../../data/subscription_models.dart';

import '../widgets/button_widget.dart';
import '../widgets/course_related_meal_plans.dart';
import '../widgets/lesson_accordion_item.dart';
import '../widgets/vimeo_player_placeholder.dart';
import '../../core/constants/url_constants.dart';

enum UserCourseAccessStatus {
  noSubscription,
  subscribedNoCourseAccess,
  fullAccess,
}

class CourseDetailScreen extends StatefulWidget {
  final String courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  bool _canShowMealPlans = false;
  Course? _course;
  CourseDetail? _courseDetailObject;

  UserCourseAccessStatus _userAccessStatus = UserCourseAccessStatus.fullAccess;
  bool _isLoadingScreen = true;
  String _errorMessageForUI = "Loading details...";

  int _expandedLessonIndex = 0;

  String? _fetchedDataForUserId;
  bool _isUserProfileFetchAttempted = false;

  bool _isAuthLogicProcessing = true;
  bool _isSubscriptionBlocLoading = true;
  SubscriptionDetail? _tempActiveSubscriptionDetailFromBloc;
  String _subscriptionBlocError = '';

  bool _isCourseBlocLoading = true;
  CourseDetail? _tempCourseDetailFromBloc;
  String _courseBlocError = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initiateDataFetchingSequence();
      }
    });
  }

  Future<void> _initiateDataFetchingSequence() async {
    if (!mounted) return;
    log("[CourseDetailScreen] Initiating data fetching sequence...",
        name: "CourseDetailScreen");

    setState(() {
      _isLoadingScreen = true;
      _isAuthLogicProcessing = true;
      _errorMessageForUI = "Verifying user session...";
      _tempActiveSubscriptionDetailFromBloc = null;
      _tempCourseDetailFromBloc = null;
      _subscriptionBlocError = '';
      _courseBlocError = '';
      _isSubscriptionBlocLoading = true;
      _isCourseBlocLoading = true;
    });

    final authState = BlocProvider.of<AuthBloc>(context, listen: false).state;
    if (authState is UserProfileLoaded) {
      final userIdFromProfile = authState.userProfile.userId.toString();
      if (userIdFromProfile.isNotEmpty) {
        log("[CourseDetailScreen] User profile already loaded. UserID: $userIdFromProfile.",
            name: "CourseDetailScreen");
        _dispatchSubscriptionAndCourseFetches(userIdFromProfile);
        return;
      }
    }

    if (!_isUserProfileFetchAttempted) {
      setState(() => _isUserProfileFetchAttempted = true);
      String? emailToFetchProfile = await Settings.getUserEmail();
      if (emailToFetchProfile != null && emailToFetchProfile.isNotEmpty) {
        log("[CourseDetailScreen] Email from Settings: $emailToFetchProfile. Dispatching FetchUserProfile.",
            name: "CourseDetailScreen");
        context
            .read<AuthBloc>()
            .add(FetchUserProfile(email: emailToFetchProfile));
      } else {
        log("[CourseDetailScreen] Error: User email NOT found.",
            name: "CourseDetailScreen");
        setState(() {
          _isAuthLogicProcessing = false;
          _isLoadingScreen = false;
          _userAccessStatus = UserCourseAccessStatus.noSubscription;
          _errorMessageForUI = "User session error. Please log in again.";
        });
      }
    } else {
      if (authState is! UserProfileLoading && authState is! UserProfileLoaded) {
        log("[CourseDetailScreen] Profile fetch previously attempted but no UserProfileLoaded. AuthState: $authState",
            name: "CourseDetailScreen");
        setState(() {
          _isAuthLogicProcessing = false;
          _isLoadingScreen = false;
          _userAccessStatus = UserCourseAccessStatus.noSubscription;
          _errorMessageForUI =
              "Could not retrieve user details for subscription check.";
        });
      }
    }
  }

  void _dispatchSubscriptionAndCourseFetches(String userId) {
    if (!mounted) return;
    if (_fetchedDataForUserId == userId &&
        _courseDetailObject?.id == widget.courseId &&
        !_isSubscriptionBlocLoading &&
        !_isCourseBlocLoading) {
      log("[CourseDetailScreen] Data already loaded for user $userId and course ${widget.courseId}.",
          name: "CourseDetailScreen");
      if (_isLoadingScreen) setState(() => _isLoadingScreen = false);
      return;
    }

    log("[CourseDetailScreen] Dispatching fetches for UserID: $userId, CourseID: ${widget.courseId}",
        name: "CourseDetailScreen");
    _fetchedDataForUserId = userId;

    setState(() {
      _isAuthLogicProcessing = false;
      _isSubscriptionBlocLoading = true;
      _isCourseBlocLoading = true;
      if (!_isLoadingScreen) _isLoadingScreen = true;
      _errorMessageForUI = "Loading details...";
      _tempActiveSubscriptionDetailFromBloc = null;
      _tempCourseDetailFromBloc = null;
      _subscriptionBlocError = '';
      _courseBlocError = '';
    });

    context
        .read<SubscriptionBloc>()
        .add(FetchUserActiveSubscription(userId: userId));
    context
        .read<CourseDetailBloc>()
        .add(FetchCourseDetail(courseId: widget.courseId));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final double scrollThreshold = 200.0;
    if (_scrollController.offset > scrollThreshold && !_showAppBarTitle) {
      setState(() => _showAppBarTitle = true);
    } else if (_scrollController.offset <= scrollThreshold &&
        _showAppBarTitle) {
      setState(() => _showAppBarTitle = false);
    }
  }

  void _processDataAndDetermineAccess() {
    if (!mounted) return;

    if (_isAuthLogicProcessing) {
      log("[CourseDetailScreen] Processing: Still waiting for Auth.",
          name: "CourseDetailScreen");
      if (!_isLoadingScreen) setState(() => _isLoadingScreen = true);
      _errorMessageForUI = "Verifying user...";
      return;
    }

    if (_isSubscriptionBlocLoading || _isCourseBlocLoading) {
      log("[CourseDetailScreen] Processing: Awaiting data. SubL: $_isSubscriptionBlocLoading, CourseL: $_isCourseBlocLoading",
          name: "CourseDetailScreen");
      if (!_isLoadingScreen) setState(() => _isLoadingScreen = true);
      _errorMessageForUI = _isSubscriptionBlocLoading
          ? "Loading subscription..."
          : "Loading course details...";
      return;
    }

    log("[CourseDetailScreen] Processing: All BLoCs done. SubData: ${_tempActiveSubscriptionDetailFromBloc != null}, CourseDetailData: ${_tempCourseDetailFromBloc != null}",
        name: "CourseDetailScreen");
    log("[CourseDetailScreen] Errors: SubError: '$_subscriptionBlocError', CourseError: '$_courseBlocError'",
        name: "CourseDetailScreen");

    _courseDetailObject = _tempCourseDetailFromBloc;
    _course = _courseDetailObject?.toCourse();

    if (_tempActiveSubscriptionDetailFromBloc == null) {
      log("[CourseDetailScreen] Decision: No active/confirmed subscription OR subscription error. Error: '$_subscriptionBlocError'",
          name: "CourseDetailScreen");
      _userAccessStatus = UserCourseAccessStatus.noSubscription;
      if (_subscriptionBlocError
              .toLowerCase()
              .contains("no active subscription") ||
          _subscriptionBlocError.toLowerCase().contains("not subscribed")) {
        _errorMessageForUI =
            "No subscription found. Please subscribe to access courses.";
      } else {
        _errorMessageForUI = _subscriptionBlocError.isNotEmpty
            ? _subscriptionBlocError
            : "No active subscription. Please subscribe.";
      }

      if (_course == null && _courseBlocError.isNotEmpty) {
        _errorMessageForUI =
            "${_errorMessageForUI.endsWith('.') ? _errorMessageForUI.substring(0, _errorMessageForUI.length - 1) : _errorMessageForUI}, and course details failed: $_courseBlocError";
      } else if (_course == null &&
          _courseBlocError.isEmpty &&
          _courseDetailObject == null) {
        _errorMessageForUI =
            "${_errorMessageForUI.endsWith('.') ? _errorMessageForUI.substring(0, _errorMessageForUI.length - 1) : _errorMessageForUI}, and course details are also unavailable.";
      }
    } else {
      final bool isSubscriptionActiveOrConfirmed =
          _tempActiveSubscriptionDetailFromBloc!.status.toLowerCase() ==
                  'confirmed' ||
              _tempActiveSubscriptionDetailFromBloc!.status.toLowerCase() ==
                  'active' ||
              _tempActiveSubscriptionDetailFromBloc!.status.toLowerCase() ==
                  'approved';

      if (isSubscriptionActiveOrConfirmed) {
        bool packageCoversCourses =
            _tempActiveSubscriptionDetailFromBloc!.package.entity.any((e) {
          final entityLower = e.trim().toLowerCase();
          if (entityLower == 'course' || entityLower == 'courses') return true;
          if (entityLower.contains(',')) {
            return entityLower
                    .split(',')
                    .map((s) => s.trim().toLowerCase())
                    .contains('course') ||
                entityLower
                    .split(',')
                    .map((s) => s.trim().toLowerCase())
                    .contains('courses');
          }
          return false;
        });

        log('[CourseDetailScreen] Decision: Sub Status: "${_tempActiveSubscriptionDetailFromBloc!.status}", Package: "${_tempActiveSubscriptionDetailFromBloc!.package.name}", Entities: ${_tempActiveSubscriptionDetailFromBloc!.package.entity}, CoversCourses: $packageCoversCourses',
            name: "CourseDetailScreen");

        if (packageCoversCourses) {
          _userAccessStatus = UserCourseAccessStatus.fullAccess;
          _errorMessageForUI = '';

          if (_course != null && _course!.lessons.isNotEmpty) {
            final firstLesson = _course!.lessons.first;
            if (!firstLesson.isLocked) {
              _expandedLessonIndex = 0;
            } else {
              _expandedLessonIndex = -1;
            }
          } else {
            _expandedLessonIndex = -1;
          }

          if (_course == null && _courseBlocError.isNotEmpty) {
            _errorMessageForUI =
                "Access to courses granted, but these course details failed: $_courseBlocError";
          } else if (_course == null &&
              _courseBlocError.isEmpty &&
              _courseDetailObject == null) {
            _errorMessageForUI =
                "Access to courses granted, but these course details are unavailable.";
          }
        } else {
          _userAccessStatus = UserCourseAccessStatus.subscribedNoCourseAccess;
          _errorMessageForUI =
              "Your current subscription package ('${_tempActiveSubscriptionDetailFromBloc!.package.name}') does not include access to courses. Please upgrade your package to view lessons.";
          if (_course == null && _courseBlocError.isNotEmpty) {
            _errorMessageForUI +=
                "\nAlso, course details failed: $_courseBlocError";
          } else if (_course == null &&
              _courseBlocError.isEmpty &&
              _courseDetailObject == null) {
            _errorMessageForUI += "\nCourse details are also unavailable.";
          }
        }
      } else {
        _userAccessStatus = UserCourseAccessStatus.subscribedNoCourseAccess;
        final subStatusLower =
            _tempActiveSubscriptionDetailFromBloc!.status.toLowerCase();
        final packageName = _tempActiveSubscriptionDetailFromBloc!.package.name;

        if (subStatusLower == 'new' || subStatusLower == 'pending') {
          _errorMessageForUI =
              "Your subscription payment for the '${capitalizeWords(packageName)}' package is currently under review. Access to lessons will be available once your payment is confirmed.";
        } else {
          _errorMessageForUI =
              "Your subscription for the '${capitalizeWords(packageName)}' package is currently '${capitalizeWords(subStatusLower)}'. Access to courses requires an active and confirmed subscription.";
        }

        if (_course == null && _courseBlocError.isNotEmpty) {
          _errorMessageForUI +=
              "\nAdditionally, loading course details failed: $_courseBlocError";
        } else if (_course == null &&
            _courseBlocError.isEmpty &&
            _courseDetailObject == null) {
          _errorMessageForUI +=
              "\nAdditionally, course details are currently unavailable.";
        }
      }
    }

    _canShowMealPlans = false;
    if (_userAccessStatus == UserCourseAccessStatus.fullAccess &&
        _tempActiveSubscriptionDetailFromBloc != null) {
      bool packageCoversMealPlans =
          _tempActiveSubscriptionDetailFromBloc!.package.entity.any((e) {
        final entityLower = e.trim().toLowerCase();
        if (entityLower == 'meal plan' ||
            entityLower == 'mealplan' ||
            entityLower == 'meal plans') {
          return true;
        }
        if (entityLower.contains(',')) {
          return entityLower.split(',').map((s) => s.trim().toLowerCase()).any(
              (splitEntity) =>
                  splitEntity == 'meal plan' ||
                  splitEntity == 'mealplan' ||
                  splitEntity == 'meal plans');
        }
        return false;
      });
      if (packageCoversMealPlans) {
        _canShowMealPlans = true;
      }
    }

    setState(() => _isLoadingScreen = false);
  }

  String _formatDuration(int totalMinutes) {
    if (totalMinutes <= 0) return '0';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) {
            if (current is UserProfileLoaded) {
              final currentUserId = current.userProfile.userId.toString();
              return currentUserId.isNotEmpty &&
                  (currentUserId != _fetchedDataForUserId ||
                      _fetchedDataForUserId == null);
            }
            return (current is LogoutSuccess || current is AuthStateInitial) &&
                _fetchedDataForUserId != null;
          },
          listener: (context, authState) {
            log("[AuthBloc Listener] State: $authState. FetchedUID: $_fetchedDataForUserId",
                name: "CourseDetailScreen");
            if (authState is UserProfileLoaded) {
              final userIdFromProfile = authState.userProfile.userId.toString();
              if (userIdFromProfile.isNotEmpty) {
                if (_fetchedDataForUserId != userIdFromProfile) {
                  _dispatchSubscriptionAndCourseFetches(userIdFromProfile);
                } else {
                  log("[AuthBloc Listener] UserProfileLoaded for same user $_fetchedDataForUserId.",
                      name: "CourseDetailScreen");
                  if (mounted &&
                      !(_isSubscriptionBlocLoading || _isCourseBlocLoading)) {
                    _isAuthLogicProcessing = false;
                    _processDataAndDetermineAccess();
                  }
                }
              } else {
                log("[AuthBloc Listener] UserProfileLoaded but UserID is empty.",
                    name: "CourseDetailScreen");
                if (mounted) {
                  setState(() {
                    _isAuthLogicProcessing = false;
                    _isLoadingScreen = false;
                    _userAccessStatus = UserCourseAccessStatus.noSubscription;
                    _errorMessageForUI = "User profile error.";
                    _fetchedDataForUserId = null;
                  });
                }
              }
            } else if (authState is LogoutSuccess ||
                authState is AuthStateInitial) {
              log("[AuthBloc Listener] User logged out/auth reset.",
                  name: "CourseDetailScreen");
              if (mounted) {
                setState(() {
                  _fetchedDataForUserId = null;
                  _isAuthLogicProcessing = false;
                  _isLoadingScreen = false;
                  _userAccessStatus = UserCourseAccessStatus.noSubscription;
                  _errorMessageForUI = "Please login.";
                  _courseDetailObject = null;
                  _tempCourseDetailFromBloc = null;
                  _course = null;
                  _tempActiveSubscriptionDetailFromBloc = null;
                  _isUserProfileFetchAttempted = false;
                });
              }
            } else if (authState is UserProfileError &&
                _isUserProfileFetchAttempted) {
              log("[AuthBloc Listener] UserProfileError: ${authState.message}",
                  name: "CourseDetailScreen");
              if (mounted) {
                setState(() {
                  _isAuthLogicProcessing = false;
                  _isLoadingScreen = false;
                  _userAccessStatus = UserCourseAccessStatus.noSubscription;
                  _errorMessageForUI =
                      "Error fetching profile: ${authState.message}";
                  _fetchedDataForUserId = null;
                });
              }
            } else if (authState is UserProfileLoading) {
              log("[AuthBloc Listener] UserProfileLoading.",
                  name: "CourseDetailScreen");
              if (mounted && !_isLoadingScreen) {
                setState(() {
                  _isLoadingScreen = true;
                  _isAuthLogicProcessing = true;
                  _errorMessageForUI = "Fetching user profile...";
                });
              }
            }
          },
        ),
        BlocListener<SubscriptionBloc, SubscriptionState>(
          listener: (context, state) {
            log("SubscriptionBloc State: $state", name: "CourseDetailScreen");
            _isSubscriptionBlocLoading = state is SubscriptionLoading;

            if (state is UserSubscriptionLoaded) {
              _tempActiveSubscriptionDetailFromBloc = state.subscriptionDetail;

              final statusLower = state.subscriptionDetail.status.toLowerCase();
              if (statusLower == 'confirmed' ||
                  statusLower == 'active' ||
                  statusLower == 'approved') {
                _subscriptionBlocError = '';
              } else {
                _subscriptionBlocError =
                    "Subscription (Package: ${state.subscriptionDetail.package.name}) is $statusLower.";
              }
            } else if (state is NotSubscribed) {
              _tempActiveSubscriptionDetailFromBloc = null;
              _subscriptionBlocError =
                  state.message ?? "No active subscription.";
            } else if (state is SubscriptionError) {
              _tempActiveSubscriptionDetailFromBloc = null;
              _subscriptionBlocError = state.message;
            }

            if (!_isSubscriptionBlocLoading && mounted) {
              _processDataAndDetermineAccess();
            } else if (_isSubscriptionBlocLoading &&
                mounted &&
                !_isLoadingScreen) {
              setState(() => _isLoadingScreen = true);
            }
          },
        ),
        BlocListener<CourseDetailBloc, CourseDetailState>(
          listener: (context, state) {
            log("CourseDetailBloc State: $state", name: "CourseDetailScreen");
            _isCourseBlocLoading = state is CourseDetailLoading;

            if (state is CourseDetailLoaded) {
              _tempCourseDetailFromBloc = state.courseDetail;
              _courseBlocError = '';
            } else if (state is CourseDetailError) {
              _tempCourseDetailFromBloc = null;
              _courseBlocError = state.reason;
            }

            if (!_isCourseBlocLoading && mounted) {
              _processDataAndDetermineAccess();
            } else if (_isCourseBlocLoading && mounted && !_isLoadingScreen) {
              setState(() => _isLoadingScreen = true);
            }
          },
        ),
      ],
      child: _buildMainUI(context),
    );
  }

  Widget _buildMainUI(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double headerImageHeight = screenWidth * 0.6;
    final double vimeoOverlap = 50;
    final Color appBarActiveBackgroundColor =
        ColorName.darkColor.withValues(alpha: 0.9);

    if (_isLoadingScreen) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Stack(
          children: [
            BackgroundImageWidget(),
            Center(
                child:
                    CircularProgressIndicator(color: ColorName.primaryColor)),
          ],
        ),
      );
    }

    if (_course == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: TextWidget(text: "Error", color: Colors.white),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop()),
        ),
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            Center(
                child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextWidget(
                  text: _errorMessageForUI.isNotEmpty &&
                          _errorMessageForUI != "Loading details..."
                      ? _errorMessageForUI
                      : "Could not load course content.",
                  color: Colors.white,
                  textAlign: TextAlign.center),
            )),
          ],
        ),
      );
    }

    final List<Lesson> lessonsToDisplay =
        _course!.lessons.isNotEmpty ? _course!.lessons : _course!.lessons;

    final List<MealPlan> courseMealPlans = _courseDetailObject!.mealPlans;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: _showAppBarTitle
            ? TextWidget(
                text: _course!.title,
                color: Colors.white,
                fontSize: 18,
                weight: FontWeight.w600,
                overflow: TextOverflow.ellipsis)
            : null,
        backgroundColor:
            _showAppBarTitle ? appBarActiveBackgroundColor : Colors.transparent,
        elevation: _showAppBarTitle ? 2.0 : 0.0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          CustomScrollView(
            controller: _scrollController,
            slivers: <Widget>[
              SliverAppBar(
                expandedHeight:
                    headerImageHeight - MediaQuery.of(context).padding.top,
                floating: false,
                pinned: false,
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        _course!.thumbnail.startsWith('http')
                            ? _course!.thumbnail
                            : getCourseThumbnailUrl + _course!.thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey[800],
                            child: Icon(Icons.broken_image,
                                color: Colors.grey[600], size: 50)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.6),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.6)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                      if (!_showAppBarTitle)
                        Positioned(
                          bottom: vimeoOverlap + 20,
                          left: 16,
                          right: 16,
                          child: AnimatedOpacity(
                            opacity: _showAppBarTitle ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            child: TextWidget(
                              text: _course!.title,
                              color: Colors.white,
                              fontSize: 28,
                              weight: FontWeight.bold,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              shadows: [
                                Shadow(
                                    blurRadius: 5.0,
                                    color: Colors.black.withValues(alpha: 0.7),
                                    offset: const Offset(1, 1))
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: Offset(0, -vimeoOverlap),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Material(
                      elevation: 6.0,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: VimeoPlayerPlaceholder(
                        videoUrlOrId: _course!.intro,
                        showOverlayPlayButtonInitially: true,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 0, 16.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                              child: _buildDetailItem(Icons.category_outlined,
                                  "Category", _course!.categoryName)),
                          const SizedBox(width: 16),
                          Expanded(
                              child: _buildDetailItem(
                                  Icons.list_alt_outlined,
                                  "Lessons",
                                  "${_course!.lessonCount} Lessons")),
                          const SizedBox(width: 16),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildDetailItem(Icons.timer_outlined, "Duration",
                          _formatDuration(_course!.totalDuration)),
                      const SizedBox(height: 20),
                      TextWidget(
                          text: "Overview",
                          color: ColorName.primaryColor,
                          fontSize: 20,
                          weight: FontWeight.bold),
                      const SizedBox(height: 8),
                      TextWidget(
                          text: _course!.overview,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 15),
                      const SizedBox(height: 20),
                      TextWidget(
                          text: "Description",
                          color: ColorName.primaryColor,
                          fontSize: 20,
                          weight: FontWeight.bold),
                      const SizedBox(height: 8),
                      TextWidget(
                          text: _course!.description,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 15),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate(
                  _buildLessonsOrPrompt(lessonsToDisplay),
                ),
              ),
              if (_canShowMealPlans &&
                  _userAccessStatus == UserCourseAccessStatus.fullAccess &&
                  courseMealPlans.isNotEmpty)
                SliverToBoxAdapter(
                  child: MealPlansSectionWidget(mealPlans: courseMealPlans),
                ),
              SliverToBoxAdapter(child: const SizedBox(height: 30)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon,
            color: ColorName.primaryColor.withValues(alpha: 0.8), size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(text: label, color: Colors.white70, fontSize: 13),
              const SizedBox(height: 2),
              TextWidget(
                  text: value,
                  color: Colors.white,
                  fontSize: 16,
                  weight: FontWeight.w500),
            ],
          ),
        )
      ],
    );
  }

  List<Widget> _buildLessonsOrPrompt(List<Lesson> lessons) {
    log("[UI] Building lessons/prompt. AccessStatus: $_userAccessStatus. Lesson count: ${lessons.length}. ErrorMsg: $_errorMessageForUI",
        name: "CourseDetailScreen");

    switch (_userAccessStatus) {
      case UserCourseAccessStatus.fullAccess:
        if (_course == null || lessons.isEmpty) {
          return [
            Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                    child: TextWidget(
                        text: "No lessons available for this course yet.",
                        color: Colors.white70)))
          ];
        }
        return [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: TextWidget(
                text: "Course Lessons",
                color: ColorName.primaryColor,
                fontSize: 22,
                weight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: ExpansionPanelList(
                elevation: 0,
                expandedHeaderPadding: EdgeInsets.zero,
                dividerColor: Colors.transparent,
                animationDuration: const Duration(milliseconds: 300),
                expandIconColor: ColorName.primaryColor,
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    _expandedLessonIndex =
                        _expandedLessonIndex == index ? -1 : index;
                  });
                },
                children: lessons.asMap().entries.map<ExpansionPanel>((entry) {
                  int idx = entry.key;
                  Lesson lesson = entry.value;
                  bool isActuallyLocked = lesson.isLocked;

                  return ExpansionPanel(
                    canTapOnHeader: !isActuallyLocked,
                    backgroundColor: Colors.transparent,
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 0),
                        title: TextWidget(
                            text: lesson.title,
                            color: isActuallyLocked
                                ? Colors.white54
                                : Colors.white,
                            fontSize: 18,
                            weight: FontWeight.w600),
                        leading: Icon(
                          isActuallyLocked
                              ? Icons.lock_outline
                              : Icons.play_circle_outline,
                          color: isActuallyLocked
                              ? Colors.white54
                              : ColorName.primaryColor.withValues(alpha: 0.8),
                          size: 28,
                        ),
                        subtitle: TextWidget(
                            text: _formatDuration(lesson.durationInMinutes),
                            color: isActuallyLocked
                                ? Colors.white38
                                : Colors.white70,
                            fontSize: 13),
                        onTap: isActuallyLocked
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: TextWidget(
                                          text: "'${lesson.title}' is locked.",
                                          color: ColorName.darkColor),
                                      backgroundColor: ColorName.primaryColor),
                                );
                              }
                            : null,
                      );
                    },
                    body: isActuallyLocked
                        ? Container(
                            padding: const EdgeInsets.all(16.0),
                            alignment: Alignment.center,
                            child: TextWidget(
                                text: "This lesson is locked.",
                                color: Colors.white70),
                          )
                        : LessonAccordionItem(lesson: lesson),
                    isExpanded:
                        !isActuallyLocked && _expandedLessonIndex == idx,
                  );
                }).toList(),
              ),
            ),
          ),
        ];

      case UserCourseAccessStatus.subscribedNoCourseAccess:
        String title;
        String buttonText;
        VoidCallback onPressedAction;

        bool isReviewStatus =
            _tempActiveSubscriptionDetailFromBloc?.status.toLowerCase() ==
                    'new' ||
                _tempActiveSubscriptionDetailFromBloc?.status.toLowerCase() ==
                    'pending';
        bool packageDoesNotCoverCourse = !isReviewStatus &&
            _tempActiveSubscriptionDetailFromBloc != null &&
            !_tempActiveSubscriptionDetailFromBloc!.package.entity.any((e) {
              final entityLower = e.trim().toLowerCase();
              if (entityLower == 'course' || entityLower == 'courses') {
                return true;
              }
              if (entityLower.contains(',')) {
                return entityLower
                        .split(',')
                        .map((s) => s.trim().toLowerCase())
                        .contains('course') ||
                    entityLower
                        .split(',')
                        .map((s) => s.trim().toLowerCase())
                        .contains('courses');
              }
              return false;
            });

        if (isReviewStatus) {
          title = "Subscription Under Review";
          buttonText = "Check Status";
          onPressedAction = () {
            log("User clicked 'Check Status' for pending course access. Navigating to subscription details.",
                name: "CourseDetailScreen");
            context.pushNamed(RouteName.subscriptionDetail);
          };
        } else if (packageDoesNotCoverCourse) {
          title = "Upgrade Required";
          buttonText = "Upgrade Package";
          onPressedAction = () {
            log("User clicked 'Upgrade Package' for course access. Navigating to subscription details.",
                name: "CourseDetailScreen");
            context.pushNamed(RouteName.subscriptionDetail);
          };
        } else {
          title = "Subscription Issue";
          buttonText = "View Subscription";
          onPressedAction = () {
            log("User clicked 'View Subscription' for course access due to other status. Navigating to subscription details.",
                name: "CourseDetailScreen");
            context.pushNamed(RouteName.subscriptionDetail);
          };
        }

        return [
          _buildSubscriptionPrompt(
            title: title,
            message: _errorMessageForUI,
            buttonText: buttonText,
            onPressed: onPressedAction,
          )
        ];

      case UserCourseAccessStatus.noSubscription:
        return [
          _buildSubscriptionPrompt(
            title: "Subscription Required",
            message: _errorMessageForUI,
            buttonText: "View Subscription Plans",
            onPressed: () {
              context.pushNamed(RouteName.packages);
            },
          )
        ];
    }
  }

  Widget _buildSubscriptionPrompt({
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: ColorName.darkColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: ColorName.primaryColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded,
              color: ColorName.primaryColor, size: 40),
          const SizedBox(height: 16),
          TextWidget(
            text: title,
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          TextWidget(
            text: message,
            color: Colors.white70,
            fontSize: 15,
            textAlign: TextAlign.center,
          ),
          if (buttonText != null && onPressed != null) ...[
            const SizedBox(height: 24),
            ButtonWidget(
              onPressed: onPressed,
              backgroundColor: ColorName.primaryColor,
              text: buttonText,
              textColor: ColorName.darkColor,
              child: TextWidget(
                text: buttonText,
                color: ColorName.darkColor,
              ),
            )
          ]
        ],
      ),
    );
  }
}
