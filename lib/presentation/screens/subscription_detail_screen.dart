import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/screens/upgrade_subscription_screen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../core/settings/settings.dart';
import '../../core/utils/show_snackbar.dart';
import '../../data/subscription_models.dart' as sub_model;
import '../../gen/assets.gen.dart';
import '../../utils/number_utils.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/confirmation_dialog_bottom_sheet.dart';

class SubscriptionDetailScreen extends StatefulWidget {
  const SubscriptionDetailScreen({super.key});

  @override
  State<SubscriptionDetailScreen> createState() => _SubscriptionDetailScreenState();
}

class _SubscriptionDetailScreenState extends State<SubscriptionDetailScreen> {
  String? _fetchedUserId;
  bool _isUserProfileFetchAttempted = false;
  bool _pendingMessageShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initiateDataFetchingSequence();
      }
    });
  }

  Future<void> _initiateDataFetchingSequence() async {
    if (!mounted) return;

    final authState = BlocProvider.of<AuthBloc>(context, listen: false).state;
    log(
        "[SubscriptionDetailScreen] Attempting data fetch. AuthState: $authState, UserID: $_fetchedUserId, ProfileAttempted: $_isUserProfileFetchAttempted");

    if (_fetchedUserId != null &&
        (context.read<SubscriptionBloc>().state is SubscriptionLoading ||
            context.read<SubscriptionBloc>().state is UserSubscriptionLoaded)) {
      log(
          "[SubscriptionDetailScreen] Subscription process active/completed for $_fetchedUserId. Skipping.");
      return;
    }

    if (_fetchedUserId == null) {
      setState(() {
        _isUserProfileFetchAttempted = false;
      });
    }

    if (authState is UserProfileLoaded) {
      final userIdFromProfile = authState.userProfile.userId;
      final userEmailFromProfile = authState.userProfile.email;

      if (userEmailFromProfile.isNotEmpty) {
      }

      if (userIdFromProfile.toString().isNotEmpty) {
        log(
            "[SubscriptionDetailScreen] User profile loaded from AuthBloc. UserID: $userIdFromProfile. Fetching subscription.");
        _fetchSubscription(userIdFromProfile.toString());
        return;
      } else {
        log(
            "[SubscriptionDetailScreen] UserProfileLoaded in AuthBloc but UserID missing. Will use Settings.getUserEmail().");
      }
    }

    if (!_isUserProfileFetchAttempted) {
      setState(() {
        _isUserProfileFetchAttempted = true;
      });
    }

    String? emailToFetchProfile = await Settings.getUserEmail();

    if (emailToFetchProfile != null && emailToFetchProfile.isNotEmpty) {
      log(
          "[SubscriptionDetailScreen] Email from Settings: $emailToFetchProfile. Dispatching FetchUserProfile.");
      context.read<AuthBloc>().add(FetchUserProfile(email: emailToFetchProfile));
    } else {
      log(
          "[SubscriptionDetailScreen] Error: User email NOT found via Settings. Cannot fetch profile.");
      if (mounted) {
        showSnackBar(context, "User session error. Please log in again.",
            isError: true);
      }
      setState(() {
        _isUserProfileFetchAttempted = false;
      });
    }
  }

  void _fetchSubscription(String userId) {
    if (!mounted || userId.isEmpty) {
      log(
          "[SubscriptionDetailScreen] Fetch subscription aborted: mounted=$mounted, userId=$userId");
      return;
    }

    final subState = context.read<SubscriptionBloc>().state;
    if (_fetchedUserId == userId &&
        (subState is UserSubscriptionLoaded || subState is SubscriptionLoading)) {
      log(
          "[SubscriptionDetailScreen] Subscription for $userId already processed/loading. Skipping.");
      return;
    }

    log("[SubscriptionDetailScreen] Fetching subscription for UserID: $userId");
    setState(() {
      _fetchedUserId = userId;
      _pendingMessageShown = false;
    });
    context
        .read<SubscriptionBloc>()
        .add(FetchUserActiveSubscription(userId: userId));
  }

  void _showUpgradeConfirmationDialog(
      BuildContext screenContext, sub_model.SubscriptionDetail currentSub) {
    String dialogMessage;
    bool isConfirmedAndActive = currentSub.isConfirmed && currentSub.isEffectivelyActiveForDisplay;
    bool isPending = ['pending', 'new', 'under_review'].contains(currentSub.status.toLowerCase());

    if (isConfirmedAndActive) {
      int remainingDays = _getRemainingDays(currentSub);
      dialogMessage =
      "You have $remainingDays days left on your current '${capitalizeWords(currentSub.package.name)}' subscription. Do you want to explore other plans to upgrade?";
    } else if (isPending) {
      dialogMessage =
      "You have a pending subscription request for '${capitalizeWords(currentSub.package.name)}'. Upgrading now may affect your pending request. Do you want to proceed to view other plans?";
    } else {
      dialogMessage = "Do you want to explore other subscription plans?";
    }

    showReusableConfirmationBottomSheet(
      context: screenContext,
      iconData: Icons.help_outline_rounded,
      iconColor: ColorName.primaryColor,
      title: 'Confirm Upgrade',
      description: dialogMessage,
      actions: [
        BottomSheetAction(
          text: 'CANCEL',
          onPressed: () {},
          isPrimary: false,
        ),
        BottomSheetAction(
          text: 'PROCEED',
          onPressed: () {
            Navigator.push(
              screenContext,
              MaterialPageRoute(
                builder: (_) => UpgradeSubscriptionScreen(
                ),
              ),
            );
          },
          isPrimary: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(
            text: 'My Subscription',
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.w600),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          MultiBlocListener(
            listeners: [
              BlocListener<AuthBloc, AuthState>(
                listener: (context, authState) {
                  log(
                      "[AuthBloc Listener in SubScreen] State: $authState, Current Fetched UserID: $_fetchedUserId");
                  if (authState is UserProfileLoaded) {
                    final userIdFromProfile = authState.userProfile.userId;
                    log(
                        "[AuthBloc Listener] UserProfileLoaded. UserID from event: $userIdFromProfile");
                    if (userIdFromProfile.toString().isNotEmpty) {
                      if (_fetchedUserId == null ||
                          _fetchedUserId != userIdFromProfile.toString()) {
                        _fetchSubscription(userIdFromProfile.toString());
                      }
                    } else if (_isUserProfileFetchAttempted) {
                      log(
                          "[AuthBloc Listener] UserProfileLoaded but UserID is missing. Fetch was attempted.");
                      if (mounted) {
                        showSnackBar(
                            context, "Could not retrieve complete user details.",
                            isError: true);
                      }
                    }
                  } else if (authState is UserProfileError &&
                      _isUserProfileFetchAttempted) {
                    log(
                        "[AuthBloc Listener] UserProfileError: ${authState.message}");
                    if (mounted) {
                      showSnackBar(
                          context,
                          "Error fetching user profile: ${authState.message}",
                          isError: true);
                    }
                  } else if (authState is LogoutSuccess ||
                      (authState is AuthStateInitial &&
                          BlocProvider.of<AuthBloc>(context, listen: false)
                              .state is! LoginSuccess)) {
                    log(
                        "[AuthBloc Listener] User logged out/auth reset. Clearing sub data.");
                    if (mounted) {
                      setState(() {
                        _fetchedUserId = null;
                        _isUserProfileFetchAttempted = false;
                        _pendingMessageShown = false;
                      });
                    }
                  }
                },
              ),
            ],
            child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
              builder: (context, subState) {
                final authBlocCurrentState =
                    context.watch<AuthBloc>().state;

                if ((_isUserProfileFetchAttempted &&
                    _fetchedUserId == null &&
                    authBlocCurrentState is UserProfileLoading)) {
                  return _buildLoadingView("Fetching user subscription details...");
                }
                if (_fetchedUserId != null &&
                    (subState is SubscriptionLoading ||
                        (subState is SubscriptionInitial &&
                            _fetchedUserId != null))) {
                  return _buildLoadingView("Loading subscription...");
                }
                if (authBlocCurrentState is AuthStateInitial &&
                    !_isUserProfileFetchAttempted &&
                    _fetchedUserId == null) {
                  return _buildGenericErrorOrRetryView(
                      "Verifying user session...",
                      onRetry: _initiateDataFetchingSequence,
                      showIcon: false);
                }

                if (subState is SubscriptionError) {
                  return _buildErrorView(subState.message);
                }

                if (subState is UserSubscriptionLoaded) {
                  final sub = subState.subscriptionDetail;
                  final lowerStatus = sub.status.toLowerCase();

                  if ((lowerStatus == "pending" ||
                      lowerStatus == "new" ||
                      lowerStatus == "under_review") &&
                      !_pendingMessageShown) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        String snackBarMessage =
                            "Your subscription for '${sub.package.name.capitalizeFirstLetter()}' is ${sub.status.toLowerCase()}.";
                        if (lowerStatus == "pending" ||
                            lowerStatus == "under_review") {
                          snackBarMessage =
                          "Your subscription for '${sub.package.name.capitalizeFirstLetter()}' is under review.";
                        } else if (lowerStatus == "new") {
                          snackBarMessage =
                          "Your new subscription for '${sub.package.name.capitalizeFirstLetter()}' is being processed.";
                        }

                        showSnackBar(
                          context,
                          snackBarMessage,
                          isError: false,
                        );
                        if (mounted) {
                          setState(() {
                            _pendingMessageShown = true;
                          });
                        }
                      }
                    });
                  } else if (!(lowerStatus == "pending" ||
                      lowerStatus == "new" ||
                      lowerStatus == "under_review") &&
                      _pendingMessageShown) {
                    if (mounted) {
                      setState(() {
                        _pendingMessageShown = false;
                      });
                    }
                  }

                  final DateFormat dateFormat = DateFormat('MMM dd, yyyy');
                  return Padding(
                    padding: EdgeInsets.only(
                      top: kToolbarHeight +
                          MediaQuery.of(context).padding.top +
                          10,
                      bottom: MediaQuery.of(context).padding.bottom,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSubscriptionCard(sub, dateFormat, context),
                          const SizedBox(height: 24),
                          _buildPackageDetailsCard(sub.package, context),
                          const SizedBox(height: 24),
                          if (sub.isEffectivelyActiveForDisplay) ...[
                            _buildProgressBarSection(sub, context),
                            const SizedBox(height: 24),
                          ],
                          _buildSubscriptionActions(context, sub),
                        ],
                      ),
                    ),
                  );
                }

                if (subState is NotSubscribed) {
                  return Padding(
                      padding: EdgeInsets.only(
                        top: kToolbarHeight + MediaQuery.of(context).padding.top,
                        bottom: MediaQuery.of(context).padding.bottom,
                      ),
                      child: _buildNoSubscriptionView(context,
                          message: subState.message));
                }

                if (_isUserProfileFetchAttempted &&
                    _fetchedUserId == null &&
                    authBlocCurrentState is! UserProfileLoading) {
                  return _buildGenericErrorOrRetryView(
                      "Could not retrieve user details.",
                      onRetry: _initiateDataFetchingSequence);
                }
                if (!_isUserProfileFetchAttempted && _fetchedUserId == null) {
                  return _buildGenericErrorOrRetryView(
                      "User session unclear.",
                      onRetry: _initiateDataFetchingSequence);
                }
                log(
                    "[Fallback UI] SubState: $subState, AuthState: $authBlocCurrentState, UserID: $_fetchedUserId, ProfileAttempted: $_isUserProfileFetchAttempted");
                return _buildGenericErrorOrRetryView(
                    "Unable to load subscription.",
                    onRetry: _initiateDataFetchingSequence);
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLoadingView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: ColorName.primaryColor),
          const SizedBox(height: 16),
          TextWidget(text: message, color: Colors.white70, fontSize: 16),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                color: Colors.redAccent, size: 50),
            const SizedBox(height: 10),
            TextWidget(
                text: message,
                color: Colors.redAccent,
                fontSize: 16,
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TextButton(
              onPressed: _initiateDataFetchingSequence,
              child: const TextWidget(
                  text: "Try Again", color: ColorName.primaryColor),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildGenericErrorOrRetryView(String message,
      {VoidCallback? onRetry, bool showIcon = true}) {
    return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showIcon) ...[
                const Icon(Icons.cloud_off_outlined,
                    size: 60, color: Colors.white54),
                const SizedBox(height: 15),
              ],
              TextWidget(
                  text: message, color: Colors.white70, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                TextButton(
                    onPressed: onRetry,
                    child: const TextWidget(
                        text: "Try Again", color: ColorName.primaryColor))
              ]
            ],
          ),
        ));
  }

  Widget _buildCheckMark({
    required String text,
    required bool isChecked,
    required Color textColor,
    Color? customIconColor,
  }) {
    Color iconColor;
    String iconAsset;

    if (isChecked) {
      iconAsset = Assets.svgs.checkMark;
      iconColor = customIconColor ?? Colors.greenAccent.shade400;
    } else {
      iconAsset = Assets.svgs.closeMark;
      iconColor = customIconColor ?? Colors.redAccent.shade200.withOpacity(0.8);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconAsset,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            width: 16,
            height: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextWidget(
              text: text.capitalizeFirstLetter(),
              fontSize: 14,
              color: textColor,
              lineHeight: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageDetailsCard(
      sub_model.SubscriptionPackageInfo package, BuildContext context) {
    final Color detailTextColor = Colors.white.withOpacity(0.85);
    return Card(
      elevation: 4.0,
      margin: EdgeInsets.zero,
      color: ColorName.darkColor.withOpacity(0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: ColorName.primaryColor.withOpacity(0.3), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextWidget(
              text: "About ${package.name.capitalizeFirstLetter()} Plan",
              color: ColorName.primaryColor,
              fontSize: 18,
              weight: FontWeight.bold,
            ),
            const SizedBox(height: 12),
            if (package.overview.isNotEmpty) ...[
              const TextWidget(
                  text: "Overview:",
                  color: Colors.white70,
                  fontSize: 15,
                  weight: FontWeight.w600),
              const SizedBox(height: 4),
              TextWidget(
                  text: package.overview.capitalizeFirstLetter(),
                  color: detailTextColor,
                  fontSize: 14,
                  lineHeight: 1.4),
              const SizedBox(height: 16),
            ],
            if (package.offers.isNotEmpty) ...[
              const TextWidget(
                  text: "What's Included:",
                  color: Colors.white70,
                  fontSize: 15,
                  weight: FontWeight.w600),
              const SizedBox(height: 8),
              ...package.offers
                  .where((offer) => offer.trim().isNotEmpty)
                  .map((offer) => _buildCheckMark(
                text: offer,
                isChecked: true,
                textColor: detailTextColor,
              )),
              const SizedBox(height: 16),
            ],
            if (package.entity.isNotEmpty) ...[
              const TextWidget(
                  text: "Focus Areas / Equipment:",
                  color: Colors.white70,
                  fontSize: 15,
                  weight: FontWeight.w600),
              const SizedBox(height: 8),
              ...package.entity
                  .map((item) => _buildCheckMark(
                text: item,
                isChecked: true,
                textColor: detailTextColor,
              ))
                  .toList(),
            ],
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getStatusTextAndColor(
      sub_model.SubscriptionDetail sub) {
    String text = "Unknown";
    Color bgColor = Colors.grey.shade600;
    String lowerStatus = sub.status.toLowerCase();

    if (sub.isEffectivelyActiveForDisplay) {
      text = "Active";
      bgColor = Colors.green.shade600;
    } else {
      switch (lowerStatus) {
        case "new":
          text = "New";
          bgColor = Colors.blue.shade600;
          break;
        case "pending":
        case "under_review":
          text = "Pending";
          bgColor = Colors.orange.shade700;
          break;
        case "declined":
          text = "Declined";
          bgColor = Colors.red.shade700;
          break;
        case "rejected":
          text = "Rejected";
          bgColor = Colors.red.shade700;
          break;
        case "confirmed":
          final endDate = sub.calculatedEndDate;
          if (endDate != null && endDate.isBefore(DateTime.now())) {
            text = "Expired";
            bgColor = Colors.grey.shade600;
          } else {
            text = "Confirmed";
            bgColor = ColorName.primaryColor;
          }
          break;
        case "active":
          text = "Active";
          bgColor = Colors.green.shade600;
          break;
        case "expired":
          text = "Expired";
          bgColor = Colors.grey.shade600;
          break;
        default:
          text = sub.status.capitalizeFirstLetter() ?? "Status Unknown";
          bgColor = Colors.grey.shade700;
      }
    }
    return {'text': text, 'color': bgColor};
  }

  bool _isActiveNow(sub_model.SubscriptionDetail sub) {
    return sub.isEffectivelyActiveForDisplay;
  }

  int _getRemainingDays(sub_model.SubscriptionDetail sub) {
    if (!sub.isEffectivelyActiveForDisplay) return 0;
    final endDate = sub.calculatedEndDate;
    if (endDate == null) return 0;
    final now = DateTime.now();
    if (endDate.isBefore(now)) return 0;
    return endDate.difference(now).inDays;
  }

  double _getProgress(sub_model.SubscriptionDetail sub) {
    if (!sub.isConfirmed) return 0.0;
    final startDate = sub.effectiveStartDate;
    final endDate = sub.calculatedEndDate;
    if (startDate == null || endDate == null) return 0.0;

    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0;
    if (now.isAfter(endDate) || sub.isEffectivelyActiveForDisplay) {
      final totalDurationDays = endDate.difference(startDate).inDays;
      if (totalDurationDays <= 0) return (now.isAfter(endDate) || now.isAtSameMomentAs(endDate)) ? 1.0 : 0.0;
      final daysPassed = now.difference(startDate).inDays;
      return (daysPassed / totalDurationDays).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  Widget _buildSubscriptionCard(
      sub_model.SubscriptionDetail sub, DateFormat dateFormat, BuildContext context) {
    String packageName = sub.package.name.capitalizeFirstLetter();
    Map<String, dynamic> statusInfo = _getStatusTextAndColor(sub);
    String statusText = statusInfo['text'];
    Color statusBgColor = statusInfo['color'];

    String formattedPrice =
        "${NumberUtils.formatDouble(sub.parsedPrice)} ${sub.displayCurrency}";
    DateTime? displayStartDate = sub.effectiveStartDate;
    DateTime? displayEndDate = sub.calculatedEndDate;
    int remainingDays = _getRemainingDays(sub);

    return Card(
      elevation: 4.0,
      margin: EdgeInsets.zero,
      color: ColorName.darkColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: ColorName.primaryColor.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: TextWidget(
                    text: capitalizeWords(packageName),
                    color: Colors.white,
                    fontSize: 20,
                    weight: FontWeight.bold,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextWidget(
                    text: statusText.toUpperCase(),
                    color: Colors.white,
                    fontSize: 10,
                    weight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Colors.grey.shade700),
            const SizedBox(height: 12),
            _buildInfoRow(
                Icons.sell_outlined, "Price:", formattedPrice, context),
            _buildInfoRow(
                Icons.event_available_outlined,
                "Start Date:",
                sub.isConfirmed && displayStartDate != null
                    ? dateFormat.format(displayStartDate)
                    : "---",
                context),
            _buildInfoRow(
                Icons.event_busy_outlined,
                "End Date:",
                sub.isConfirmed && displayEndDate != null
                    ? dateFormat.format(displayEndDate)
                    : "---",
                context),
            if (sub.isEffectivelyActiveForDisplay && remainingDays > 0) ...[
              const SizedBox(height: 16),
              TextWidget(
                text: "$remainingDays days left",
                color: ColorName.primaryColor,
                fontSize: 16,
                weight: FontWeight.w600,
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade400, size: 18),
          const SizedBox(width: 10),
          TextWidget(text: label, color: Colors.grey.shade400, fontSize: 14),
          const SizedBox(width: 8),
          Expanded(
            child: TextWidget(
              text: value,
              color: Colors.white,
              fontSize: 14,
              weight: FontWeight.w500,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBarSection(
      sub_model.SubscriptionDetail sub, BuildContext context) {
    DateTime? startDate = sub.effectiveStartDate;
    DateTime? endDate = sub.calculatedEndDate;
    double progress = _getProgress(sub);
    int remainingDays = _getRemainingDays(sub);

    if (startDate == null ||
        endDate == null ||
        !sub.isEffectivelyActiveForDisplay) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextWidget(
          text: "Subscription Progress",
          color: Colors.white,
          fontSize: 18,
          weight: FontWeight.w600,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ColorName.darkColor,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: ColorName.primaryColor.withOpacity(0.3),
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextWidget(
                      text: "Start: ${DateFormat('MMM dd').format(startDate)}",
                      color: Colors.grey.shade400,
                      fontSize: 12),
                  TextWidget(
                      text: "End: ${DateFormat('MMM dd').format(endDate)}",
                      color: Colors.grey.shade400,
                      fontSize: 12),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade700,
                  valueColor:
                  const AlwaysStoppedAnimation<Color>(ColorName.primaryColor),
                  minHeight: 12,
                ),
              ),
              const SizedBox(height: 8),
              TextWidget(
                text:
                "${(progress * 100).toStringAsFixed(0)}% Complete ($remainingDays days remaining)",
                color: Colors.white70,
                fontSize: 13,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoSubscriptionView(BuildContext context, {String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.subscriptions_outlined,
                size: 80, color: Colors.grey.shade600),
            const SizedBox(height: 20),
            TextWidget(
              text: message ?? "No Active Subscription",
              color: Colors.white,
              fontSize: 22,
              weight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const TextWidget(
              text: "Explore our plans to unlock premium features!",
              color: Colors.white70,
              fontSize: 15,
              textAlign: TextAlign.center,
              lineHeight: 1.4,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorName.primaryColor,
                foregroundColor: ColorName.darkColor,
                padding:
                const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                textStyle: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: () {
                showSnackBar(
                    context, "Navigate to subscription plans...", isError: false);
              },
              child: const Text("Explore Plans"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionActions(
      BuildContext context, sub_model.SubscriptionDetail sub) {
    List<Widget> actionButtons = [];

    bool canUpgrade = (sub.isConfirmed && sub.isEffectivelyActiveForDisplay) ||
        ['pending', 'new', 'under_review'].contains(sub.status.toLowerCase());

    if (canUpgrade) {
      actionButtons.add(
        Padding(
          padding: const EdgeInsets.only(top: 15),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.upgrade_outlined),
            label: const TextWidget(
                text: "Upgrade Plan",
                color: ColorName.darkColor,
                weight: FontWeight.bold,
                fontSize: 16),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorName.primaryColor,
              foregroundColor: ColorName.darkColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
            onPressed: () {
              _showUpgradeConfirmationDialog(context, sub);
            },
          ),
        ),
      );
    }

    if (sub.isConfirmed && sub.isEffectivelyActiveForDisplay) {
      actionButtons.add(
        Padding(
          padding: const EdgeInsets.only(top: 15),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.upgrade_outlined),
            label: const TextWidget(
                text: "Upgrade Plan",
                color: ColorName.darkColor,
                weight: FontWeight.bold,
                fontSize: 16),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorName.primaryColor,
              foregroundColor: ColorName.darkColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
            onPressed: () {
              showSnackBar(context, "Navigate to upgrade plans...",
                  isError: false);
            },
          ),
        ),
      );
    }

    bool canBeManaged = sub.isEffectivelyActiveForDisplay ||
        sub.isConfirmed ||
        ['new', 'pending', 'under_review'].contains(sub.status.toLowerCase());

    bool isNotFinalNegativeStatus =
    !['expired', 'declined', 'rejected'].contains(sub.status.toLowerCase());

    if (canBeManaged && isNotFinalNegativeStatus && actionButtons.isEmpty) {
      actionButtons.add(
        Padding(
          padding: EdgeInsets.zero,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.upgrade_outlined),
            label: const TextWidget(
                text: "Upgrade/Change Plan",
                color: ColorName.primaryColor,
                weight: FontWeight.bold,
                fontSize: 16),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorName.primaryColor.withOpacity(0.15),
              foregroundColor: ColorName.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
              side: const BorderSide(color: ColorName.primaryColor, width: 1),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpgradeSubscriptionScreen(
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    if (actionButtons.isEmpty) {
      return const SizedBox.shrink();
    }

    List<Widget> spacedActionButtons = [];
    for (int i = 0; i < actionButtons.length; i++) {
      spacedActionButtons.add(actionButtons[i]);
      if (i < actionButtons.length - 1) {
        spacedActionButtons.add(const SizedBox(height: 12.0));
      }
    }
    if (actionButtons.length == 1 && actionButtons.first is Padding && (actionButtons.first as Padding).child is ElevatedButton) {
      if (spacedActionButtons.length == 1 && actionButtons.first is Padding) {
        final upgradeButtonPadding = actionButtons.first as Padding;
        if (upgradeButtonPadding.padding == const EdgeInsets.only(bottom: 0)){
          if (actionButtons.length == 1) {
            spacedActionButtons[0] = Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: (actionButtons.first as Padding).child,
            );
          }
        }
      }

    }


    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: actionButtons,
    );
  }
}
