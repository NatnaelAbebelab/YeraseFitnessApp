import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart'; // Your color definitions
import 'package:yerase/presentation/widgets/text_widget.dart'; // Your custom TextWidget
import 'package:yerase/utils/string_utils.dart';
import 'package:shimmer/shimmer.dart';

class ShopItemCard extends StatelessWidget {
  final String thumbnailUrl;
  final String name;
  final String category;
  final String overview;
  final String price;
  final String totalQuantity;
  final String totalPurchasedCount;
  final VoidCallback onTap;

  const ShopItemCard({
    super.key,
    required this.thumbnailUrl,
    required this.name,
    required this.category,
    required this.overview,
    required this.price,
    required this.totalQuantity,
    required this.totalPurchasedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with category tag overlay
            Stack(
              children: [
                CachedNetworkImage(
                imageUrl: thumbnailUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Image.asset(
                    'assets/images/default_image.png',
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      capitalizeWords(category),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0), // No bottom padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWidget(
                    text: capitalizeWords(name),
                    fontSize: 14,
                    weight: FontWeight.w700,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  TextWidget(
                    text: overview,
                    fontSize: 11,
                    weight: FontWeight.w300,
                    color: Colors.grey[700],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Price widget
                      TextWidget(
                        text: '\Br.$price',
                        fontSize: 14,
                        weight: FontWeight.w700,
                        color: ColorName.primaryColor,
                      ),

                      // Vertical divider (with horizontal margin for spacing)
                      Container(
                        width: 1,
                        height: 16,
                        color: Colors.grey[400],
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                      ),

                      // Quantity widget
                      TextWidget(
                        text: 'Sold: $totalPurchasedCount',
                        fontSize: 11,
                        weight: FontWeight.w400,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
