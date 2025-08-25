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
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/presentation/modals/interactive_package_detail_modal.dart';
import 'package:yerase/bloc/package_subscription_bloc/package_subscription_bloc.dart';
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';

import '../../bloc/subscription/subscription_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../config/router.dart';

const List<String> KNOWN_ENTITIES_ORDERED_FOR_MODAL_LAUNCHER = [
  "course",
  "meal plan",
  "audio book",
  "schedule appointment",
];

class ModalPackagesListLauncher extends StatefulWidget {
  final String? title;
  final bool isHorizontallyScrollable;

  const ModalPackagesListLauncher({
    super.key,
    this.title,
    this.isHorizontallyScrollable = true,
  });

  @override
  State<ModalPackagesListLauncher> createState() => _ModalPackagesListLauncherState();
}

class _ModalPackagesListLauncherState extends State<ModalPackagesListLauncher> {
  String _determinedRecommendedPackageId = '';
  PackagePlan? _currentPackageForSubscriptionCheck;
  String? _loadingPackageId;

  @override
  void initState() {
    super.initState();
    context.read<PackagePlanBloc>().add(FetchAllPackagePlans());
    log("[DEBUG] ModalPackagesListLauncher initState: FetchAllPackagePlans dispatched.");
  }

  void _determineRecommendedPackage(List<PackagePlan> packages) {
    log("[DEBUG] _determineRecommendedPackage (ModalLauncher) called with ${packages.length} packages.");
    if (!mounted) {
      log("[DEBUG] _determineRecommendedPackage (ModalLauncher): Widget not mounted, aborting.");
      return;
    }

    if (packages.isEmpty) {
      log("[DEBUG] Packages list (ModalLauncher) is empty. Setting recommendedId to ''.");
      if (_determinedRecommendedPackageId != '') {
        setState(() {
          _determinedRecommendedPackageId = '';
        });
      }
      return;
    }

    List<PackagePlan> sortedPackages = List.from(packages);
    if (widget.isHorizontallyScrollable) {
      sortedPackages.sort((a, b) => a.price.compareTo(b.price));
    }

    log("[DEBUG] Sorted Packages (ModalLauncher, if horizontal):");
    for (var pkg in sortedPackages) {
      log("[DEBUG]   ID: ${pkg.id}, Price: ${pkg.price}, Name: ${pkg.name}");
    }

    int recommendedIndex;
    if (sortedPackages.length == 1) {
      recommendedIndex = 0;
    } else if (sortedPackages.length % 2 == 0) {
      recommendedIndex = (widget.isHorizontallyScrollable ? (sortedPackages.length ~/ 2) - 1 : 0);
    } else {
      recommendedIndex = (widget.isHorizontallyScrollable ? (sortedPackages.length / 2).floor() : 0);
    }

    if (recommendedIndex < 0) recommendedIndex = 0;
    if (recommendedIndex >= sortedPackages.length) {
      recommendedIndex = sortedPackages.isNotEmpty ? sortedPackages.length - 1 : 0;
    }

    String newRecommendedId = '';
    if (sortedPackages.isNotEmpty && recommendedIndex < sortedPackages.length) {
      newRecommendedId = sortedPackages[recommendedIndex].id;
      log("[DEBUG] Potential newRecommendedId (ModalLauncher): $newRecommendedId (Package Name: ${sortedPackages[recommendedIndex].name}, Index: $recommendedIndex)");
    } else {
      log("[DEBUG] sortedPackages (ModalLauncher) is empty or index out of bounds after attempting to pick recommended.");
    }

    if (_determinedRecommendedPackageId != newRecommendedId) {
      log("[DEBUG] Updating _determinedRecommendedPackageId (ModalLauncher) FROM '$_determinedRecommendedPackageId' TO '$newRecommendedId'");
      setState(() {
        _determinedRecommendedPackageId = newRecommendedId;
      });
    } else {
      log("[DEBUG] _determinedRecommendedPackageId (ModalLauncher) is ALREADY '$newRecommendedId'.");
    }
  }

  void _handleGetNowPressed(BuildContext context, PackagePlan package) {
    final authBloc = context.read<AuthBloc>();
    final AuthState currentAuthState = authBloc.state;

    if(mounted) {
      setState(() {
        _currentPackageForSubscriptionCheck = package;
        _loadingPackageId = package.id;
      });
    }

    log("[DEBUG] _handleGetNowPressed (ModalLauncher) for package: ${package.name}. Current AuthState: ${currentAuthState.runtimeType}. Loading button for package ID: ${package.id}");

    if (currentAuthState is UserProfileLoaded) {
      log("[DEBUG] User profile (ModalLauncher) already loaded. User ID: ${currentAuthState.userProfile.userId}. Dispatching CheckPackageSubscriptionStatus.");
      context.read<SubscriptionBloc>().add(
        CheckPackageSubscriptionStatus(
          userId: currentAuthState.userProfile.userId.toString(),
          packageId: package.id,
        ),
      );
    } else if (currentAuthState is LoginSuccess) {
      log("[DEBUG] User (ModalLauncher) is in LoginSuccess state (email: ${currentAuthState.userEmail}). Dispatching FetchUserProfile first.");
      authBloc.add(FetchUserProfile(email: currentAuthState.userEmail));
    } else {
      log("[DEBUG] User (ModalLauncher) is not authenticated. Showing login prompt.");
      if(mounted) {
        setState(() {
          _currentPackageForSubscriptionCheck = null;
          _loadingPackageId = null;
        });
      }
      _showLoginPromptDialog(context, package);
    }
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
            log("[DEBUG] Navigating to Login Screen (ModalLauncher) from reusable bottom sheet.");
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

  void _showSubscriptionNotificationSheet(BuildContext modalContext, PackagePlan package) {
    Widget descriptionContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'You are about to subscribe to the "${capitalizeWords(package.name)}" package:',
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85), height: 1.5),
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 10),
        Text(
          '1. Price: ETB ${package.price.toStringAsFixed(0)} for ${package.duration} days.',
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85), height: 1.5),
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 4),
        Text(
          '2. Next, you\'ll confirm details and upload payment proof.',
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85), height: 1.5),
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 15),
        Text(
          'Please confirm to proceed.',
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85), height: 1.5),
          textAlign: TextAlign.left,
        ),
      ],
    );

    showReusableConfirmationBottomSheet(
      context: modalContext,
      iconData: Icons.payment_rounded,
      iconColor: ColorName.primaryColor,
      title: 'Subscription Notice',
      actions: [
        BottomSheetAction(
          text: 'CANCEL',
          onPressed: () {},
          isPrimary: false,
        ),
        BottomSheetAction(
          text: 'PROCEED',
          onPressed: () {
            _launchInteractivePackageSubscriptionFlow(modalContext, package);
          },
          isPrimary: true,
        ),
      ],
    );
  }

  void _launchInteractivePackageSubscriptionFlow(BuildContext screenContext, PackagePlan package) {
    showModalBottomSheet(
      context: screenContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(screenContext).size.height * 0.9),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
      builder: (BuildContext bottomSheetBuilderContext) {
        return BlocProvider.value(
          value: BlocProvider.of<PackageSubscriptionBloc>(screenContext),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
            child: Container(
              color: ColorName.darkColor,
              child: InteractivePackageDetailModal(
                packagePlan: package,
                onSubscriptionSuccess: (message) {
                  Navigator.of(bottomSheetBuilderContext).pop();
                  app_snackbar.showSnackBar(screenContext, message);
                  if (Navigator.canPop(screenContext)) {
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
    log("[BUILD] ModalPackagesListLauncher BUILD called. _determinedRecommendedPackageId: '$_determinedRecommendedPackageId'");
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            log("[LISTENER AuthBloc (ModalLauncher)] State: ${authState.runtimeType}, CurrentPackageForCheck: ${_currentPackageForSubscriptionCheck?.name}");
            if (authState is UserProfileLoaded && _currentPackageForSubscriptionCheck != null) {
              log("[LISTENER AuthBloc (ModalLauncher)] UserProfileLoaded. User ID: ${authState.userProfile.userId}. Dispatching CheckPackageSubscriptionStatus.");
              context.read<SubscriptionBloc>().add(
                CheckPackageSubscriptionStatus(
                  userId: authState.userProfile.userId.toString(),
                  packageId: _currentPackageForSubscriptionCheck!.id,
                ),
              );
            } else if (authState is UserProfileError && _currentPackageForSubscriptionCheck != null) {
              log("[LISTENER AuthBloc (ModalLauncher)] UserProfileError. Error: ${authState.message}");
              _showErrorSheet(context, "Could not verify your profile. Please try again.");
              if (mounted) {
                setState(() {
                  _loadingPackageId = null;
                  _currentPackageForSubscriptionCheck = null;
                });
              }
            }
          },
        ),
        BlocListener<SubscriptionBloc, SubscriptionState>(
          listener: (context, subscriptionState) {
            log("[LISTENER SubscriptionBloc (ModalLauncher)] State: ${subscriptionState.runtimeType}, CurrentPackage: ${_currentPackageForSubscriptionCheck?.name}, LoadingID: $_loadingPackageId");

            if (_loadingPackageId != null && !(subscriptionState is SubscriptionLoading)) {
              if (mounted) {
                setState(() {
                  _loadingPackageId = null;
                });
              }
            }

            if (_currentPackageForSubscriptionCheck == null) {
              log("[LISTENER SubscriptionBloc (ModalLauncher)] _currentPackageForSubscriptionCheck is null, skipping further response actions.");
              return;
            }

            if (subscriptionState is PackageSubscriptionStatusChecked) {
              log("[LISTENER SubscriptionBloc (ModalLauncher)] PackageSubscriptionStatusChecked for ${_currentPackageForSubscriptionCheck!.name}");
              _showAlreadySubscribedSheet(context, _currentPackageForSubscriptionCheck!.name);
              if (mounted) { setState(() { _currentPackageForSubscriptionCheck = null; });}
            } else if (subscriptionState is NotSubscribed) {
              log("[LISTENER SubscriptionBloc (ModalLauncher)] NotSubscribed for ${_currentPackageForSubscriptionCheck!.name}");
              _showSubscriptionNotificationSheet(context, _currentPackageForSubscriptionCheck!);
              if (mounted) { setState(() { _currentPackageForSubscriptionCheck = null; });}
            } else if (subscriptionState is SubscriptionError) {
              log("[LISTENER SubscriptionBloc (ModalLauncher)] SubscriptionError for ${_currentPackageForSubscriptionCheck?.name}: ${subscriptionState.message}");
              _showErrorSheet(context, "Subscription check failed: ${subscriptionState.message}");
              if (mounted) { setState(() { _currentPackageForSubscriptionCheck = null; });}
            } else if (subscriptionState is SubscriptionLoading) {
              log("[LISTENER SubscriptionBloc (ModalLauncher)] SubscriptionLoading...");
            }
          },
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.title != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextWidget(
                  text: widget.title!,
                  color: Colors.white,
                  fontSize: 22,
                  weight: FontWeight.w700,
                ),
              ),
            if (widget.title != null) const SizedBox(height: 10),
            BlocConsumer<PackagePlanBloc, PackagePlanState>(
              listener: (context, state) {
                log("[CONSUMER PackagePlanBloc (ModalLauncher) LISTENER] State is ${state.runtimeType}");
                if (state is AllPackagePlansLoaded) {
                  log("[CONSUMER PackagePlanBloc (ModalLauncher) LISTENER] AllPackagePlansLoaded with ${state.packages.length} packages. Calling _determineRecommendedPackage.");
                  _determineRecommendedPackage(state.packages);
                } else if (state is PackagePlanError) {
                  log("[CONSUMER PackagePlanBloc (ModalLauncher) LISTENER] PackagePlanError - ${state.message}");
                }
              },
              builder: (context, state) {
                log("[CONSUMER PackagePlanBloc (ModalLauncher) BUILDER] State is ${state.runtimeType}. _determinedRecommendedPackageId = '$_determinedRecommendedPackageId'");
                if (state is PackagePlanLoading || state is PackagePlanInitial) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(color: ColorName.primaryColor),
                    ),
                  );
                } else if (state is AllPackagePlansLoaded) {
                  if (state.packages.isEmpty) {
                    log("[CONSUMER PackagePlanBloc (ModalLauncher) BUILDER] AllPackagePlansLoaded but packages list is empty.");
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: TextWidget(
                          text: 'No packages available.',
                          color: Colors.white70,
                          fontSize: 16,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  log("[CONSUMER PackagePlanBloc (ModalLauncher) BUILDER] AllPackagePlansLoaded with ${state.packages.length} packages. _determinedRecommendedPackageId = '$_determinedRecommendedPackageId'");

                  List<PackagePlan> displayPackages = List.from(state.packages);
                  if (widget.isHorizontallyScrollable) {
                    displayPackages.sort((a, b) => a.price.compareTo(b.price));
                  }
                  log("[CONSUMER PackagePlanBloc (ModalLauncher) BUILDER] Packages sorted for display (if horizontal).");

                  if (widget.isHorizontallyScrollable) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                      child: Row(
                        children: displayPackages.asMap().entries.map((entry) {
                          int index = entry.key;
                          PackagePlan package = entry.value;
                          bool isFeatured = package.id == _determinedRecommendedPackageId;
                          return _buildPackageCard(
                            context,
                            package: package,
                            isFeatured: isFeatured,
                            isFirstCard: index == 0,
                            isHorizontallyScrolled: true,
                          );
                        }).toList(),
                      ),
                    );
                  } else {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                      itemCount: displayPackages.length,
                      itemBuilder: (listViewContext, index) {
                        PackagePlan package = displayPackages[index];
                        bool isFeatured = package.id == _determinedRecommendedPackageId;
                        return _buildPackageCard(
                          listViewContext,
                          package: package,
                          isFeatured: isFeatured,
                          isFirstCard: index == 0,
                          isHorizontallyScrolled: false,
                        );
                      },
                    );
                  }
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
                log("[CONSUMER PackagePlanBloc (ModalLauncher) BUILDER] Fallback - returning 'Loading plans...' text.");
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
        required bool isHorizontallyScrolled,
      }) {
    double price = package.price;
    Color textColor = isFeatured ? Colors.black : ColorName.primaryColor;
    Color subtitleColor = isFeatured ? Colors.black.withOpacity(0.85) : Colors.white70;
    Color featureTextColor = isFeatured ? Colors.black.withOpacity(0.75) : ColorName.blurWhiteColor;

    Color buttonBackgroundColor = isFeatured ? Colors.white : ColorName.primaryColor;
    Color buttonContentColor = isFeatured ? Colors.black : ColorName.darkColor ?? Colors.black;

    bool isLoading = _loadingPackageId == package.id;
    double cardWidth = isHorizontallyScrolled ? 240 : double.infinity;

    return Container(
      width: cardWidth,
      margin: isHorizontallyScrolled
          ? EdgeInsets.only(left: isFirstCard ? 0 : 8, right: 8, top: 10, bottom: 20)
          : const EdgeInsets.only(top: 0, bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isFeatured ? ColorName.primaryColor : ColorName.darkColor,
        borderRadius: BorderRadius.circular(isHorizontallyScrolled ? 25 : 15),
        boxShadow: [
          BoxShadow(
            blurRadius: isFeatured ? 12 : 8,
            color: isFeatured
                ? ColorName.primaryColor.withOpacity(0.4)
                : Colors.black.withOpacity(0.25),
            spreadRadius: isFeatured ? 3 : 1,
            offset: Offset(0, isFeatured ? 5 : 2),
          ),
        ],
        border: isFeatured ? Border.all(color: Colors.black.withOpacity(0.15), width: 1) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFeatured && isHorizontallyScrolled)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.15),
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
          if (isFeatured && isHorizontallyScrolled) const SizedBox(height: 5),

          TextWidget(
            text: capitalizeWords(package.name),
            fontSize: isHorizontallyScrolled ? 20 : 18,
            color: textColor,
            weight: FontWeight.w700,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: isHorizontallyScrolled ? 6 : 4, right: isFeatured ? 2 : 3),
                child: TextWidget(
                  text: 'Br.',
                  fontSize: isHorizontallyScrolled ? (isFeatured ? 15 : 16) : 14,
                  color: subtitleColor,
                  weight: FontWeight.w600,
                ),
              ),
              TextWidget(
                text: price.toStringAsFixed(0),
                fontSize: isHorizontallyScrolled ? (isFeatured ? 34 : 36) : 28,
                color: subtitleColor,
                weight: FontWeight.w700,
              ),
              Padding(
                padding: EdgeInsets.only(bottom: isHorizontallyScrolled ? 6 : 4, left: 4),
                child: TextWidget(
                  text: '/${package.duration}d',
                  fontSize: isHorizontallyScrolled ? 13 : 12,
                  color: subtitleColor.withOpacity(isFeatured ? 0.9 : 0.7),
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...package.offers.where((offer) => offer.trim().isNotEmpty).map((offerText) {
            return _buildCheckMark(
              text: capitalizeWords(offerText),
              isChecked: true,
              isFeatured: isFeatured,
              isOffer: true,
              textColor: featureTextColor,
            );
          }).toList(),

          if (package.offers.where((o) => o.trim().isNotEmpty).isNotEmpty &&
              KNOWN_ENTITIES_ORDERED_FOR_MODAL_LAUNCHER.any((entity) => package.parsedEntities.contains(entity.toLowerCase())))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Divider(
                color: isFeatured ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.1),
                thickness: 0.8,
              ),
            ),

          ...KNOWN_ENTITIES_ORDERED_FOR_MODAL_LAUNCHER.map((entityKey) {
            bool isIncluded = package.parsedEntities.contains(entityKey.toLowerCase());
            String displayText = entityKey
                .split(' ')
                .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
                .join(' ');
            return _buildCheckMark(
              text: displayText,
              isChecked: isIncluded,
              isFeatured: isFeatured,
              isOffer: false,
              textColor: featureTextColor,
            );
          }).toList(),
          const SizedBox(height: 20),

          Center(
            child: ButtonWidget(
              height: isHorizontallyScrolled ? 40 : 38,
              width: isHorizontallyScrolled ? 140 : double.infinity,
              verticalPadding: 0,
              borderRadius: BorderRadius.circular(isHorizontallyScrolled ? 20 : 12),
              backgroundColor: buttonBackgroundColor,
              onPressed: isLoading ? null : () => _handleGetNowPressed(context, package),
              child: isLoading
                  ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(buttonContentColor),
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
    String iconAsset = isChecked ? Assets.svgs.checkMark : Assets.svgs.closeMark;

    if (isChecked) {
      if (isOffer) {
        iconColor = isFeatured ? Colors.black.withOpacity(0.7) : Colors.amber.shade700;
      } else {
        iconColor = isFeatured ? Colors.black.withOpacity(0.7) : Colors.greenAccent.shade400;
      }
    } else {
      iconColor = isFeatured ? Colors.black.withOpacity(0.5) : Colors.grey.shade600;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconAsset,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            width: 15,
            height: 15,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextWidget(
              text: text,
              fontSize: 12,
              color: textColor,
              lineHeight: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}