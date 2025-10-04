import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/shop/items/item_bloc.dart';
import '../../bloc/shop/items/item_detail_bloc.dart';
import '../../bloc/shop/items/item_event.dart';
import '../../config/router.dart';
import '../../data/shop_item_detail_model.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/gen/colors.gen.dart';
import '../widgets/background_image_widget.dart';

class DisplayReview {
  final String reviewId;
  final String reviewerName;
  final String? photoUrl;
  final double rating;
  final String comment;

  DisplayReview({
    required this.reviewId,
    required this.reviewerName,
    this.photoUrl,
    required this.rating,
    required this.comment,
  });
}

class ShopItemDetailScreen extends StatefulWidget {
  final String itemId;
  final String? heroImageTag;
  final String? heroImageUrl;
  final bool isInitiallyWishlisted;

  const ShopItemDetailScreen({
    super.key,
    required this.itemId,
    this.heroImageTag,
    this.heroImageUrl,
    this.isInitiallyWishlisted = false,
  });

  @override
  State<ShopItemDetailScreen> createState() => _ShopItemDetailPageState();
}

class _ShopItemDetailPageState extends State<ShopItemDetailScreen> {
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  ShopItemDetailData? _itemData;
  bool _isLoading = true;
  String? _loadingError;
  bool _showAppBarBackground = false;
  late bool _isWishlisted;

  DetailVariation? _selectedColorVariation;
  String? _selectedSize;
  double _selectedMeasurementValue = 0;

  int _currentImagePageIndex = 0;
  int _selectedQuantity = 1;

  bool _showAllApiReviews = false;
  static const int _initialOtherReviewsDisplayCount = 3;
  List<DisplayReview> _apiReviews = [];
  DisplayReview? _currentUserApiReview;
  List<DisplayReview> _displayedReviews = [];

  final _reviewFormKey = GlobalKey<FormState>();
  double _myRating = 0;
  final TextEditingController _reviewCommentController =
      TextEditingController();

  String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  void initState() {
    super.initState();
    _isWishlisted = widget.isInitiallyWishlisted;
    context.read<ShopItemDetailBloc>().add(FetchShopItemDetail(widget.itemId));
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    final appBarTriggerOffset = kToolbarHeight / 2;
    if (!mounted) return;
    if (_scrollController.hasClients &&
        _scrollController.offset > appBarTriggerOffset) {
      if (!_showAppBarBackground) {
        setState(() => _showAppBarBackground = true);
      }
    } else {
      if (_showAppBarBackground) {
        setState(() => _showAppBarBackground = false);
      }
    }
  }

  void _initializeSelectionsAndReviews() {
    if (_itemData == null || !mounted) return;

    if (_itemData!.variations.isNotEmpty) {
      var sortedVariations = _itemData!.variations.values.toList()
        ..sort((a, b) => (a.index ?? 0).compareTo(b.index ?? 0));
      _selectedColorVariation =
          sortedVariations.isNotEmpty ? sortedVariations.first : null;
    } else {
      _selectedColorVariation = null;
    }

    final measurement = _itemData!.measurementInfo;
    if (measurement?.hasSize == true) {
      final apiSizeOptions = measurement?.sizeOptions;
      if (apiSizeOptions != null && apiSizeOptions.isNotEmpty) {
        _selectedSize =
            apiSizeOptions.first;
      }
    } else {
      _selectedSize = null;
    }

    if (measurement?.min != null &&
        measurement?.max != null &&
        measurement?.min != measurement?.max) {
      _selectedMeasurementValue = double.tryParse(measurement!.min!) ?? 0;
    } else if (measurement?.min != null) {
      _selectedMeasurementValue = double.tryParse(measurement!.min!) ?? 0;
    } else {
      _selectedMeasurementValue = 0;
    }
    _selectedQuantity = 1;

    _processAndSetReviews();
  }

  void _processAndSetReviews() {
    if (_itemData == null || !mounted) return;

    _currentUserApiReview = null;
    _apiReviews = [];

    final userReviewDirectData = _itemData!.userReview;
    if (userReviewDirectData != null &&
        userReviewDirectData.isNotEmpty) {
      final List<dynamic>? rateList =
          userReviewDirectData['rate'] as List<dynamic>?;
      _currentUserApiReview = DisplayReview(
        reviewId: userReviewDirectData['review_id'] as String? ??
            'user_r_${DateTime.now().millisecondsSinceEpoch}',
        reviewerName: userReviewDirectData['fullname'] as String? ?? "You",
        photoUrl: userReviewDirectData['photo'] as String?,
        rating: rateList?.length.toDouble() ?? 0.0,
        comment: userReviewDirectData['review'] as String? ?? '',
      );
    }

    final reviewsDataMap = _itemData!.reviews;
    if (reviewsDataMap != null) {
      reviewsDataMap.forEach((reviewIdFromKey, reviewValue) {
        if (reviewValue is Map<String, dynamic> &&
            reviewValue['display'] == 'display-block') {
          final String actualReviewId =
              reviewValue['review_id'] as String? ?? reviewIdFromKey;
          if (_currentUserApiReview != null &&
              _currentUserApiReview!.reviewId == actualReviewId) {
            return;
          }
          final List<dynamic>? rateList = reviewValue['rate'] as List<dynamic>?;
          _apiReviews.add(DisplayReview(
            reviewId: actualReviewId,
            reviewerName: reviewValue['fullname'] as String? ?? "Anonymous",
            photoUrl: reviewValue['photo'] as String?,
            rating: rateList?.length.toDouble() ?? 0.0,
            comment: reviewValue['review'] as String? ?? '',
          ));
        }
      });
    }
    _updateDisplayedReviewList();
  }

  void _updateDisplayedReviewList() {
    if (!mounted) return;
    List<DisplayReview> tempReviews = [];
    if (_currentUserApiReview != null) {
      tempReviews.add(_currentUserApiReview!);
    }
    if (_showAllApiReviews) {
      tempReviews.addAll(_apiReviews);
    } else {
      tempReviews.addAll(_apiReviews.take(_initialOtherReviewsDisplayCount));
    }

    _displayedReviews = tempReviews;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _reviewCommentController.dispose();
    super.dispose();
  }

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) {
      return Colors.transparent;
    }

    String colorStr = hexColor.toUpperCase().replaceAll("#", "");

    if (colorStr.toLowerCase() == "black") {
      return Colors.black;
    }
    if (colorStr.toLowerCase() == "white") {
      return Colors.white;
    }

    if (colorStr.length == 3) {
      colorStr = colorStr.split('').map((char) => char + char).join('');
    }

    if (colorStr.length == 6) {
      colorStr = "FF$colorStr";
    }

    if (colorStr.length == 8) {
      try {
        final parsedColor = Color(int.parse(colorStr, radix: 16));
        return parsedColor;
      } catch (e) {
        return Colors.grey;
      }
    } else {
      return Colors.grey;
    }
  }

  void _handleAddToCart() {
    if (_itemData == null) {
      app_snackbar.showSnackBar(context, 'Item details not loaded yet.',
          isError: true);
      return;
    }
    if (_itemData!.quantity == "0") {
      app_snackbar.showSnackBar(context, 'This item is currently out of stock.',
          isError: true);
      return;
    }
    if (_selectedQuantity <= 0) {
      app_snackbar.showSnackBar(context, 'Please select a valid quantity.',
          isError: true);
      return;
    }
    int availableQuantity = int.tryParse(_itemData!.quantity) ?? 0;
    if (_selectedQuantity > availableQuantity && availableQuantity > 0) {
      app_snackbar.showSnackBar(
          context, 'Only $availableQuantity items available in stock.',
          isError: true);
      return;
    }

    String measurementValue = "";
    final measurement = _itemData!.measurementInfo;
    if (measurement?.hasSize == true && _selectedSize != null) {
      measurementValue = _selectedSize!;
    } else if (measurement?.min != null &&
        measurement?.max != null &&
        measurement?.min != measurement?.max) {
      measurementValue =
          "${_selectedMeasurementValue.toStringAsFixed(1)} ${measurement?.type ?? ''}"
              .trim();
    }

    context.read<ShopItemDetailBloc>().add(
      AddItemToCart(
        itemId: widget.itemId,
        quantity: _selectedQuantity,
        color: _selectedColorVariation?.color,
        measurement: measurementValue.isNotEmpty ? measurementValue : null,
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title,
      {EdgeInsetsGeometry? padding,
      TextStyle? style,
      required bool useLightText}) {
    final currentTheme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 24.0, bottom: 12.0),
      child: TextWidget(
          text: title,
          color: useLightText ? Colors.white : Colors.black87,
          style: style ??
              currentTheme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
    );
  }

  void _submitReview() {
    if (_itemData == null || !mounted) return;
    if (_reviewFormKey.currentState!.validate()) {
      if (_myRating == 0) {
        app_snackbar.showSnackBar(context, "Please select a star rating.",
            isError: true);
        return;
      }
      context.read<ShopItemDetailBloc>().add(SubmitReview(
        itemId: widget.itemId,
        rating: _myRating,
        review: _reviewCommentController.text,
      ));

      _reviewCommentController.clear();
      setState(() => _myRating = 0);
    }
  }

  void _showItemDetailsBottomSheet() {
    if (_itemData == null) return;
    final item = _itemData!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    const bool useLightTextForSheet = true;

    showReusableConfirmationBottomSheet(
      context: context,
      title: "Details & Specifications",
      titleColor: ColorName.primaryColor,
      backgroundColor: ColorName.darkColor.withOpacity(0.98),
      descriptionWidget: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.category?.name.isNotEmpty ?? false) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextWidget(
                      text: "Category: ",
                      color: Colors.white,
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: ColorName.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: TextWidget(
                        text: capitalizeWords(item.category!.name),
                        fontSize: 11,
                        weight: FontWeight.w500,
                        color: ColorName.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
              ],
              _buildDetailRow("Item Name:", item.name, textTheme, colorScheme,
                  useLightTextForSheet),
              const SizedBox(height: 12),
              TextWidget(
                  text: "Overview",
                  color: Colors.white,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextWidget(
                  text: item.overview.isNotEmpty
                      ? item.overview.capitalizeFirstLetter()
                      : "No overview available.",
                  color: Colors.white70,
                  style: textTheme.bodyMedium?.copyWith(height: 1.5)),
              const SizedBox(height: 16),
              TextWidget(
                  text: "Description",
                  color: Colors.white,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextWidget(
                  text: item.description?.isNotEmpty == true
                      ? item.description!.capitalizeFirstLetter()
                      : "No description available.",
                  color: Colors.white70,
                  style: textTheme.bodyMedium?.copyWith(height: 1.5)),
              const SizedBox(height: 16),

              _buildDetailRow("Price:", "Br. ${item.price}", textTheme, colorScheme, useLightTextForSheet),

              _buildDetailRow("Sold Quantity:", item.totalPurchaseCount,
                  textTheme, colorScheme, useLightTextForSheet),

              _buildDetailRow("Available Stock:", item.quantity == "0" ? "Out of Stock" : item.quantity,
                  textTheme, colorScheme, useLightTextForSheet),

              if (item.measurementInfo?.type != null && item.measurementInfo!.type!.isNotEmpty) ...[
                _buildDetailRow(
                    "Measurement Type:",
                    item.measurementInfo!.type!,
                    textTheme,
                    colorScheme,
                    useLightTextForSheet),
                if (item.measurementInfo!.type!.toLowerCase() == "size" &&
                    (item.measurementInfo!.sizeOptions?.isNotEmpty ?? false))
                  _buildDetailRow(
                      "Available Sizes:",
                      item.measurementInfo!.sizeOptions!.join(', '),
                      textTheme,
                      colorScheme,
                      useLightTextForSheet),
                if (item.measurementInfo!.type!.toLowerCase() == "mass" ||
                    item.measurementInfo!.type!.toLowerCase() == "liter") ...[
                  if (item.measurementInfo!.min != null && item.measurementInfo!.min!.isNotEmpty && item.measurementInfo!.min != "0")
                    _buildDetailRow(
                        "Minimum:",
                        "${item.measurementInfo!.min} ${item.measurementInfo!.type!.toLowerCase() == "mass" ? "kg" : "L"}",
                        textTheme,
                        colorScheme,
                        useLightTextForSheet),
                  if (item.measurementInfo!.max != null && item.measurementInfo!.max!.isNotEmpty && item.measurementInfo!.max != "0")
                    _buildDetailRow(
                        "Maximum:",
                        "${item.measurementInfo!.max} ${item.measurementInfo!.type!.toLowerCase() == "mass" ? "kg" : "L"}",
                        textTheme,
                        colorScheme,
                        useLightTextForSheet),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        BottomSheetAction(text: 'CLOSE', onPressed: () {}, isPrimary: true)
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, TextTheme textTheme,
      ColorScheme colorScheme, bool useLightText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextWidget(
              text: "$label ",
              color: Colors.white,
              style:
                  textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
              child: TextWidget(
                  text: value,
                  color: useLightText
                      ? Colors.white70
                      : colorScheme.onSurfaceVariant,
                  style: textTheme.bodyLarge?.copyWith(
                      color: useLightText
                          ? Colors.white70
                          : colorScheme.onSurfaceVariant))),
        ],
      ),
    );
  }

  void _toggleWishlist() {
    if (_itemData == null) return;
    final bloc = context.read<ShopItemDetailBloc>();
    if (_isWishlisted) {
    } else {
      bloc.add(AddItemToWishlist(_itemData!.id));
    }

    if (mounted) setState(() => _isWishlisted = !_isWishlisted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final bool isAppOverallDark = theme.brightness == Brightness.dark;
    const bool useLightTextOnTransparentContent = true;

    return Stack(
      children: [
        const BackgroundImageWidget(),
        MultiBlocListener(
          listeners: [
            BlocListener<ShopItemDetailBloc, ShopItemDetailState>(
              listener: (context, state) {
                  if (!mounted) return;

                  if (state is ShopItemDetailLoading) {
                    setState(() => _isLoading = true);
                  } else if (state is ShopItemDetailLoaded) {
                    setState(() {
                      _isLoading = false;
                      _itemData = state.itemDetail;
                      _loadingError = null;
                      _initializeSelectionsAndReviews();
                    });
                  } else if (state is ShopItemDetailError) {
                    setState(() {
                      _isLoading = false;
                      _loadingError = state.message;
                      _itemData = null;
                    });
                  }
                  else if (state is ShopItemDetailActionSuccess) {
                    app_snackbar.showSnackBar(context, state.message);
                  } else if (state is ShopItemDetailActionFailure) {
                    app_snackbar.showSnackBar(context, state.error, isError: true);
                  }
                }
            ),
          ],
          child: Builder(builder: (context) {
            if (_isLoading) {
              return Scaffold(
                extendBodyBehindAppBar: true,
                appBar: AppBar(
                  backgroundColor: Colors.transparent, elevation: 0,
                  iconTheme: IconThemeData(color: Colors.white),
                  leading: IconButton(
                      icon: Icon(Icons.arrow_back_outlined),
                      onPressed: () => context.pushNamed(RouteName
                          .items)),
                ),
                body: const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor)),
                backgroundColor: Colors.transparent,
              );
            }

            if (_loadingError != null) {
              return Scaffold(
                extendBodyBehindAppBar: true,
                appBar: AppBar(
                  backgroundColor: _showAppBarBackground
                      ? ColorName.darkColor.withOpacity(0.85)
                      : Colors.transparent,
                  elevation: _showAppBarBackground ? 2.0 : 0,
                  iconTheme: IconThemeData(color: Colors.white),
                  leading: IconButton(
                      icon: Icon(Icons.arrow_back_outlined),
                      onPressed: () => context.pushNamed(RouteName
                          .items)),
                ),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                            text: "Error: $_loadingError",
                            color: Colors.red[300]!,
                            fontSize: 16),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text("Retry"),
                            onPressed: () {
                              context
                                  .read<ShopItemBloc>()
                                  .add(ShopItemDetail(itemId: widget.itemId));
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: ColorName.primaryColor,
                                foregroundColor: Colors.black))
                      ],
                    ),
                  ),
                ),
                backgroundColor: Colors.transparent,
              );
            }

            if (_itemData == null) {
              return Scaffold(
                extendBodyBehindAppBar: true,
                appBar: AppBar(
                  backgroundColor: _showAppBarBackground
                      ? ColorName.darkColor.withOpacity(0.85)
                      : Colors.transparent,
                  elevation: _showAppBarBackground ? 2.0 : 0,
                  iconTheme: IconThemeData(color: Colors.white),
                  leading: IconButton(
                      icon: Icon(Icons.arrow_back_outlined),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.goNamed(RouteName.items);
                        }
                      }),
                ),
                body: Center(
                  child: TextWidget(
                      text: "Item details not found.",
                      color: Colors.white70)),
                backgroundColor: Colors.transparent,
              );
            }

            final ShopItemDetailData item = _itemData!;
            final List<DetailVariation> colorVariations = item.variations.values
                .toList()
              ..sort((a, b) => (a.index ?? 0).compareTo(b.index ?? 0));
            List<String> sizeOptionsToDisplay = [];
            if (item.measurementInfo?.hasSize == true &&
                item.measurementInfo?.sizeOptions?.isNotEmpty == true) {
              sizeOptionsToDisplay = item.measurementInfo!.sizeOptions!;
            }
            final bool isMeasurementAdjustable =
                item.measurementInfo?.min != null &&
                    item.measurementInfo?.max != null &&
                    item.measurementInfo?.min != item.measurementInfo?.max;
            String adjustableMeasurementTypeLabel =
                item.measurementInfo?.adjustableTypeLabel ?? "Value";
            String currentMeasurementUnit = "";
            if (item.measurementInfo?.type != null &&
                item.measurementInfo!.type!.isNotEmpty) {
              currentMeasurementUnit = item.measurementInfo!
                  .type!;
              if (item.measurementInfo!.type!.toLowerCase() == "liters" ||
                  item.measurementInfo!.type!.toLowerCase() == "l" ||
                  item.measurementInfo!.type!.toLowerCase() == "litre") {
                adjustableMeasurementTypeLabel =
                    item.measurementInfo?.adjustableTypeLabel ??
                        "Select Volume";
                currentMeasurementUnit = "L";
              } else if (item.measurementInfo!.type!.toLowerCase() == "kg" ||
                  item.measurementInfo!.type!.toLowerCase() == "kilograms") {
                adjustableMeasurementTypeLabel =
                    item.measurementInfo?.adjustableTypeLabel ??
                        "Select Weight";
                currentMeasurementUnit = "KG";
              } else if (!["Apparel", "Size", "Generic"]
                  .contains(item.measurementInfo!.type!)) {
                adjustableMeasurementTypeLabel = item
                        .measurementInfo?.adjustableTypeLabel ??
                    "Select ${capitalizeWords(item.measurementInfo!.type!)}";
              } else if (item.measurementInfo?.adjustableTypeLabel == null ||
                  item.measurementInfo!.adjustableTypeLabel!.isEmpty) {
                adjustableMeasurementTypeLabel =
                    "Select Value";
              }
            }

            final double minAdjustable =
                double.tryParse(item.measurementInfo?.min ?? "0") ?? 0;
            final double maxAdjustable =
                double.tryParse(item.measurementInfo?.max ?? "100") ?? 100;
            String? currentImageFilename =
                _selectedColorVariation?.img ?? item.thumbnail;
            final List<String> allDisplayImages = [];
            if (currentImageFilename.isNotEmpty) {
              String baseUrl = (_selectedColorVariation?.img != null &&
                      _selectedColorVariation!.img!.isNotEmpty)
                  ? getItemVariationImage
                  : getItemImage;
              allDisplayImages.add('$baseUrl$currentImageFilename');
            }
            if (allDisplayImages.isEmpty) allDisplayImages.add('');
            String currentHeroTag =
                widget.heroImageTag ?? 'item_image_${item.id}';

            bool canShowMoreButton = !_showAllApiReviews &&
                _apiReviews.length > _initialOtherReviewsDisplayCount;
            bool canShowLessButton = _showAllApiReviews &&
                _apiReviews.isNotEmpty &&
                _apiReviews.length > _initialOtherReviewsDisplayCount;

            return Scaffold(
              extendBodyBehindAppBar: true,
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                leading: IconButton(
                    icon: Icon(Icons.arrow_back_outlined),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.goNamed(RouteName.items);
                      }
                    }),
                backgroundColor: _showAppBarBackground
                    ? ColorName.darkColor.withOpacity(0.85)
                    : Colors.transparent,
                elevation: _showAppBarBackground ? 2.0 : 0,
                iconTheme: IconThemeData(color: Colors.white),
                actionsIconTheme: IconThemeData(color: Colors.white),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(
                        top: 8.0, bottom: 8.0, right: 16.0),
                    child: InkWell(
                      onTap: _toggleWishlist,
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                            color: (_showAppBarBackground || isAppOverallDark)
                                ? Colors.black.withOpacity(0.4)
                                : Colors.white.withOpacity(0.65),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 3,
                                  offset: Offset(0, 1))
                            ]),
                        child: Icon(
                            _isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: _isWishlisted
                                ? ColorName.primaryColor
                                : null,
                            size: 22),
                      ),
                    ),
                  ),
                ],
              ),
              body: CustomScrollView(
                controller: _scrollController,
                slivers: <Widget>[
                  SliverAppBar(
                    expandedHeight: MediaQuery.of(context).size.height * 0.5,
                    floating: false,
                    pinned: false,
                    automaticallyImplyLeading: false,
                    backgroundColor: Colors.transparent,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Hero(
                          tag: currentHeroTag,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: allDisplayImages.length,
                            onPageChanged: (index) {
                              if (mounted) {
                                setState(() {
                                  _currentImagePageIndex = index;
                                });
                              }
                            },
                            itemBuilder: (context, index) {
                              final imageUrl = allDisplayImages[index];
                              return Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: isAppOverallDark
                                      ? Colors.grey[800]
                                      : Colors.grey[200],
                                  borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(30.0),
                                      bottomRight: Radius.circular(30.0)),
                                ),
                                child: imageUrl.isEmpty
                                    ? Center(
                                        child: Icon(Icons.image_not_supported,
                                            size: 100,
                                            color: isAppOverallDark
                                                ? Colors.grey[600]
                                                : Colors.grey[400]))
                                    : CachedNetworkImage(
                                        imageUrl: imageUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Center(
                                            child: CircularProgressIndicator(
                                                color: ColorName.primaryColor)),
                                        errorWidget: (context, url, error) =>
                                            Center(
                                                child: Icon(
                                                    Icons.error_outline_rounded,
                                                    size: 100,
                                                    color: isAppOverallDark
                                                        ? Colors.grey[600]
                                                        : Colors.grey[400])),
                                      ),
                              );
                            },
                          )),
                    ),
                    bottom: allDisplayImages.length > 1
                        ? PreferredSize(
                            preferredSize: const Size.fromHeight(30.0),
                            child: Container(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                        allDisplayImages.length,
                                        (idx) => AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 150),
                                            width: _currentImagePageIndex == idx
                                                ? 12.0
                                                : 8.0,
                                            height:
                                                _currentImagePageIndex == idx
                                                    ? 12.0
                                                    : 8.0,
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4.0),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: _currentImagePageIndex ==
                                                        idx
                                                    ? ColorName.primaryColor
                                                    : Colors.white
                                                        .withOpacity(0.5),
                                                boxShadow: [
                                                  BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.2),
                                                      blurRadius: 2,
                                                      spreadRadius: 0.5)
                                                ]))))),
                          )
                        : null,
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.only(top: 20.0),
                      decoration:
                          const BoxDecoration(color: Colors.transparent),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.category?.name.isNotEmpty ?? false)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 8.0, bottom: 12.0),
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0, vertical: 5.0),
                                        decoration: BoxDecoration(
                                          color: ColorName.primaryColor
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        child: TextWidget(
                                          text: capitalizeWords(
                                              item.category!.name),
                                          fontSize: 11,
                                          weight: FontWeight.w500,
                                          color: ColorName.primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                TextWidget(
                                    text: item.name,
                                    color: Colors.white,
                                    style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        height: 1.3)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    TextWidget(
                                        text: 'Br. ${item.price}',
                                        color: Colors.white,
                                        style: textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.bold)),
                                    if (item.quantity == "0")
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                            color:Colors.red
                                                .withOpacity(0.7),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: TextWidget(
                                            text: "Out of Stock",
                                            color: Colors.red.shade100,
                                            fontSize: 13,
                                            style: textTheme.labelLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: TextButton(
                                      style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8)),
                                      onPressed: _showItemDetailsBottomSheet,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextWidget(
                                              text: "View Full Details",
                                              color: ColorName.primaryColor,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                          const SizedBox(width: 6),
                                          Icon(Icons.info_outline,
                                              color: ColorName.primaryColor,
                                              size: 18)
                                        ],
                                      )),
                                ),
                                const SizedBox(height: 20),
                                if (colorVariations.isNotEmpty) ...[
                                  _buildSectionTitle(context, 'Select Color',
                                      useLightText:
                                          useLightTextOnTransparentContent,
                                      style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white
                                              .withOpacity(0.9))),
                                  SizedBox(
                                    height: 50,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: colorVariations.length,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(width: 12),
                                      itemBuilder: (context, index) {
                                        final variation =
                                            colorVariations[index];
                                        final bool isSelected =
                                            _selectedColorVariation?.index ==
                                                variation.index;
                                        return GestureDetector(
                                          onTap: () {
                                            if (mounted) {
                                              setState(() {
                                                _selectedColorVariation =
                                                    variation;
                                              });
                                            }
                                          },
                                          child: Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                                color: _parseColor(
                                                    variation.color),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isSelected
                                                      ? ColorName.primaryColor
                                                      :  Colors.white
                                                      .withOpacity(0.5),
                                                  width: isSelected ? 3.0 : 1.5,
                                                ),
                                                boxShadow: isSelected
                                                    ? null
                                                    : [
                                                        BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.2),
                                                            blurRadius: 2,
                                                            offset:
                                                                Offset(0, 1))
                                                      ]),
                                            child: isSelected
                                                ? Icon(
                                                    Icons.check,
                                                    color: _parseColor(variation
                                                                    .color)
                                                                .computeLuminance() >
                                                            0.5
                                                        ? Colors.black
                                                        : Colors.white,
                                                    size: 24,
                                                  )
                                                : null,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                ],
                                if (sizeOptionsToDisplay.isNotEmpty) ...[
                                  _buildSectionTitle(context, 'Select Size',
                                      useLightText:
                                          useLightTextOnTransparentContent,
                                      style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white
                                              .withOpacity(0.9))),
                                  const SizedBox(height: 10),
                                  Wrap(
                                      spacing: 10.0,
                                      runSpacing: 10.0,
                                      children:
                                          sizeOptionsToDisplay.map((size) {
                                        final bool isSelected =
                                            _selectedSize == size;
                                        return ChoiceChip(
                                          label: TextWidget(
                                              text: size,
                                              style: TextStyle(
                                                  color: isSelected
                                                      ? (ColorName.primaryColor
                                                                  .computeLuminance() >
                                                              0.5
                                                          ? Colors.black
                                                          : Colors.white)
                                                      : Colors.white70,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  fontSize: 15)),
                                          selected: isSelected,
                                          onSelected: (selected) {
                                            if (mounted) {
                                              setState(() {
                                                _selectedSize = size;
                                              });
                                            }
                                          },
                                          backgroundColor: Colors.white
                                              .withOpacity(0.1),
                                          selectedColor: ColorName.primaryColor,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              side: BorderSide(
                                                  color: isSelected
                                                      ? ColorName.primaryColor
                                                      :  Colors.white24)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 18, vertical: 12),
                                          labelPadding: EdgeInsets.zero,
                                          elevation: isSelected ? 3 : 0,
                                          selectedShadowColor: ColorName
                                              .primaryColor
                                              .withOpacity(0.3),
                                        );
                                      }).toList()),
                                  const SizedBox(height: 28),
                                ],
                                if (isMeasurementAdjustable) ...[
                                  _buildSectionTitle(
                                      context, adjustableMeasurementTypeLabel,
                                      useLightText:
                                          useLightTextOnTransparentContent,
                                      style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white
                                              .withOpacity(0.9))),
                                  const SizedBox(height: 0),
                                  Row(
                                    children: [
                                      Expanded(
                                          child: SliderTheme(
                                              data: SliderTheme.of(context)
                                                  .copyWith(
                                                activeTrackColor:
                                                    ColorName.primaryColor,
                                                inactiveTrackColor: ColorName.primaryColor
                                                    .withOpacity(0.25),
                                                thumbColor:
                                                    ColorName.primaryColor,
                                                overlayColor: ColorName
                                                    .primaryColor
                                                    .withAlpha(0x29),
                                                thumbShape:
                                                    const RoundSliderThumbShape(
                                                        enabledThumbRadius:
                                                            10.0,
                                                        elevation: 2),
                                                overlayShape:
                                                    const RoundSliderOverlayShape(
                                                        overlayRadius: 20.0),
                                                trackHeight: 5.0,
                                                valueIndicatorColor:
                                                    ColorName.primaryColor,
                                                valueIndicatorTextStyle: TextStyle(
                                                    color: ColorName
                                                                .primaryColor
                                                                .computeLuminance() >
                                                            0.5
                                                        ? Colors.black
                                                        : Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold),
                                                showValueIndicator:
                                                    ShowValueIndicator.always,
                                              ),
                                              child: Slider(
                                                value: _selectedMeasurementValue
                                                    .clamp(minAdjustable,
                                                        maxAdjustable),
                                                min: minAdjustable,
                                                max: maxAdjustable,
                                                divisions: (maxAdjustable -
                                                            minAdjustable) >
                                                        0
                                                    ? ((currentMeasurementUnit ==
                                                                "L" ||
                                                            currentMeasurementUnit ==
                                                                "KG")
                                                        ? ((maxAdjustable -
                                                                    minAdjustable) /
                                                                0.1)
                                                            .round()
                                                            .clamp(1, 200)
                                                        : ((maxAdjustable -
                                                                    minAdjustable) /
                                                                0.5)
                                                            .round()
                                                            .clamp(1, 200))
                                                    : null,
                                                label: _selectedMeasurementValue
                                                    .toStringAsFixed(
                                                        (currentMeasurementUnit ==
                                                                    "L" ||
                                                                currentMeasurementUnit ==
                                                                    "KG")
                                                            ? 1
                                                            : 1),
                                                onChanged: (double value) {
                                                  if (mounted) {
                                                    setState(() {
                                                      if (currentMeasurementUnit ==
                                                              "L" ||
                                                          currentMeasurementUnit ==
                                                              "KG") {
                                                        _selectedMeasurementValue =
                                                            (value * 10)
                                                                    .round() /
                                                                10;
                                                      } else {
                                                        _selectedMeasurementValue =
                                                            (value * 2)
                                                                    .round() /
                                                                2;
                                                      }
                                                    });
                                                  }
                                                },
                                              ))),
                                      const SizedBox(width: 16),
                                      TextWidget(
                                          text:
                                              "${_selectedMeasurementValue.toStringAsFixed((currentMeasurementUnit == "L" || currentMeasurementUnit == "KG") ? 1 : 1)} ${currentMeasurementUnit.isNotEmpty ? currentMeasurementUnit : ''}",
                                          color: Colors.white,
                                          style: textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w600))
                                    ],
                                  ),
                                  const SizedBox(height: 28),
                                ],
                              ],
                            ),
                          ),

                          if (item.reviewCounts != null &&
                              item.reviewCounts!.averageReview != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0, vertical: 12.0),
                              child: Row(
                                children: [
                                  TextWidget(
                                      text: "Ratings & Reviews",
                                      color: Colors.white.withOpacity(0.9),
                                      style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  RatingBarIndicator(
                                      rating: item.reviewCounts!.averageReview!,
                                      itemBuilder: (context, index) =>
                                          const Icon(Icons.star_rounded,
                                              color: Colors.amber),
                                      itemCount: 5,
                                      itemSize: 20.0,
                                      unratedColor: Colors.amber.withAlpha(
                                          useLightTextOnTransparentContent
                                              ? 100
                                              : 80)),
                                  const SizedBox(width: 8),
                                  TextWidget(
                                      text:
                                          '${item.reviewCounts!.averageReview!.toStringAsFixed(1)} (${item.reviewCounts!.totalReview ?? 0})',
                                      color: Colors.white70),
                                ],
                              ),
                            ),

                          _buildSectionTitle(context, "Customer Reviews",
                              useLightText: useLightTextOnTransparentContent,
                              padding: const EdgeInsets.only(
                                  left: 24, right: 24, top: 12, bottom: 0),
                              style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),

                          if (_isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.0),
                              child: Center(
                                  child: CircularProgressIndicator(color: ColorName.primaryColor)),
                            )

                          else if (_displayedReviews.isEmpty)
                            Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24.0, vertical: 16.0),
                                child: TextWidget(
                                    text:
                                        "No reviews yet. Be the first to review!",
                                    color: Colors.white70))
                          else
                            ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding:
                                      const EdgeInsets.only(top: 8, bottom: 0),
                                  itemCount: _displayedReviews.length,
                                  itemBuilder: (context, index) {
                                    final review = _displayedReviews[index];
                                    bool isCurrentUserReview =
                                        _currentUserApiReview != null &&
                                            _currentUserApiReview!.reviewId ==
                                                review.reviewId;
                                    String? fullPhotoUrl;
                                    if (review.photoUrl != null &&
                                        review.photoUrl!.isNotEmpty) {
                                      if (review.photoUrl!.startsWith('http')) {
                                        fullPhotoUrl = review.photoUrl;
                                      } else {
                                        fullPhotoUrl =
                                            '$profilePicUrl${review.photoUrl}';
                                      }
                                    }

                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 24, vertical: 8),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(
                                            isCurrentUserReview
                                                ? 0.12
                                                : 0.05),
                                        borderRadius: BorderRadius.circular(12),
                                        border: isCurrentUserReview
                                            ? Border.all(
                                                color: ColorName.primaryColor
                                                    .withOpacity(0.6),
                                                width: 1)
                                            : null,
                                        boxShadow: []
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(children: [
                                            CircleAvatar(
                                                radius: 18,
                                                backgroundColor: ColorName
                                                    .primaryColor
                                                    .withOpacity(0.3),
                                                backgroundImage: fullPhotoUrl !=
                                                        null
                                                    ? CachedNetworkImageProvider(
                                                        fullPhotoUrl)
                                                    : null,
                                                child: (fullPhotoUrl == null)
                                                    ? TextWidget(
                                                        text: review.reviewerName
                                                                .isNotEmpty
                                                            ? review
                                                                .reviewerName[0]
                                                                .toUpperCase()
                                                            : "A",
                                                        style: TextStyle(
                                                            color: ColorName
                                                                .primaryColor,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))
                                                    : null),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: TextWidget(
                                                    text: review.reviewerName,
                                                    color: Colors.white,
                                                    style: textTheme.titleSmall
                                                        ?.copyWith(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600))),
                                          ]),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0),
                                            child: RatingBarIndicator(
                                                rating: review.rating,
                                                itemBuilder: (context, index) =>
                                                    const Icon(Icons.star,
                                                        color: Colors.amber),
                                                itemCount: 5,
                                                itemSize: 16.0,
                                                unratedColor: Colors.amber
                                                    .withAlpha(
                                                        useLightTextOnTransparentContent
                                                            ? 100
                                                            : 80)),
                                          ),
                                          TextWidget(
                                              text: review.comment,
                                              color: Colors.white
                                                  .withOpacity(0.85),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(height: 1.45)),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                          if (canShowMoreButton)
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 24, right: 24, top: 4, bottom: 8),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    if (mounted) {
                                      setState(() {
                                        _showAllApiReviews = true;
                                        _updateDisplayedReviewList();
                                      });
                                    }
                                  },
                                  child: TextWidget(
                                      text:
                                          "View More Reviews (${_apiReviews.length - _initialOtherReviewsDisplayCount} more)",
                                      color: ColorName.primaryColor,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500)),
                                ),
                              ),
                            ),
                          if (canShowLessButton)
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 24, right: 24, top: 0, bottom: 8),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    if (mounted) {
                                      setState(() {
                                        _showAllApiReviews = false;
                                        _updateDisplayedReviewList();
                                      });
                                    }
                                  },
                                  child: TextWidget(
                                      text: "View Less Reviews",
                                      color: ColorName.primaryColor,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500)),
                                ),
                              ),
                            ),

                           ...[
                            _buildSectionTitle(context, _currentUserApiReview != null ? "Update Your Review" : "Write Your Review",
                                useLightText: useLightTextOnTransparentContent,
                                padding: const EdgeInsets.only(
                                    left: 24, right: 24, top: 20, bottom: 12),
                                style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24.0),
                              child: Form(
                                key: _reviewFormKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextWidget(
                                        text: "Overall Rating:",
                                        color: Colors.white70,
                                        style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 10),
                                    RatingBar.builder(
                                      initialRating: _myRating,
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: false,
                                      itemCount: 5,
                                      itemPadding: const EdgeInsets.symmetric(
                                          horizontal: 3.0),
                                      itemBuilder: (context, _) => Icon(
                                          Icons.star_rate_rounded,
                                          color: Colors.amber,
                                          size: 30),
                                      onRatingUpdate: (rating) {
                                        if (mounted) {
                                          setState(() {
                                            _myRating = rating;
                                          });
                                        }
                                      },
                                      glowColor: Colors.amber.withOpacity(0.5),
                                      unratedColor: Colors.white.withOpacity(0.2),
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      controller: _reviewCommentController,
                                      style: TextStyle(
                                          color: Colors.white),
                                      decoration: InputDecoration(
                                        hintText:
                                            "Share your thoughts on this product...",
                                        hintStyle: TextStyle(
                                            color: Colors.white38),
                                        enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.white38)),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: ColorName.primaryColor,
                                                width: 1.5)),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.03),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 12),
                                      ),
                                      maxLines: 4,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _submitReview,
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                ColorName.primaryColor,
                                            foregroundColor:
                                                ColorName.darkColor,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 14),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            textStyle: textTheme.titleMedium
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                        child: const TextWidget(
                                            text: "Submit Review"),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              bottomNavigationBar: Container(
                padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 16,
                    bottom: MediaQuery.of(context).padding.bottom > 0
                        ? MediaQuery.of(context).padding.bottom + 12
                        : 24),
                decoration: BoxDecoration(
                    color: ColorName.darkColor,
                    border: Border(
                        top: BorderSide(
                            color: Colors.white.withOpacity(0.1), width: 1)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, -4))
                    ]),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (item.quantity != "0") ...[
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.25)),
                            color: Colors.white.withOpacity(0.08)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                                icon: Icon(Icons.remove,
                                    size: 24, color: Colors.white),
                                onPressed: _selectedQuantity > 1
                                    ? () {
                                        if (mounted) {
                                          setState(() => _selectedQuantity--);
                                        }
                                      }
                                    : null,
                                splashRadius: 22,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0),
                                constraints: const BoxConstraints(),
                                tooltip: "Decrease quantity"),
                            Container(
                                width: 1,
                                height: 28,
                                color: Colors.white.withOpacity(0.15)),
                            Container(
                                width: 40,
                                alignment: Alignment.center,
                                child: TextWidget(
                                    text: _selectedQuantity.toString(),
                                    color: Colors.white,
                                    style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17))),
                            Container(
                                width: 1,
                                height: 28,
                                color: Colors.white.withOpacity(0.15)),
                            IconButton(
                                icon: Icon(Icons.add,
                                    size: 24, color: Colors.white),
                                onPressed: ((int.tryParse(item.quantity) ?? 0) >
                                            0 &&
                                        _selectedQuantity <
                                            (int.tryParse(item.quantity) ?? 0))
                                    ? () {
                                        if (mounted) {
                                          setState(() => _selectedQuantity++);
                                        }
                                      }
                                    : null,
                                splashRadius: 22,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0),
                                constraints: const BoxConstraints(),
                                tooltip: "Increase quantity"),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.shopping_cart_checkout_rounded,
                            size: 22),
                        label: const TextWidget(text: 'Add to Cart'),
                        onPressed:
                            item.quantity == "0" ? null : _handleAddToCart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorName.primaryColor,
                          disabledBackgroundColor:
                              Colors.grey[700]!.withOpacity(0.8),
                          foregroundColor: ColorName.darkColor,
                          disabledForegroundColor: Colors.grey[400],
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
