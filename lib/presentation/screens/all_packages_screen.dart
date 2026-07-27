import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/package-plan/package_plan_bloc.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/constants/entity_constants.dart';
import 'package:yerase/utils/string_utils.dart';
import '../widgets/background_image_widget.dart';

class AllPackagesScreen extends StatefulWidget {
  const AllPackagesScreen({super.key});

  @override
  State<AllPackagesScreen> createState() => _AllPackagesScreenState();
}

class _AllPackagesScreenState extends State<AllPackagesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PackagePlanBloc>().add(FetchAllPackagePlans());
    log("[AllPackagesScreen] initState: FetchAllPackagePlans dispatched.");
  }

  void _handleGetNowPressed(BuildContext context, PackagePlan package) {
    log("[AllPackagesScreen] _handleGetNowPressed for package: ${package.name}. Navigating to PackageDetailScreen.");
    context.pushNamed(RouteName.packageDetail, extra: package);
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double appBarHeight = kToolbarHeight;
    final double totalTopPadding = statusBarHeight + appBarHeight;

    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(
          text: 'All Subscription Plans',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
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
                log("[AllPackagesScreen BUILDER] State is ${state.runtimeType}");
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
                        text: 'No packages available at the moment.',
                        color: Colors.white70,
                        fontSize: 16,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  List<PackagePlan> displayPackages = List.from(state.packages);
                  displayPackages.sort((a, b) => a.price.compareTo(b.price));
                  log("[AllPackagesScreen BUILDER] Packages sorted for display by price.");

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 20.0),
                    itemCount: displayPackages.length,
                    itemBuilder: (context, index) {
                      final package = displayPackages[index];
                      return _buildVerticalPackageCard(
                        context,
                        package: package,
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
                log("[AllPackagesScreen BUILDER] Fallback - returning 'Loading plans...' text.");
                return const Center(
                  child: TextWidget(
                      text: 'Loading plans...', color: Colors.white70),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalPackageCard(
    BuildContext context, {
    required PackagePlan package,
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
        side:
            BorderSide(color: Colors.white.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  width: 120,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: buttonBackgroundColor,
                  onPressed: () => _handleGetNowPressed(context, package),
                  child: TextWidget(
                    text: 'Get Now',
                    fontSize: 14,
                    weight: FontWeight.w700,
                    color: buttonContentColor,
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
                isOffer: true,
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
                  isOffer: false,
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
    bool isOffer = false,
    required Color textColor,
  }) {
    Color iconColor;
    String iconAsset =
        isChecked ? Assets.svgs.checkMark : Assets.svgs.closeMark;
    if (isChecked) {
      if (isOffer) {
        iconColor = Colors.greenAccent.shade400;
      } else {
        iconColor = Colors.greenAccent.shade400;
      }
    } else {
      iconColor = Colors.grey.shade600;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconAsset,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            width: 16,
            height: 16,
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
