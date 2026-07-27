import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/package-plan/package_plan_bloc.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/core/constants/entity_constants.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../config/router.dart';
import 'confirmation_dialog_bottom_sheet.dart';

class PackagesList extends StatefulWidget {
  const PackagesList({super.key});

  @override
  State<PackagesList> createState() => _PackagesListState();
}

class _PackagesListState extends State<PackagesList> {
  String _determinedRecommendedPackageId = '';
  PackagePlan? _currentPackageForSubscriptionCheck;
  String? _loadingPackageId;

  @override
  void initState() {
    super.initState();
    context.read<PackagePlanBloc>().add(FetchAllPackagePlans());
    log("[DEBUG] PackagesList initState: FetchAllPackagePlans dispatched.");
  }

  void _determineRecommendedPackage(List<PackagePlan> packages) {
    log("[DEBUG] _determineRecommendedPackage called with ${packages.length} packages.");
    if (!mounted) {
      log("[DEBUG] _determineRecommendedPackage: Widget not mounted, aborting.");
      return;
    }

    if (packages.isEmpty) {
      log("[DEBUG] Packages list is empty. Setting recommendedId to ''.");
      if (_determinedRecommendedPackageId != '') {
        setState(() {
          _determinedRecommendedPackageId = '';
        });
      }
      return;
    }

    List<PackagePlan> sortedPackages = List.from(packages);
    sortedPackages.sort((a, b) => a.price.compareTo(b.price));

    log("[DEBUG] Sorted Packages by Price (for recommendation logic):");
    for (var pkg in sortedPackages) {
      log("[DEBUG]   ID: ${pkg.id}, Price: ${pkg.price}, Name: ${pkg.name}");
    }

    int recommendedIndex;
    if (sortedPackages.length == 1) {
      recommendedIndex = 0;
    } else if (sortedPackages.length % 2 == 0) {
      recommendedIndex = (sortedPackages.length ~/ 2) - 1;
    } else {
      recommendedIndex = (sortedPackages.length / 2).floor();
    }

    if (recommendedIndex < 0) recommendedIndex = 0;
    if (recommendedIndex >= sortedPackages.length) {
      recommendedIndex =
          sortedPackages.isNotEmpty ? sortedPackages.length - 1 : 0;
    }

    String newRecommendedId = '';
    if (sortedPackages.isNotEmpty && recommendedIndex < sortedPackages.length) {
      newRecommendedId = sortedPackages[recommendedIndex].id;
      log("[DEBUG] Potential newRecommendedId: $newRecommendedId (Package Name: ${sortedPackages[recommendedIndex].name}, Index: $recommendedIndex)");
    } else {
      log("[DEBUG] sortedPackages is empty or index out of bounds after attempting to pick recommended.");
    }

    if (_determinedRecommendedPackageId != newRecommendedId) {
      log("[DEBUG] Updating _determinedRecommendedPackageId FROM '$_determinedRecommendedPackageId' TO '$newRecommendedId'");
      setState(() {
        _determinedRecommendedPackageId = newRecommendedId;
      });
    } else {
      log("[DEBUG] _determinedRecommendedPackageId is ALREADY '$newRecommendedId'.");
    }
  }

  void _handleGetNowPressed(BuildContext context, PackagePlan package) {
    final authBloc = context.read<AuthBloc>();
    final AuthState currentAuthState = authBloc.state;

    setState(() {
      _currentPackageForSubscriptionCheck = package;
      _loadingPackageId = package.id;
    });

    log("[DEBUG] _handleGetNowPressed for package: ${package.name}. Current AuthState: ${currentAuthState.runtimeType}. Loading button for package ID: ${package.id}");

    if (currentAuthState is UserProfileLoaded) {
      log("[DEBUG] User profile already loaded. User ID: ${currentAuthState.userProfile.userId}. Dispatching CheckPackageSubscriptionStatus.");
      context.read<SubscriptionBloc>().add(
            CheckPackageSubscriptionStatus(
              userId: currentAuthState.userProfile.userId.toString(),
              packageId: package.id,
            ),
          );
    } else if (currentAuthState is LoginSuccess) {
      log("[DEBUG] User is in LoginSuccess state (email: ${currentAuthState.userEmail}). Dispatching FetchUserProfile first.");
      authBloc.add(FetchUserProfile(email: currentAuthState.userEmail));
    } else {
      log("[DEBUG] User is not authenticated. Showing login prompt.");
      setState(() {
        _currentPackageForSubscriptionCheck = null;
        _loadingPackageId = null;
      });
      _showLoginPromptDialog(context, package);
    }
  }

  void _navigateToSubscriptionScreen(
      BuildContext context, PackagePlan package) {
    context.pushNamed(RouteName.packageDetail, extra: package);
  }

  void _showLoginPromptDialog(BuildContext context, PackagePlan package) {
    final currentScreenContext = context;
    showReusableConfirmationBottomSheet(
      context: currentScreenContext,
      iconData: Icons.login_rounded,
      iconColor: ColorName.primaryColor,
      title: 'Login Required',
      description:
          'To subscribe to the "${capitalizeWords(package.name)}" package, please log in or create an account first.',
      actions: [
        BottomSheetAction(
          text: 'CANCEL',
          onPressed: () {},
          isPrimary: false,
        ),
        BottomSheetAction(
          text: 'LOGIN / REGISTER',
          onPressed: () {
            GoRouter.of(currentScreenContext).goNamed(RouteName.login);
            log("[DEBUG] Navigating to Login Screen from reusable bottom sheet.");
          },
          isPrimary: true,
        ),
      ],
    );
  }

  void _showAlreadySubscribedSheet(BuildContext context, String packageName) {
    showReusableConfirmationBottomSheet(
      context: context,
      iconData: Icons.check_circle_outline,
      iconColor: ColorName.primaryColor,
      title: 'Already Subscribed',
      description:
          'You are already subscribed to the "${capitalizeWords(packageName)}" package.',
      actions: [
        BottomSheetAction(
          text: 'OK',
          onPressed: () {},
          isPrimary: true,
        ),
      ],
    );
  }

  void _showErrorSheet(BuildContext context, String message) {
    showReusableConfirmationBottomSheet(
      context: context,
      iconData: Icons.error_outline,
      iconColor: Colors.redAccent,
      title: 'Error',
      description: message,
      actions: [
        BottomSheetAction(
          text: 'OK',
          onPressed: () {},
          isPrimary: true,
        ),
      ],
    );
  }

  void _showSubscriptionNotificationSheet(
      BuildContext context, PackagePlan package) {
    final currentScreenContext = context;
    showReusableConfirmationBottomSheet(
      context: currentScreenContext,
      iconData: Icons.payment_rounded,
      iconColor: ColorName.primaryColor,
      title: 'Subscription Notice',
      description:
          'You are about to subscribe to the "${capitalizeWords(package.name)}" package:\n\n'
          '1. Price: ETB ${package.price.toStringAsFixed(0)} for ${package.duration} days.\n'
          '2. You will be redirected to confirm your subscription and upload payment proof.\n\n'
          'Please confirm to proceed.',
      actions: [
        BottomSheetAction(
          text: 'CANCEL',
          onPressed: () {},
          isPrimary: false,
        ),
        BottomSheetAction(
          text: 'PROCEED',
          onPressed: () {
            _navigateToSubscriptionScreen(currentScreenContext, package);
          },
          isPrimary: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    log("[BUILD] PackagesList BUILD called. Current _determinedRecommendedPackageId: '$_determinedRecommendedPackageId'");

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            log("[LISTENER AuthBloc] State: ${authState.runtimeType}, CurrentPackageForCheck: ${_currentPackageForSubscriptionCheck?.name}");
            if (authState is UserProfileLoaded &&
                _currentPackageForSubscriptionCheck != null) {
              log("[LISTENER AuthBloc] UserProfileLoaded. User ID: ${authState.userProfile.userId}. Dispatching CheckPackageSubscriptionStatus.");
              context.read<SubscriptionBloc>().add(
                    CheckPackageSubscriptionStatus(
                      userId: authState.userProfile.userId.toString(),
                      packageId: _currentPackageForSubscriptionCheck!.id,
                    ),
                  );
            } else if (authState is UserProfileError &&
                _currentPackageForSubscriptionCheck != null) {
              log("[LISTENER AuthBloc] UserProfileError. Error: ${authState.message}");
              _showErrorSheet(
                  context, "Could not verify your profile. Please try again.");
              setState(() {
                _loadingPackageId = null;
                _currentPackageForSubscriptionCheck = null;
              });
            }
          },
        ),
        BlocListener<SubscriptionBloc, SubscriptionState>(
          listener: (context, subscriptionState) {
            log("[LISTENER SubscriptionBloc] State: ${subscriptionState.runtimeType}, CurrentPackage: ${_currentPackageForSubscriptionCheck?.name}, LoadingID: $_loadingPackageId");

            if (_loadingPackageId != null &&
                subscriptionState is! SubscriptionLoading) {
              setState(() {
                _loadingPackageId = null;
              });
            }

            if (_currentPackageForSubscriptionCheck == null) {
              log("[LISTENER SubscriptionBloc] _currentPackageForSubscriptionCheck is null, skipping further response actions.");
              return;
            }

            if (subscriptionState is PackageSubscriptionStatusChecked) {
              log("[LISTENER SubscriptionBloc] PackageSubscriptionStatusChecked for ${_currentPackageForSubscriptionCheck!.name}");
              _showAlreadySubscribedSheet(
                  context, _currentPackageForSubscriptionCheck!.name);
              setState(() {
                _currentPackageForSubscriptionCheck = null;
              });
            } else if (subscriptionState is NotSubscribed) {
              log("[LISTENER SubscriptionBloc] NotSubscribed for ${_currentPackageForSubscriptionCheck!.name}");
              _showSubscriptionNotificationSheet(
                  context, _currentPackageForSubscriptionCheck!);
              setState(() {
                _currentPackageForSubscriptionCheck = null;
              });
            } else if (subscriptionState is SubscriptionError) {
              log("[LISTENER SubscriptionBloc] SubscriptionError for ${_currentPackageForSubscriptionCheck?.name}: ${subscriptionState.message}");
              _showErrorSheet(context,
                  "Subscription check failed: ${subscriptionState.message}");
              setState(() {
                _currentPackageForSubscriptionCheck = null;
              });
            } else if (subscriptionState is SubscriptionLoading) {
              log("[LISTENER SubscriptionBloc] SubscriptionLoading...");
            }
          },
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 0),
              child: TextWidget(
                text: 'Our Plans',
                color: Colors.white,
                fontSize: 24,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            BlocConsumer<PackagePlanBloc, PackagePlanState>(
              listener: (context, state) {
                log("[CONSUMER PackagePlanBloc LISTENER] State is ${state.runtimeType}");
                if (state is AllPackagePlansLoaded) {
                  log("[CONSUMER PackagePlanBloc LISTENER] AllPackagePlansLoaded with ${state.packages.length} packages. Calling _determineRecommendedPackage.");
                  _determineRecommendedPackage(state.packages);
                } else if (state is PackagePlanError) {
                  log("[CONSUMER PackagePlanBloc LISTENER] PackagePlanError - ${state.message}");
                }
              },
              builder: (context, state) {
                log("[CONSUMER PackagePlanBloc BUILDER] State is ${state.runtimeType}. _determinedRecommendedPackageId = '$_determinedRecommendedPackageId'");
                if (state is PackagePlanLoading ||
                    state is PackagePlanInitial) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(
                          color: ColorName.primaryColor),
                    ),
                  );
                } else if (state is AllPackagePlansLoaded) {
                  if (state.packages.isEmpty) {
                    log("[CONSUMER PackagePlanBloc BUILDER] AllPackagePlansLoaded but packages list is empty.");
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: TextWidget(
                          text: 'No packages available at the moment.',
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  log("[CONSUMER PackagePlanBloc BUILDER] AllPackagePlansLoaded with ${state.packages.length} packages. _determinedRecommendedPackageId = '$_determinedRecommendedPackageId'");

                  List<PackagePlan> displayPackages = List.from(state.packages);
                  displayPackages.sort((a, b) => a.price.compareTo(b.price));
                  log("[CONSUMER PackagePlanBloc BUILDER] Packages sorted for display by price.");

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                    child: Row(
                      children: displayPackages.asMap().entries.map((entry) {
                        int index = entry.key;
                        PackagePlan package = entry.value;

                        bool isFeatured =
                            package.id == _determinedRecommendedPackageId;
                        log("[MAP BUILDER] Package '${capitalizeWords(package.name)}' (ID: ${package.id}). isFeatured: $isFeatured");
                        return _buildPackageCard(
                          context,
                          package: package,
                          isFeatured: isFeatured,
                          isFirstCard: index == 0,
                        );
                      }).toList(),
                    ),
                  );
                } else if (state is PackagePlanError) {
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: TextWidget(
                        text: 'Error loading plans: ${state.message}',
                        color: Colors.redAccent,
                        fontSize: 16,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                log("[CONSUMER PackagePlanBloc BUILDER] Fallback - returning 'Loading plans...' text.");
                return const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: TextWidget(
                      text: 'Loading plans...',
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(
    BuildContext context, {
    required PackagePlan package,
    bool isFeatured = false,
    bool isFirstCard = false,
  }) {
    double price = package.price;
    Color textColor = isFeatured ? Colors.black : ColorName.primaryColor;
    Color subtitleColor =
        isFeatured ? Colors.black.withValues(alpha: 0.85) : Colors.white70;
    Color featureTextColor = isFeatured
        ? Colors.black.withValues(alpha: 0.75)
        : ColorName.blurWhiteColor;

    Color buttonBackgroundColor =
        isFeatured ? Colors.white : ColorName.primaryColor;
    Color buttonContentColor =
        isFeatured ? Colors.black : ColorName.darkColor ?? Colors.black;

    bool isLoading = _loadingPackageId == package.id;

    return Container(
      width: 240,
      margin: EdgeInsets.only(
          left: isFirstCard ? 0 : 8, right: 8, top: 10, bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isFeatured ? ColorName.primaryColor : ColorName.darkColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            blurRadius: isFeatured ? 15 : 10,
            color: isFeatured
                ? ColorName.primaryColor.withValues(alpha: 0.5)
                : Colors.black.withValues(alpha: 0.3),
            spreadRadius: isFeatured ? 4 : 1,
            offset: Offset(0, isFeatured ? 6 : 3),
          ),
        ],
        border: isFeatured
            ? Border.all(color: Colors.black.withValues(alpha: 0.2), width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFeatured)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const TextWidget(
                  text: 'Recommended',
                  fontSize: 10,
                  color: Colors.black,
                  weight: FontWeight.bold,
                ),
              ),
            ),
          if (isFeatured) const SizedBox(height: 5),
          TextWidget(
            text: capitalizeWords(package.name),
            fontSize: 20,
            color: textColor,
            weight: FontWeight.w700,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 6, right: isFeatured ? 2 : 3),
                child: TextWidget(
                  text: 'Br.',
                  fontSize: isFeatured ? 15 : 16,
                  color: subtitleColor,
                  weight: FontWeight.w600,
                ),
              ),
              TextWidget(
                text: price.toStringAsFixed(0),
                fontSize: isFeatured ? 34 : 36,
                color: subtitleColor,
                weight: FontWeight.w700,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 4),
                child: TextWidget(
                  text: '/${package.duration}d',
                  fontSize: 13,
                  color:
                      subtitleColor.withValues(alpha: isFeatured ? 0.9 : 0.7),
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...package.offers
              .where((offer) => offer.trim().isNotEmpty)
              .map((offerText) {
            return _buildCheckMark(
              text: capitalizeWords(offerText),
              isChecked: true,
              isFeatured: isFeatured,
              isOffer: true,
              textColor: featureTextColor,
            );
          }),
          if (package.offers.where((o) => o.trim().isNotEmpty).isNotEmpty &&
              knownEntities.any((entity) =>
                  package.parsedEntities.contains(entity.toLowerCase())))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(
                color: isFeatured
                    ? Colors.black.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.15),
                thickness: 1,
              ),
            ),
          ...knownEntities.map((entityKey) {
            bool isIncluded =
                package.parsedEntities.contains(entityKey.toLowerCase());
            String displayText = entityKey
                .split(' ')
                .map((word) => word.isNotEmpty
                    ? word[0].toUpperCase() + word.substring(1)
                    : '')
                .join(' ');
            return _buildCheckMark(
              text: displayText,
              isChecked: isIncluded,
              isFeatured: isFeatured,
              isOffer: false,
              textColor: featureTextColor,
            );
          }),
          const SizedBox(height: 25),
          Center(
            child: ButtonWidget(
              height: 40,
              width: 140,
              verticalPadding: 0,
              borderRadius: BorderRadius.circular(20),
              backgroundColor: buttonBackgroundColor,
              onPressed: isLoading
                  ? null
                  : () => _handleGetNowPressed(context, package),
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(buttonContentColor),
                      ),
                    )
                  : TextWidget(
                      text: 'Get Now',
                      fontSize: 15,
                      weight: FontWeight.w700,
                      color: buttonContentColor,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckMark({
    required String text,
    required bool isChecked,
    bool isFeatured = false,
    bool isOffer = false,
    required Color textColor,
  }) {
    Color iconColor;
    String iconAsset =
        isChecked ? Assets.svgs.checkMark : Assets.svgs.closeMark;

    if (isChecked) {
      if (isOffer) {
        iconColor = isFeatured
            ? Colors.black.withValues(alpha: 0.7)
            : Colors.amber.shade700;
      } else {
        iconColor = isFeatured
            ? Colors.black.withValues(alpha: 0.7)
            : Colors.greenAccent.shade400;
      }
    } else {
      iconColor = isFeatured
          ? Colors.black.withValues(alpha: 0.5)
          : Colors.redAccent.shade200.withValues(alpha: 0.8);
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
              text: text,
              fontSize: 13,
              color: textColor,
              lineHeight: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
