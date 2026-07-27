import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/bloc/package-plan/package_plan_bloc.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import '../modals/interactive_package_detail_modal.dart';
import 'package:yerase/core/constants/entity_constants.dart';
import '../widgets/background_image_widget.dart';

class UpgradeSubscriptionScreen extends StatefulWidget {
  const UpgradeSubscriptionScreen({
    super.key,
  });

  @override
  State<UpgradeSubscriptionScreen> createState() =>
      _UpgradeSubscriptionScreenState();
}

class _UpgradeSubscriptionScreenState extends State<UpgradeSubscriptionScreen> {
  String? _currentActivePlanId;

  @override
  void initState() {
    super.initState();
    context.read<PackagePlanBloc>().add(FetchAllPackagePlans());
    log("[UpgradeScreen] initState: FetchAllPackagePlans dispatched.");
    _updateCurrentActivePlanIdFromState();
  }

  void _updateCurrentActivePlanIdFromState() {
    final authState = context.read<AuthBloc>().state;
    if (authState is UserProfileLoaded) {
      final subscriptionState = context.read<SubscriptionBloc>().state;
      if (subscriptionState is UserSubscriptionLoaded &&
          subscriptionState.subscriptionDetail.isEffectivelyActiveForDisplay) {
        if (_currentActivePlanId !=
            subscriptionState.subscriptionDetail.package.id) {
          if (mounted) {
            setState(() {
              _currentActivePlanId =
                  subscriptionState.subscriptionDetail.package.id;
            });
          } else {
            _currentActivePlanId =
                subscriptionState.subscriptionDetail.package.id;
          }
          log("[UpgradeScreen] Updated _currentActivePlanId (from state): $_currentActivePlanId, Record ID: ${subscriptionState.subscriptionDetail.id}");
        }
      } else if (_currentActivePlanId != null) {
        if (mounted) {
          setState(() {
            _currentActivePlanId = null;
          });
        } else {
          _currentActivePlanId = null;
        }
        log("[UpgradeScreen] Cleared _currentActivePlanId (from state - no active sub).");
      }
    } else if (_currentActivePlanId != null) {
      if (mounted) {
        setState(() {
          _currentActivePlanId = null;
        });
      } else {
        _currentActivePlanId = null;
      }
      log("[UpgradeScreen] Cleared _currentActivePlanId (from state - not UserProfileLoaded).");
    }
  }

  void _launchInteractivePackageSubscriptionFlow(
    BuildContext screenContext,
    PackagePlan package, {
    required bool isUpgrade,
    String? currentSubscriptionRecordId,
  }) {
    log("[UpgradeScreen] Launching Modal for package '${package.name}'. isUpgrade: $isUpgrade, currentSubscriptionRecordID for modal: $currentSubscriptionRecordId");

    showModalBottomSheet(
      context: screenContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(screenContext).size.height * 0.9,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(
              value: BlocProvider.of<SubscriptionBloc>(screenContext),
            ),
            BlocProvider.value(
              value: BlocProvider.of<AuthBloc>(screenContext),
            ),
          ],
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20.0)),
            child: Container(
              color: ColorName.darkColor,
              child: InteractivePackageDetailModal(
                packagePlan: package,
                isUpgradeFlow: isUpgrade,
                currentSubscriptionId: currentSubscriptionRecordId,
                onSubscriptionSuccess: (message) {
                  Navigator.of(bottomSheetContext).pop();
                  app_snackbar.showSnackBar(screenContext, message);

                  final authState =
                      BlocProvider.of<AuthBloc>(screenContext).state;
                  if (authState is UserProfileLoaded) {
                    BlocProvider.of<SubscriptionBloc>(screenContext).add(
                        FetchUserActiveSubscription(
                            userId: authState.userProfile.userId.toString()));
                  }
                  if (Navigator.canPop(screenContext)) {
                    Navigator.of(screenContext).pop();
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double appBarHeight = kToolbarHeight;
    final double totalTopPadding = statusBarHeight + appBarHeight;

    return MultiBlocListener(
      listeners: [
        BlocListener<SubscriptionBloc, SubscriptionState>(
          listener: (context, state) {
            log("[UpgradeScreen] SubscriptionBloc Listener: State is ${state.runtimeType}");
            _updateCurrentActivePlanIdFromState();
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            log("[UpgradeScreen] AuthBloc Listener: State is ${state.runtimeType}");
            if (state is UserProfileLoaded) {
              context.read<SubscriptionBloc>().add(FetchUserActiveSubscription(
                  userId: state.userProfile.id.toString()));
            } else {
              if (_currentActivePlanId != null) {
                setState(() {
                  _currentActivePlanId = null;
                });
                log("[UpgradeScreen] AuthBloc Listener: Cleared _currentActivePlanId (Unauthenticated).");
              }
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const TextWidget(
            text: 'Upgrade Subscription',
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.w600,
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        extendBodyBehindAppBar: true,
        backgroundColor: ColorName.darkColor,
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            Padding(
              padding: EdgeInsets.only(top: totalTopPadding),
              child: BlocBuilder<PackagePlanBloc, PackagePlanState>(
                builder: (context, state) {
                  if (state is PackagePlanLoading ||
                      state is PackagePlanInitial) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: ColorName.primaryColor),
                    );
                  } else if (state is AllPackagePlansLoaded) {
                    if (state.packages.isEmpty) {
                      return const Center(
                        child: TextWidget(
                          text:
                              'No subscription plans available at the moment.',
                          color: Colors.white70,
                          fontSize: 16,
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    List<PackagePlan> displayPackages =
                        List.from(state.packages);
                    displayPackages.sort((a, b) => a.price.compareTo(b.price));

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 20.0),
                      itemCount: displayPackages.length,
                      itemBuilder: (context, index) {
                        final package = displayPackages[index];
                        final bool isCurrentPlan =
                            package.id == _currentActivePlanId;

                        return _buildVerticalPackageCard(
                          context,
                          package: package,
                          isCurrentActivePlan: isCurrentPlan,
                          onGetNowPressed: () {
                            final authState = context.read<AuthBloc>().state;
                            final subscriptionState =
                                context.read<SubscriptionBloc>().state;

                            String? currentPlanIdFromState;
                            String? subscriptionRecordIdFromState;
                            bool isUserSubscribedAndActive = false;

                            if (authState is UserProfileLoaded &&
                                subscriptionState is UserSubscriptionLoaded &&
                                subscriptionState.subscriptionDetail
                                    .isEffectivelyActiveForDisplay) {
                              currentPlanIdFromState = subscriptionState
                                  .subscriptionDetail.package.id;
                              subscriptionRecordIdFromState =
                                  subscriptionState.subscriptionDetail.id;
                              isUserSubscribedAndActive = true;
                            }

                            if (isCurrentPlan) {
                              app_snackbar.showSnackBar(context,
                                  "This is already your current plan.");
                              return;
                            }
                            bool isActuallyAnUpgrade = true;

                            log("[UpgradeScreen OnTap] Selected Package: ${package.name}, ID: ${package.id}");
                            log("[UpgradeScreen OnTap] Current Active Plan ID from state: $currentPlanIdFromState");
                            log("[UpgradeScreen OnTap] isUserSubscribedAndActive: $isUserSubscribedAndActive");
                            log("[UpgradeScreen OnTap] isActuallyAnUpgrade: $isActuallyAnUpgrade");
                            log("[UpgradeScreen OnTap] subscriptionRecordIdFromState to be passed: ${isActuallyAnUpgrade ? subscriptionRecordIdFromState : null}");

                            _launchInteractivePackageSubscriptionFlow(
                              context,
                              package,
                              isUpgrade: isActuallyAnUpgrade,
                              currentSubscriptionRecordId: isActuallyAnUpgrade
                                  ? subscriptionRecordIdFromState
                                  : null,
                            );
                          },
                        );
                      },
                    );
                  } else if (state is PackagePlanError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: TextWidget(
                          text:
                              'Error loading plans: ${state.message}\nPlease try again later.',
                          color: Colors.redAccent,
                          fontSize: 16,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return const Center(
                    child: TextWidget(
                        text: 'Loading plans...', color: Colors.white70),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalPackageCard(
    BuildContext context, {
    required PackagePlan package,
    required VoidCallback onGetNowPressed,
    bool isCurrentActivePlan = false,
  }) {
    double price = package.price;
    Color cardBackgroundColor = ColorName.darkColor;
    Color titleColor = ColorName.primaryColor;
    Color priceColor = Colors.white;
    Color featureTextColor = Colors.white70;
    Color buttonBackgroundColor = ColorName.primaryColor;
    Color buttonContentColor = ColorName.darkColor ?? Colors.black;

    List<String> visibleOffers =
        package.offers.where((offer) => offer.trim().isNotEmpty).toList();
    bool hasVisibleOffers = visibleOffers.isNotEmpty;

    List<String> includedKnownEntities = knownEntities
        .where((knownEntityKey) =>
            package.parsedEntities.contains(knownEntityKey.toLowerCase()))
        .toList();
    bool packageContainsAnyKnownEntities = includedKnownEntities.isNotEmpty;

    bool showIncludedHeader =
        hasVisibleOffers || packageContainsAnyKnownEntities;

    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.only(bottom: 16.0),
      color: cardBackgroundColor.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
        side: isCurrentActivePlan
            ? BorderSide(color: ColorName.primaryColor, width: 2.0)
            : BorderSide(
                color: Colors.white.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCurrentActivePlan)
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorName.primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const TextWidget(
                    text: 'Current Plan',
                    fontSize: 10,
                    color: ColorName.darkColor,
                    weight: FontWeight.bold,
                  ),
                ),
              ),
            if (isCurrentActivePlan) const SizedBox(height: 8),
            TextWidget(
              text: capitalizeWords(package.name),
              fontSize: 20,
              color: titleColor,
              weight: FontWeight.w700,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            if (package.overview.isNotEmpty)
              TextWidget(
                text: package.overview.capitalizeFirstLetter(),
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.8),
                lineHeight: 1.4,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4, right: 2),
                        child: TextWidget(
                          text: 'Br.',
                          fontSize: 16,
                          color: priceColor.withValues(alpha: 0.8),
                          weight: FontWeight.w600,
                        ),
                      ),
                      TextWidget(
                        text: price.toStringAsFixed(0),
                        fontSize: 30,
                        color: priceColor,
                        weight: FontWeight.w700,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4, left: 4),
                        child: TextWidget(
                          text: '/${package.duration} days',
                          fontSize: 13,
                          color: priceColor.withValues(alpha: 0.7),
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                ButtonWidget(
                  height: 45,
                  width: isCurrentActivePlan ? 120 : 110,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: isCurrentActivePlan
                      ? Colors.grey.shade700
                      : buttonBackgroundColor,
                  onPressed: onGetNowPressed,
                  child: TextWidget(
                    text: isCurrentActivePlan ? 'Selected' : 'Get Now',
                    fontSize: 14,
                    weight: FontWeight.w700,
                    color: ColorName.darkColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Divider(color: Colors.white.withValues(alpha: 0.15)),
            const SizedBox(height: 10),
            if (showIncludedHeader) ...[
              const TextWidget(
                  text: "What's Included:",
                  color: Colors.white,
                  weight: FontWeight.w600,
                  fontSize: 14),
              const SizedBox(height: 8),
            ],
            ...visibleOffers.map((offerText) {
              return _buildFeatureCheckMark(
                text: capitalizeWords(offerText),
                isChecked: true,
                textColor: featureTextColor,
              );
            }),
            if (hasVisibleOffers && knownEntities.isNotEmpty)
              const SizedBox(height: 4),
            if (knownEntities.isNotEmpty)
              ...knownEntities.map((entityKey) {
                bool isIncluded =
                    package.parsedEntities.contains(entityKey.toLowerCase());
                String displayText = entityKey
                    .split(' ')
                    .map((word) => word.isNotEmpty
                        ? word[0].toUpperCase() + word.substring(1)
                        : '')
                    .join(' ');
                return _buildFeatureCheckMark(
                  text: displayText,
                  isChecked: isIncluded,
                  textColor: featureTextColor,
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCheckMark({
    required String text,
    required bool isChecked,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(
              isChecked
                  ? Icons.check_circle_outline_rounded
                  : Icons.highlight_off_rounded,
              color: isChecked
                  ? Colors.greenAccent.shade400
                  : Colors.grey.shade600,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextWidget(
              text: text,
              fontSize: 13,
              color: isChecked ? textColor : textColor.withValues(alpha: 0.6),
              lineHeight: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
