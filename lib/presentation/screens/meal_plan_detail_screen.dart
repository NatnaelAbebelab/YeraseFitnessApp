import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/meal-plans/meal_plan_detail_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';

import '../../config/router.dart';
import '../../core/settings/settings.dart';
import '../../data/meal_plan_detail_model.dart';
import '../../data/meal_plan_model.dart';
import '../../data/recipe_model.dart';
import '../../data/subscription_models.dart';

import '../widgets/background_image_widget.dart';
import '../widgets/button_widget.dart';
import '../widgets/vimeo_player_placeholder.dart';
import '../../core/constants/url_constants.dart';

enum UserMealPlanAccessStatus {
  noSubscription,
  subscribedNoMealPlanAccess,
  contentLockedByApi,
  fullAccess,
}

class MealPlanDetailScreen extends StatefulWidget {
  final String mealPlanId;

  const MealPlanDetailScreen({super.key, required this.mealPlanId});

  @override
  State<MealPlanDetailScreen> createState() => _MealPlanDetailScreenState();
}

class _MealPlanDetailScreenState extends State<MealPlanDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;

  MealPlan? _mealPlanForUI;
  MealPlanDetail? _mealPlanDetailObject;

  UserMealPlanAccessStatus _userAccessStatus =
      UserMealPlanAccessStatus.fullAccess;
  bool _isLoadingScreen = true;
  String _errorMessageForUI = "Loading meal plan...";

  int _expandedRecipeIndex = -1;

  String? _fetchedDataForUserId;
  bool _isUserProfileFetchAttempted = false;

  bool _isAuthLogicProcessing = true;
  bool _isSubscriptionBlocLoading = true;
  bool _isMealPlanDetailBlocLoading = true;

  SubscriptionDetail? _tempActiveSubscriptionDetailFromBloc;
  String _subscriptionBlocError = '';
  MealPlanDetail? _tempMealPlanDetailFromBloc;
  String _mealPlanDetailBlocError = '';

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
    log("[MealPlanDetailScreen] Initiating data fetching sequence...",
        name: "MealPlanDetailScreen");

    setState(() {
      _isLoadingScreen = true;
      _isAuthLogicProcessing = true;
      _errorMessageForUI = "Verifying user session...";
      _tempActiveSubscriptionDetailFromBloc = null;
      _tempMealPlanDetailFromBloc = null;
      _subscriptionBlocError = '';
      _mealPlanDetailBlocError = '';
      _isSubscriptionBlocLoading = true;
      _isMealPlanDetailBlocLoading = true;
    });

    final authState = BlocProvider.of<AuthBloc>(context, listen: false).state;
    if (authState is UserProfileLoaded) {
      final userIdFromProfile = authState.userProfile.userId.toString();
      if (userIdFromProfile.isNotEmpty) {
        log("[MealPlanDetailScreen] User profile already loaded. UserID: $userIdFromProfile.",
            name: "MealPlanDetailScreen");
        _dispatchSubscriptionAndMealPlanFetches(userIdFromProfile);
        return;
      }
    }

    if (!_isUserProfileFetchAttempted) {
      setState(() => _isUserProfileFetchAttempted = true);
      String? emailToFetchProfile = await Settings.getUserEmail();
      if (emailToFetchProfile != null && emailToFetchProfile.isNotEmpty) {
        context
            .read<AuthBloc>()
            .add(FetchUserProfile(email: emailToFetchProfile));
      } else {
        log("[MealPlanDetailScreen] Error: User email NOT found in Settings.",
            name: "MealPlanDetailScreen");
        if (mounted) {
          setState(() {
            _isAuthLogicProcessing = false;
            _isLoadingScreen = false;
            _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
            _errorMessageForUI = "User session error. Please log in again.";
          });
        }
      }
    } else {
      if (authState is! UserProfileLoading && authState is! UserProfileLoaded) {
        log("[MealPlanDetailScreen] Profile fetch previously attempted but no UserProfileLoaded. AuthState: $authState",
            name: "MealPlanDetailScreen");
        if (mounted) {
          setState(() {
            _isAuthLogicProcessing = false;
            _isLoadingScreen = false;
            _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
            _errorMessageForUI =
                "Could not retrieve user details for subscription check.";
          });
        }
      }
    }
  }

  void _dispatchSubscriptionAndMealPlanFetches(String userId) {
    if (!mounted) return;

    if (_fetchedDataForUserId == userId &&
        _mealPlanDetailObject?.mealPlanInfo.id == widget.mealPlanId &&
        !_isSubscriptionBlocLoading &&
        !_isMealPlanDetailBlocLoading) {
      log("[MealPlanDetailScreen] Data already loaded for user $userId and meal plan ${widget.mealPlanId}.",
          name: "MealPlanDetailScreen");
      if (_isLoadingScreen && mounted) setState(() => _isLoadingScreen = false);
      return;
    }

    log("[MealPlanDetailScreen] Dispatching fetches for UserID: $userId, MealPlanID: ${widget.mealPlanId}",
        name: "MealPlanDetailScreen");
    _fetchedDataForUserId = userId;

    if (mounted) {
      setState(() {
        _isAuthLogicProcessing = false;
        _isSubscriptionBlocLoading = true;
        _isMealPlanDetailBlocLoading = true;
        if (!_isLoadingScreen) _isLoadingScreen = true;
        _errorMessageForUI = "Loading details...";
        _tempActiveSubscriptionDetailFromBloc = null;
        _tempMealPlanDetailFromBloc = null;
        _subscriptionBlocError = '';
        _mealPlanDetailBlocError = '';
      });
    }

    context
        .read<SubscriptionBloc>()
        .add(FetchUserActiveSubscription(userId: userId));
    context
        .read<MealPlanDetailBloc>()
        .add(FetchMealPlanDetail(mealPlanId: widget.mealPlanId));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final double scrollThreshold = 200.0;
    if (!mounted) return;
    if (_scrollController.offset > scrollThreshold && !_showAppBarTitle) {
      setState(() => _showAppBarTitle = true);
    } else if (_scrollController.offset <= scrollThreshold &&
        _showAppBarTitle) {
      setState(() => _showAppBarTitle = false);
    }
  }

  void _processDataAndDetermineAccess() {
    if (!mounted) return;

    if (_isAuthLogicProcessing ||
        _isSubscriptionBlocLoading ||
        _isMealPlanDetailBlocLoading) {
      if (!_isLoadingScreen) setState(() => _isLoadingScreen = true);
      _errorMessageForUI = "Loading details...";
      if (_isAuthLogicProcessing) {
        _errorMessageForUI = "Verifying user...";
      } else if (_isSubscriptionBlocLoading)
        _errorMessageForUI = "Checking subscription...";
      else if (_isMealPlanDetailBlocLoading)
        _errorMessageForUI = "Loading meal plan...";
      return;
    }

    log("[MealPlanDetailScreen] Processing Access: All BLoCs done. SubData: ${_tempActiveSubscriptionDetailFromBloc != null}, MPDetailData: ${_tempMealPlanDetailFromBloc != null}",
        name: "MealPlanDetailScreen");
    log("[MealPlanDetailScreen] Errors: SubError: '$_subscriptionBlocError', MPError: '$_mealPlanDetailBlocError'",
        name: "MealPlanDetailScreen");

    _mealPlanDetailObject = _tempMealPlanDetailFromBloc;
    _mealPlanForUI = _mealPlanDetailObject?.mealPlanInfo;

    if (_mealPlanForUI == null) {
      _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
      _errorMessageForUI = _mealPlanDetailBlocError.isNotEmpty
          ? _mealPlanDetailBlocError
          : "Meal plan details are currently unavailable.";
      if (mounted) setState(() => _isLoadingScreen = false);
      return;
    }

    if (_tempActiveSubscriptionDetailFromBloc == null) {
      log("[MealPlanDetailScreen] Decision: No general active subscription found.",
          name: "MealPlanDetailScreen");
      _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
      _errorMessageForUI =
          "You need an active subscription to access meal plans. Please subscribe to a package.";
      if (_subscriptionBlocError.isNotEmpty &&
          !_subscriptionBlocError
              .toLowerCase()
              .contains("no active subscription") &&
          !_subscriptionBlocError.toLowerCase().contains("not subscribed")) {
        _errorMessageForUI = _subscriptionBlocError;
      }
      if (mounted) setState(() => _isLoadingScreen = false);
      return;
    }

    final subscription = _tempActiveSubscriptionDetailFromBloc!;
    final String actualSubscriptionApiStatus = subscription.status;
    final String subStatusProcessed = subscription.status.trim().toLowerCase();

    final bool isGeneralSubscriptionActiveOrConfirmed =
        subStatusProcessed == 'confirmed' ||
            subStatusProcessed == 'active' ||
            subStatusProcessed == 'approved';

    log("[MealPlanDetailScreen] Subscription Status Check: Original API Status='$actualSubscriptionApiStatus', Processed Status='$subStatusProcessed', IsActiveOrConfirmed=$isGeneralSubscriptionActiveOrConfirmed",
        name: "MealPlanDetailScreen");

    if (!isGeneralSubscriptionActiveOrConfirmed) {
      log("[MealPlanDetailScreen] Decision: General subscription exists but is NOT active/confirmed. Processed Status: '$subStatusProcessed'",
          name: "MealPlanDetailScreen");
      _userAccessStatus = UserMealPlanAccessStatus.subscribedNoMealPlanAccess;
      final packageName = subscription.package.name;
      if (subStatusProcessed == 'new' || subStatusProcessed == 'pending') {
        _errorMessageForUI =
            "Your subscription payment for the '${capitalizeWords(packageName)}' package is currently under review. Access will be available once your payment is confirmed.";
      } else {
        _errorMessageForUI =
            "Your subscription for the '${capitalizeWords(packageName)}' package is currently '${capitalizeWords(actualSubscriptionApiStatus)}'. An active and confirmed subscription is required to access meal plans.";
      }
      if (mounted) setState(() => _isLoadingScreen = false);
      return;
    }

    log("[MealPlanDetailScreen] Subscription is Active/Confirmed. Checking package entitlements for meal plans...",
        name: "MealPlanDetailScreen");
    bool packageCoversMealPlans = subscription.package.entity.any((e) {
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

    log('[MealPlanDetailScreen] Package Entitlement Check: Package Name: "${subscription.package.name}", Entities: ${subscription.package.entity}, CoversMealPlans: $packageCoversMealPlans',
        name: "MealPlanDetailScreen");

    if (!packageCoversMealPlans) {
      _userAccessStatus = UserMealPlanAccessStatus.subscribedNoMealPlanAccess;
      _errorMessageForUI =
          "Your current subscription package ('${capitalizeWords(subscription.package.name)}') does not include access to meal plans. Please upgrade your package.";
      if (mounted) setState(() => _isLoadingScreen = false);
      return;
    }

    _userAccessStatus = UserMealPlanAccessStatus.fullAccess;
    _errorMessageForUI = '';
    log("[MealPlanDetailScreen] Decision: Full access granted to meal plan '${_mealPlanForUI!.name}'.",
        name: "MealPlanDetailScreen");

    if (_mealPlanDetailObject != null &&
        _mealPlanDetailObject!.recipes.isNotEmpty) {
      final firstRecipe = _mealPlanDetailObject!.recipes.first;
      if (!firstRecipe.isLocked) {
        _expandedRecipeIndex = 0;
      } else {
        _expandedRecipeIndex = -1;
      }
    } else {
      _expandedRecipeIndex = -1;
    }

    if (mounted) {
      setState(() => _isLoadingScreen = false);
    }
  }

  String _formatRecipeDuration(int totalMinutes) {
    if (totalMinutes <= 0) return 'N/A';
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
            log("[AuthBloc Listener MPDS] State: $authState. FetchedUID: $_fetchedDataForUserId",
                name: "MealPlanDetailScreen");
            if (!mounted) return;

            if (authState is UserProfileLoaded) {
              final userIdFromProfile = authState.userProfile.userId.toString();
              if (userIdFromProfile.isNotEmpty) {
                if (_fetchedDataForUserId != userIdFromProfile) {
                  _dispatchSubscriptionAndMealPlanFetches(userIdFromProfile);
                } else {
                  log("[AuthBloc Listener MPDS] UserProfileLoaded for same user $_fetchedDataForUserId. Processing...",
                      name: "MealPlanDetailScreen");
                  setState(() => _isAuthLogicProcessing = false);
                  _processDataAndDetermineAccess();
                }
              } else {
                log("[AuthBloc Listener MPDS] UserProfileLoaded but UserID is empty.",
                    name: "MealPlanDetailScreen");
                setState(() {
                  _isAuthLogicProcessing = false;
                  _isLoadingScreen = false;
                  _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
                  _errorMessageForUI = "User profile error. Please log in.";
                  _fetchedDataForUserId = null;
                  _isUserProfileFetchAttempted = false;
                });
              }
            } else if (authState is LogoutSuccess ||
                authState is AuthStateInitial) {
              log("[AuthBloc Listener MPDS] User logged out/auth reset. Re-initiating.",
                  name: "MealPlanDetailScreen");
              setState(() {
                _fetchedDataForUserId = null;
                _isAuthLogicProcessing = true;
                _isUserProfileFetchAttempted = false;
                _isLoadingScreen = true;
                _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
                _errorMessageForUI = "Verifying session...";
                _mealPlanDetailObject = null;
                _tempMealPlanDetailFromBloc = null;
                _mealPlanForUI = null;
                _tempActiveSubscriptionDetailFromBloc = null;
              });
              _initiateDataFetchingSequence();
            } else if (authState is UserProfileError &&
                _isUserProfileFetchAttempted) {
              log("[AuthBloc Listener MPDS] UserProfileError: ${authState.message}",
                  name: "MealPlanDetailScreen");
              setState(() {
                _isAuthLogicProcessing = false;
                _isLoadingScreen = false;
                _userAccessStatus = UserMealPlanAccessStatus.noSubscription;
                _errorMessageForUI =
                    "Error fetching profile: ${authState.message}";
                _fetchedDataForUserId = null;
              });
            } else if (authState is UserProfileLoading) {
              log("[AuthBloc Listener MPDS] UserProfileLoading.",
                  name: "MealPlanDetailScreen");
              if (!_isLoadingScreen) {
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
            if (!mounted) return;
            log("SubscriptionBloc State MPDS: $state",
                name: "MealPlanDetailScreen");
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
                    "Your subscription (Package: ${state.subscriptionDetail.package.name}) is currently $statusLower.";
              }
            } else if (state is NotSubscribed) {
              _tempActiveSubscriptionDetailFromBloc = null;
              _subscriptionBlocError =
                  state.message ?? "No active subscription found.";
            } else if (state is SubscriptionError) {
              _tempActiveSubscriptionDetailFromBloc = null;
              _subscriptionBlocError = state.message;
            }

            if (!_isSubscriptionBlocLoading) {
              _processDataAndDetermineAccess();
            } else if (_isSubscriptionBlocLoading && !_isLoadingScreen) {
              setState(() => _isLoadingScreen = true);
            }
          },
        ),
        BlocListener<MealPlanDetailBloc, MealPlanDetailState>(
          listener: (context, state) {
            if (!mounted) return;
            log("MealPlanDetailBloc State MPDS: $state",
                name: "MealPlanDetailScreen");
            _isMealPlanDetailBlocLoading = state is MealPlanDetailLoading;

            if (state is MealPlanDetailLoaded) {
              _tempMealPlanDetailFromBloc = state.mealPlanDetail;
              _mealPlanDetailBlocError = '';
            } else if (state is MealPlanDetailError) {
              _tempMealPlanDetailFromBloc = null;
              _mealPlanDetailBlocError = state.message;
            }

            if (!_isMealPlanDetailBlocLoading) {
              _processDataAndDetermineAccess();
            } else if (_isMealPlanDetailBlocLoading && !_isLoadingScreen) {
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
    final double headerImageHeight = screenWidth * 0.55;
    final double vimeoOverlap = 40.0;
    final Color appBarActiveBackgroundColor =
        ColorName.darkColor.withValues(alpha: 0.9);

    if (_isLoadingScreen) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white)),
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

    if (_mealPlanForUI == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const TextWidget(text: "Error", color: Colors.white),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: TextWidget(
                  text: _errorMessageForUI.isNotEmpty &&
                          _errorMessageForUI != "Loading details..." &&
                          _errorMessageForUI != "Loading meal plan..." &&
                          _errorMessageForUI != "Verifying user..." &&
                          _errorMessageForUI != "Checking subscription..."
                      ? _errorMessageForUI
                      : "Could not load meal plan content. Please try again later.",
                  color: Colors.white70,
                  textAlign: TextAlign.center,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final List<Recipe> recipesToDisplay = _mealPlanDetailObject?.recipes ?? [];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: _showAppBarTitle
            ? TextWidget(
                text: capitalizeWords(_mealPlanForUI!.name),
                color: Colors.white,
                fontSize: 18,
                weight: FontWeight.w600,
                overflow: TextOverflow.ellipsis)
            : null,
        backgroundColor:
            _showAppBarTitle ? appBarActiveBackgroundColor : Colors.transparent,
        elevation: _showAppBarTitle ? 2.0 : 0.0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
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
                      CachedNetworkImage(
                        imageUrl:
                            getMealPlanThumbnailUrl + _mealPlanForUI!.thumbnail,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: Colors.grey[850]),
                        errorWidget: (context, url, error) => Container(
                            color: Colors.grey[800],
                            child: Icon(Icons.broken_image_outlined,
                                color: Colors.grey[600], size: 60)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.6),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                      if (!_showAppBarTitle)
                        Positioned(
                          bottom: (_mealPlanForUI!.intro!.isNotEmpty
                                  ? vimeoOverlap
                                  : 0) +
                              20.0,
                          left: 16,
                          right: 16,
                          child: AnimatedOpacity(
                            opacity: _showAppBarTitle ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 250),
                            child: TextWidget(
                              text: capitalizeWords(_mealPlanForUI!.name),
                              color: Colors.white,
                              fontSize: 28,
                              weight: FontWeight.bold,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              shadows: [
                                Shadow(
                                    blurRadius: 6.0,
                                    color: Colors.black.withValues(alpha: 0.8),
                                    offset: const Offset(1, 1))
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_mealPlanForUI!.intro!.isNotEmpty)
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: Offset(0, -vimeoOverlap),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Material(
                        elevation: 5.0,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: VimeoPlayerPlaceholder(
                          videoUrlOrId: _mealPlanForUI!.intro!,
                          showOverlayPlayButtonInitially: true,
                        ),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.0,
                      _mealPlanForUI!.intro!.isNotEmpty ? 0 : 24.0, 16.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_mealPlanForUI!.intro!.isNotEmpty)
                        const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_mealPlanForUI!.course!.isNotEmpty)
                            Expanded(
                                child: _buildDetailItem(
                                    Icons.school_outlined,
                                    "Course",
                                    capitalizeWords(_mealPlanForUI!.course!))),
                          if (_mealPlanForUI!.course!.isNotEmpty)
                            const SizedBox(width: 16),
                          Expanded(
                              child: _buildDetailItem(
                                  Icons.list_alt_rounded,
                                  "Recipes",
                                  "${_mealPlanForUI!.recipeCount} Recipes")),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextWidget(
                          text: "Overview",
                          color: ColorName.primaryColor,
                          fontSize: 20,
                          weight: FontWeight.bold),
                      const SizedBox(height: 10),
                      TextWidget(
                        text: _mealPlanForUI!.overview.isNotEmpty
                            ? _mealPlanForUI!.overview.capitalizeFirstLetter()
                            : "No overview available for this meal plan.",
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 15,
                      ),
                      const SizedBox(height: 24),
                      TextWidget(
                          text: "Description",
                          color: ColorName.primaryColor,
                          fontSize: 20,
                          weight: FontWeight.bold),
                      const SizedBox(height: 10),
                      TextWidget(
                        text: _mealPlanForUI!.description.isNotEmpty
                            ? _mealPlanForUI!.description
                                .capitalizeFirstLetter()
                            : "No detailed description available.",
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 15,
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate(
                  _buildRecipesOrPrompt(recipesToDisplay),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon,
            color: ColorName.primaryColor.withValues(alpha: 0.7), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(
                  text: label,
                  color: Colors.white70,
                  fontSize: 12,
                  weight: FontWeight.w500),
              const SizedBox(height: 3),
              TextWidget(
                  text: value,
                  color: Colors.white,
                  fontSize: 15,
                  weight: FontWeight.w600),
            ],
          ),
        )
      ],
    );
  }

  List<Widget> _buildRecipesOrPrompt(List<Recipe> recipes) {
    log("[UI MPDS] Building recipes/prompt. AccessStatus: $_userAccessStatus. Recipe count: ${recipes.length}. ErrorMsg: $_errorMessageForUI",
        name: "MealPlanDetailScreen");

    switch (_userAccessStatus) {
      case UserMealPlanAccessStatus.fullAccess:
        if (_mealPlanForUI == null || recipes.isEmpty) {
          return [
            Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 30.0),
                child: Center(
                    child: TextWidget(
                  text: "No recipes available for this meal plan yet.",
                  color: Colors.white70,
                  textAlign: TextAlign.center,
                )))
          ];
        }
        return [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 10.0),
            child: TextWidget(
                text: "Recipes in this Plan",
                color: ColorName.primaryColor,
                fontSize: 22,
                weight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: ExpansionPanelList(
                elevation: 0,
                expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 0),
                animationDuration: const Duration(milliseconds: 400),
                expandIconColor: ColorName.primaryColor.withValues(alpha: 0.8),
                expansionCallback: (int index, bool isExpanded) {
                  if (mounted) {
                    setState(() {
                      _expandedRecipeIndex =
                          _expandedRecipeIndex == index ? -1 : index;
                    });
                  }
                },
                children: recipes.asMap().entries.map<ExpansionPanel>((entry) {
                  int idx = entry.key;
                  Recipe recipe = entry.value;

                  log("[UI MPDS] Recipe #$idx: Name='${recipe.name}', Duration='${recipe.durationInMinutes}', Locked='${recipe.isLocked}', Video='${recipe.videoLink.isNotEmpty}', Desc='${recipe.description.isNotEmpty}'",
                      name: "MealPlanDetailScreen");

                  bool isRecipeEffectivelyLocked = _userAccessStatus !=
                          UserMealPlanAccessStatus.fullAccess ||
                      recipe.isLocked;

                  return ExpansionPanel(
                    canTapOnHeader: !isRecipeEffectivelyLocked,
                    backgroundColor: Colors.transparent,
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 0),
                        title: TextWidget(
                            text: capitalizeWords(recipe.name),
                            color: isRecipeEffectivelyLocked
                                ? Colors.white54
                                : Colors.white,
                            fontSize: 17,
                            weight: FontWeight.w600),
                        leading: Icon(
                          isRecipeEffectivelyLocked
                              ? Icons.lock_outline_rounded
                              : Icons.play_circle_fill_rounded,
                          color: isRecipeEffectivelyLocked
                              ? Colors.white54
                              : ColorName.primaryColor,
                          size: 26,
                        ),
                        subtitle: TextWidget(
                            text:
                                _formatRecipeDuration(recipe.durationInMinutes),
                            color: isRecipeEffectivelyLocked
                                ? Colors.white38
                                : Colors.white60,
                            fontSize: 12),
                        onTap: isRecipeEffectivelyLocked
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: TextWidget(
                                        text:
                                            "'${capitalizeWords(recipe.name)}' is currently locked.",
                                        color: ColorName.darkColor),
                                    backgroundColor: ColorName.primaryColor,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                    body: isRecipeEffectivelyLocked
                        ? Container(
                            padding: const EdgeInsets.all(16.0),
                            alignment: Alignment.center,
                            child: TextWidget(
                                text: "This recipe is locked.",
                                color: Colors.white70),
                          )
                        : _buildRecipeItemDetail(recipe),
                    isExpanded: !isRecipeEffectivelyLocked &&
                        _expandedRecipeIndex == idx,
                  );
                }).toList(),
              ),
            ),
          ),
        ];

      case UserMealPlanAccessStatus.contentLockedByApi:
      case UserMealPlanAccessStatus.subscribedNoMealPlanAccess:
      case UserMealPlanAccessStatus.noSubscription:
        String title = "Access Denied";
        String? buttonText;
        VoidCallback? onPressed;

        bool isSubscriptionPendingOrNew = false;
        if (_tempActiveSubscriptionDetailFromBloc != null &&
            _userAccessStatus ==
                UserMealPlanAccessStatus.subscribedNoMealPlanAccess) {
          final subStatusLower =
              _tempActiveSubscriptionDetailFromBloc!.status.toLowerCase();
          isSubscriptionPendingOrNew =
              subStatusLower == 'new' || subStatusLower == 'pending';
        }

        if (_userAccessStatus == UserMealPlanAccessStatus.noSubscription) {
          title = "Subscription Required";
          buttonText = "View Subscription Plans";
          onPressed = () => context.pushNamed(RouteName.packages);
        } else if (_userAccessStatus ==
            UserMealPlanAccessStatus.subscribedNoMealPlanAccess) {
          if (isSubscriptionPendingOrNew) {
            title = "Subscription Under Review";
            buttonText = "Check Status";
            onPressed = () {
              log("User clicked 'Check Status' for pending subscription. Navigating...",
                  name: "MealPlanDetailScreen");
              context.pushNamed(RouteName.subscriptionDetail);
            };
          } else {
            title = "Upgrade Required";
            buttonText = "Upgrade Package";
            onPressed = () => context.pushNamed(RouteName.subscriptionDetail);
          }
        } else if (_userAccessStatus ==
            UserMealPlanAccessStatus.contentLockedByApi) {
          title = "Access Restricted";
          buttonText = null;
          onPressed = null;
        }

        return [
          _buildSubscriptionPrompt(
            title: title,
            message: _errorMessageForUI,
            buttonText: buttonText,
            onPressed: onPressed,
          )
        ];
    }
  }

  Widget _buildRecipeItemDetail(Recipe recipe) {
    return Container(
      padding:
          const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 20.0, top: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recipe.videoLink.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Material(
                elevation: 3.0,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: VimeoPlayerPlaceholder(
                  videoUrlOrId: recipe.videoLink,
                  showOverlayPlayButtonInitially: true,
                ),
              ),
            ),
          if (recipe.description.isNotEmpty)
            TextWidget(
              text: recipe.description.capitalizeFirstLetter(),
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          if (recipe.videoLink.isEmpty && recipe.description.isEmpty)
            TextWidget(
              text: "No further details available for this recipe.",
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPrompt({
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: ColorName.darkColor.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: ColorName.primaryColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_person_rounded,
              color: ColorName.primaryColor, size: 48),
          const SizedBox(height: 20),
          TextWidget(
            text: title,
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextWidget(
            text: message,
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 15,
            textAlign: TextAlign.center,
            lineHeight: 1.4,
          ),
          if (buttonText != null && onPressed != null) ...[
            const SizedBox(height: 28),
            ButtonWidget(
              onPressed: onPressed,
              backgroundColor: ColorName.primaryColor,
              textColor: ColorName.darkColor,
              child: TextWidget(
                text: buttonText,
                color: ColorName.darkColor,
                weight: FontWeight.bold,
                fontSize: 16,
              ),
            )
          ]
        ],
      ),
    );
  }
}
