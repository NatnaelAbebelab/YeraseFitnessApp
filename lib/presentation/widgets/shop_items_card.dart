import 'package:flutter/material.dart';

import '../../data/shop_item_model.dart';
// Optional: For better image loading and caching
// import 'package:cached_network_image/cached_network_image.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItem item;

  const ShopItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // --- Image URL Handling ---
    // IMPORTANT: Replace this with your actual image base URL and logic
    // If your item.thumbnail is just a filename, you'll need to prepend the base path.
    // Example: final String baseImageUrl = 'https://your-api.com/images/';
    // final String? fullThumbnailUrl = item.thumbnail != null && item.thumbnail!.isNotEmpty
    // ? baseImageUrl + item.thumbnail!
    // : null;

    // Using a placeholder service if you don't have image URLs setup yet
    final String placeholderImageUrl = item.thumbnail.isNotEmpty
        ? 'https://placehold.co/400x500/EBF0F9/7F8C9A?text=${Uri.encodeComponent(item.name)}' // Placeholder with item name
        : 'https://placehold.co/400x500/EBF0F9/7F8C9A?text=No+Image'; // Generic placeholder

    return GestureDetector(
      onTap: () {
        // TODO: Implement navigation to item detail screen
        // Example: Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id)));
        print('Tapped on item: ${item.name} (ID: ${item.id})');
      },
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        clipBehavior:
            Clip.antiAlias, // Ensures image respects card's rounded corners
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Image Section ---
            Expanded(
              flex: 3, // Adjust flex to give more or less space to the image
              child: Container(
                color: Colors.grey[200], // Background for the image area
                child: Image.network(
                  placeholderImageUrl, // Use fullThumbnailUrl in production
                  fit: BoxFit.cover,
                  loadingBuilder: (BuildContext context, Widget child,
                      ImageChunkEvent? loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (BuildContext context, Object exception,
                      StackTrace? stackTrace) {
                    return Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: Colors.grey[400], size: 48),
                    );
                  },
                ),
                // --- If using CachedNetworkImage (recommended for production) ---
                // child: CachedNetworkImage(
                //   imageUrl: fullThumbnailUrl ?? placeholderImageUrl,
                //   fit: BoxFit.cover,
                //   placeholder: (context, url) => Center(child: CircularProgressIndicator(strokeWidth: 2.0)),
                //   errorWidget: (context, url, error) => Center(child: Icon(Icons.broken_image_outlined, color: Colors.grey[400], size: 48)),
                // ),
              ),
            ),
            // --- Details Section ---
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600, // Semi-bold for item name
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    // Format price - assuming item.price is a string like "1500"
                    // You'll likely want a currency symbol and proper formatting
                    '\$${item.price}',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context)
                          .primaryColorDark, // Or a distinct color
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  // Optional: Display category or stock status
                  if (item.category.isNotEmpty)
                    Text(
                      item.category,
                      style: TextStyle(fontSize: 12.0, color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            // Optional: Add to cart button or quick actions
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            //   child: TextButton(
            //     onPressed: () {
            //       // TODO: Implement add to cart logic
            //     },
            //     child: Text('Add to Cart'),
            //     style: TextButton.styleFrom(
            //       backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            //     ),
            //   ),
            // )
          ],
        ),
      ),
    );
  }
}
