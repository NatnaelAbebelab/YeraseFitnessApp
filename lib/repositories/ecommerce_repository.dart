import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:http_interceptor/http_interceptor.dart' as http;
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/settings/settings.dart';
import '../data/cart_model.dart';
import '../data/shop_item_detail_model.dart';
import '../data/shop_item_model.dart';
import '../data/shop_item_category_model.dart';
import '../data/wishlist_item_model.dart';

class ShopRepository {
  final InterceptedClient client;

  ShopRepository({required this.client});

  Future<Either<Failure, Map<String, dynamic>>> getShopItems({
    String? categoryId,
    int? minPrice,
    int? maxPrice,
    required int page,
    required int pageSize,
  }) async {
    Map<String, String> queryParameters = {
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };

    if (categoryId != null && categoryId.isNotEmpty) {
      queryParameters['category'] = categoryId;
    }
    if (minPrice != null) {
      queryParameters['min_price'] = minPrice.toString();
    }
    if (maxPrice != null) {
      queryParameters['max_price'] = maxPrice.toString();
    }

    Uri uri = Uri.parse(getShopItem);
    if (queryParameters.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParameters);
    }

    log("Fetching shop items from: $uri", name: "ShopRepository");

    try {
      final response = await client.get(uri);
      log("Shop Items API Status: ${response.statusCode}",
          name: "ShopRepository");

      if (response.statusCode == 200) {
        final decodedJson = jsonDecode(response.body);

        if (decodedJson is Map<String, dynamic>) {
          final contentMap = decodedJson['content'];
          if (contentMap is Map<String, dynamic>) {
            final resultsList = contentMap['results'] as List?;
            final String? nextPageUrl = contentMap['next'] as String?;

            if (resultsList != null) {
              List<ShopItem> items = resultsList.map((itemJson) {
                try {
                  return ShopItem.fromJson(itemJson as Map<String, dynamic>);
                } catch (e, s) {
                  log("Error parsing a shop item: $itemJson",
                      error: e, stackTrace: s, name: "ShopRepository");
                  rethrow;
                }
              }).toList();
              log("Successfully parsed ${items.length} shop items. Next page URL: $nextPageUrl",
                  name: "ShopRepository");
              return Right({
                'items': items,
                'hasNextPage': nextPageUrl != null && nextPageUrl.isNotEmpty,
              });
            } else {
              log("'results' field is null (status 200), treating as no items.",
                  name: "ShopRepository");
              return Right({'items': <ShopItem>[], 'hasNextPage': false});
            }
          } else {
            log("'content' field is not a Map (status 200).",
                name: "ShopRepository");
            return Left(Failure(
                "The 'content' field in API response is not structured as expected."));
          }
        } else {
          log("API response is not a JSON Map (status 200).",
              name: "ShopRepository");
          return Left(Failure(
              "API response is not structured as expected for shop items."));
        }
      } else if (response.statusCode == 404) {
        try {
          final errorJson = jsonDecode(response.body);
          if (errorJson is Map<String, dynamic> &&
              errorJson['result'] == 'error' &&
              (errorJson['message'] as String?)
                      ?.toLowerCase()
                      .contains('items are not found') ==
                  true) {
            log("Interpreting 404 as 'No items found for filter', returning empty list with no next page.",
                name: "ShopRepository");
            return Right({'items': <ShopItem>[], 'hasNextPage': false});
          }
        } catch (e) {
          log("Could not parse 404 error body or structure mismatch: $e",
              name: "ShopRepository");
        }
        return Left(Failure(
            'Items not found. API Error: ${response.statusCode}, Body: ${response.body}'));
      } else {
        log("Failed to get shop items. Status: ${response.statusCode}, Body: ${response.body}",
            name: "ShopRepository");
        return Left(Failure(
            'Failed to get shop items. API Error: ${response.statusCode}'));
      }
    } catch (e, stackTrace) {
      log('Exception in getShopItems: $e',
          error: e, stackTrace: stackTrace, name: "ShopRepository");
      return Left(Failure('Failed to process shop items request: $e'));
    }
  }

  Future<Either<Failure, List<ShopItemCategoryModel>>>
      getShopCategories() async {
    try {
      final response = await client.get(Uri.parse(getShopItemsCategories));
      log("Shop Categories API Status: ${response.statusCode}",
          name: "ShopRepository");

      if (response.statusCode == 200) {
        final decodedJson = jsonDecode(response.body);

        if (decodedJson is Map<String, dynamic>) {
          final contentMap = decodedJson['content'];
          if (contentMap is Map<String, dynamic>) {
            final resultsList = contentMap['results'] as List?;

            if (resultsList != null) {
              List<ShopItemCategoryModel> categories =
                  resultsList.map((categoryJson) {
                try {
                  return ShopItemCategoryModel.fromJson(
                      categoryJson as Map<String, dynamic>);
                } catch (e, s) {
                  log("Error parsing a category item: $categoryJson",
                      error: e, stackTrace: s, name: "ShopRepository");
                  rethrow;
                }
              }).toList();
              log("Successfully parsed ${categories.length} shop categories.",
                  name: "ShopRepository");
              return Right(categories);
            } else {
              log("'results' field is null or not a List in content map.",
                  name: "ShopRepository");
              return Left(Failure(
                  "Category list ('results') not found in API response content."));
            }
          } else {
            log("'content' field is not a Map. Type: ${contentMap?.runtimeType}, Value: $contentMap",
                name: "ShopRepository");
            return Left(Failure(
                "The 'content' field in API response is not structured as expected."));
          }
        } else {
          log("API response is not a JSON Map as expected. Type: ${decodedJson.runtimeType}, Value: $decodedJson",
              name: "ShopRepository");
          return Left(Failure(
              "API response is not structured as expected for categories."));
        }
      } else {
        log("Failed to get shop categories. Status: ${response.statusCode}, Body: ${response.body}",
            name: "ShopRepository");
        return Left(Failure(
            'Failed to get shop categories. API Error: ${response.statusCode}'));
      }
    } catch (e, stackTrace) {
      log('Exception in getShopCategories: $e',
          error: e, stackTrace: stackTrace, name: "ShopRepository");
      return Left(Failure('Failed to process shop categories request: $e'));
    }
  }

  Future<Either<Failure, ShopItemDetailData>> getShopItemDetail(
      String itemId) async {
    try {
      final uri = Uri.parse(getShopItemDetails)
          .replace(queryParameters: {'id': itemId});
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['result'] == 'success') {
          final content = data['content'] as Map<String, dynamic>?;

          if (content == null) {
            return Left(Failure(
                'No shop item content found for id $itemId in API response.'));
          }

          try {
            final shopItemDetail = ShopItemDetailData.fromJson(content);
            return Right(shopItemDetail);
          } catch (e) {
            return Left(
                Failure('Error parsing shop item data: ${e.toString()}'));
          }
        } else {
          final message = data['message'] as String? ??
              'API indicated failure but provided no message.';
          return Left(Failure('Failed to load shop item detail: $message'));
        }
      } else {
        String errorMessage =
            'Failed to load shop item detail: status code ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          }
        } catch (_) {}
        return Left(Failure(errorMessage));
      }
    } catch (e) {
      return Left(
          Failure('Exception while loading shop item detail: ${e.toString()}'));
    }
  }

  Future<Either<Failure, String>> addItemToCart({
    required String itemId,
    int? quantity,
    String? color,
    String? measurement,
  }) async {
    try {
      int effectiveQuantity = quantity ?? 1;
      String? effectiveColor = color;
      String? effectiveMeasurement = measurement;

      if (effectiveColor == null || effectiveMeasurement == null) {
        final Either<Failure, ShopItemDetailData> detailResult =
            await getShopItemDetail(itemId);

        switch (detailResult) {
          case Left(value: final failure):
            return Left(Failure(
                'Could not retrieve item details for cart defaults: ${failure.reason}'));
          case Right(value: final itemDetail):
            if (effectiveColor == null) {
              if (itemDetail.variations.isNotEmpty) {
                DetailVariation? firstVariation =
                    itemDetail.variations.values.firstOrNull;
                if (firstVariation?.color != null &&
                    firstVariation!.color!.isNotEmpty) {
                  effectiveColor = firstVariation.color;
                }
              }
            }
            if (effectiveMeasurement == null) {
              final category = itemDetail.category;
              if (category != null) {
                final measurementFromCategory = category.measurement;
                if (measurementFromCategory != null &&
                    measurementFromCategory.isNotEmpty) {
                  effectiveMeasurement = measurementFromCategory;
                }
              }
            }
        }
      }

      final Map<String, dynamic> requestBody = {
        "item": itemId,
        "quantity": effectiveQuantity.toString(),
      };

      if (effectiveColor != null && effectiveColor.isNotEmpty) {
        requestBody["color"] = effectiveColor;
      }
      if (effectiveMeasurement != null && effectiveMeasurement.isNotEmpty) {
        requestBody["measurement"] = effectiveMeasurement;
      }

      final response = await client.post(
        Uri.parse(addToCart),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final String apiStatus = responseData['status'] as String? ??
            responseData['result'] as String? ??
            'unknown';
        final String apiMessage = responseData['message'] as String? ??
            'Item added to cart successfully.';

        if (apiStatus == 'success') {
          return Right(apiMessage);
        } else {
          return Left(Failure(apiMessage));
        }
      } else {
        String errorMessage =
            'Failed to add item to cart. API Error: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          }
        } catch (_) {}
        return Left(Failure(errorMessage));
      }
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(Failure(
          'Exception occurred while adding item to cart: ${e.toString()}'));
    }
  }

  Future<Either<Failure, String>> addItemToWishlist(String itemId) async {
    try {
      final uri =
          Uri.parse(addToWishlist).replace(queryParameters: {'id': itemId});

      log('ShopRepository: Adding item $itemId to wishlist. URI: $uri',
          name: "ShopRepository.addItemToWishlist");
      final response = await client.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final String apiStatus = responseData['status'] as String? ??
            responseData['result'] as String? ??
            'unknown';
        final String apiMessage = responseData['message'] as String? ??
            'Item added to wishlist successfully.';

        if (apiStatus == 'success') {
          return Right(apiMessage);
        } else {
          return Left(Failure(apiMessage));
        }
      } else {
        String errorMessage =
            'Failed to add item to wishlist. API Error: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          }
        } catch (_) {}
        log('ShopRepository: Failed to add item $itemId to wishlist. Status: ${response.statusCode}, Message: $errorMessage, Body: ${response.body}',
            name: "ShopRepository.addItemToWishlist");
        return Left(Failure(errorMessage));
      }
    } catch (e, s) {
      log('ShopRepository: Exception while adding item $itemId to wishlist: $e',
          error: e, stackTrace: s, name: "ShopRepository.addItemToWishlist");
      return Left(Failure(
          'Exception occurred while adding item to wishlist: ${e.toString()}'));
    }
  }

  Future<Either<Failure, String>> removeItemFromWishlist(String itemId) async {
    try {
      final uri = Uri.parse(removeFromWishlist)
          .replace(queryParameters: {'id': itemId});
      log('ShopRepository: Removing item $itemId from wishlist. URI: $uri',
          name: "ShopRepository.removeItemFromWishlist");

      final response = await client.delete(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );
      log('ShopRepository: Remove from wishlist API Status for item $itemId: ${response.statusCode}',
          name: "ShopRepository.removeItemFromWishlist");

      if (response.statusCode == 200 ||
          response.statusCode == 202 ||
          response.statusCode == 204) {
        if (response.statusCode == 204 || response.body.isEmpty) {
          log('ShopRepository: Item $itemId successfully removed from wishlist (204 No Content or empty body).',
              name: "ShopRepository.removeItemFromWishlist");
          return Right('Item successfully removed from wishlist.');
        }

        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final String apiStatus = responseData['status'] as String? ??
            responseData['result'] as String? ??
            'unknown';
        final String apiMessage = responseData['message'] as String? ??
            'Item removed from wishlist successfully.';

        if (apiStatus == 'success') {
          return Right(apiMessage);
        } else {
          log('ShopRepository: Remove from wishlist API logical error for item $itemId: $apiMessage',
              name: "ShopRepository.removeItemFromWishlist");
          return Left(Failure(apiMessage));
        }
      } else {
        String errorMessage =
            'Failed to remove item from wishlist. API Error: ${response.statusCode}';
        try {
          if (response.body.isNotEmpty) {
            final errorData = jsonDecode(response.body) as Map<String, dynamic>;
            if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String;
            }
          }
        } catch (_) {}
        log('ShopRepository: Failed to remove item $itemId from wishlist. Status: ${response.statusCode}, Message: $errorMessage, Body: ${response.body}',
            name: "ShopRepository.removeItemFromWishlist");
        return Left(Failure(errorMessage));
      }
    } catch (e, s) {
      log('ShopRepository: Exception while removing item $itemId from wishlist: $e',
          error: e,
          stackTrace: s,
          name: "ShopRepository.removeItemFromWishlist");
      return Left(Failure(
          'Exception occurred while removing item from wishlist: ${e.toString()}'));
    }
  }

  Future<Either<Failure, String>> submitReview({
    required String itemId,
    required double rating,
    required String review,
  }) async {
    try {
      final Uri uri = Uri.parse(submitReviewUrl);

      final Map<String, dynamic> requestBody = {
        "item": itemId,
        "rate": rating,
        "review": review,
      };

      log("Submitting review for item $itemId: $requestBody",
          name: "ShopRepository.submitReview");

      final response = await client.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(requestBody),
      );

      log("Submit Review API Status: ${response.statusCode}",
          name: "ShopRepository.submitReview");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final String apiMessage = responseData['message'] as String? ??
            'Review submitted successfully.';

        if (responseData['result'] == 'success') {
          return Right(apiMessage);
        } else {
          return Left(Failure(apiMessage));
        }
      } else {
        String errorMessage =
            'Failed to submit review. API Error: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          }
        } catch (_) {}
        return Left(Failure(errorMessage));
      }
    } catch (e, stackTrace) {
      log('Exception in submitReview: $e',
          error: e,
          stackTrace: stackTrace,
          name: "ShopRepository.submitReview");
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<Either<Failure, List<WishlistItem>>> getWishlistItems() async {
    final uri = Uri.parse(getWishlists);
    log("Fetching wishlist items from: $uri",
        name: "ShopRepository.getWishlistItems");

    try {
      final response = await client.get(uri);
      log("Wishlist API Status: ${response.statusCode}",
          name: "ShopRepository.getWishlistItems");

      if (response.statusCode == 200) {
        final decodedJson = jsonDecode(response.body) as Map<String, dynamic>;

        if (decodedJson['result'] == 'success') {
          final content = decodedJson['content'] as Map<String, dynamic>?;

          if (content != null && content['items'] is List) {
            final itemsList = content['items'] as List;

            try {
              final List<WishlistItem> wishlistItems = itemsList
                  .map((itemJson) =>
                      WishlistItem.fromJson(itemJson as Map<String, dynamic>))
                  .toList();
              log("Successfully parsed ${wishlistItems.length} wishlist items.",
                  name: "ShopRepository.getWishlistItems");
              return Right(wishlistItems);
            } catch (e, s) {
              log('Failed to parse wishlist items.',
                  error: e,
                  stackTrace: s,
                  name: 'ShopRepository.getWishlistItems');
              return Left(Failure('Error parsing wishlist data.'));
            }
          } else {
            log("Wishlist is empty (no valid 'items' array in content).",
                name: "ShopRepository.getWishlistItems");
            return Right([]);
          }
        } else {
          final message = decodedJson['message'] as String? ??
              'API indicated failure for wishlist.';
          return Left(Failure(message));
        }
      } else {
        String errorMessage =
            'Failed to load wishlist: status code ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String;
          }
        } catch (_) {}
        return Left(Failure(errorMessage));
      }
    } catch (e, stackTrace) {
      log('Exception in getWishlistItems: $e',
          error: e,
          stackTrace: stackTrace,
          name: "ShopRepository.getWishlistItems");
      return Left(Failure('Failed to process wishlist request: $e'));
    }
  }

  Future<Either<Failure, Cart>> getCartItems() async {
    final uri = Uri.parse(getCartItemsUrl);
    log("Fetching cart items from: $uri", name: "ShopRepository.getCartItems");

    try {
      final response = await client.get(uri);
      log("Cart API Status: ${response.statusCode}",
          name: "ShopRepository.getCartItems");

      if (response.statusCode == 200) {
        final decodedJson = jsonDecode(response.body) as Map<String, dynamic>;

        if (decodedJson['result'] == 'success' &&
            decodedJson['content'] != null) {
          final cart =
              Cart.fromJson(decodedJson['content'] as Map<String, dynamic>);
          log("Successfully parsed ${cart.items.length} cart items.",
              name: "ShopRepository.getCartItems");
          return Right(cart);
        } else {
          if (decodedJson['message']?.toLowerCase().contains('cart is empty') ==
              true) {
            return Right(Cart(items: [], totalPrice: 0.0));
          }
          final message = decodedJson['message'] as String? ??
              'API failed to fetch cart items.';
          return Left(Failure(message));
        }
      } else {
        String errorMessage =
            'Failed to load cart. Status: ${response.statusCode}';
        return Left(Failure(errorMessage));
      }
    } catch (e, s) {
      log('Exception in getCartItems: $e',
          error: e, stackTrace: s, name: "ShopRepository.getCartItems");
      return Left(Failure('Failed to process cart request: $e'));
    }
  }

  Future<Either<Failure, String>> removeItemFromCart(String itemId) async {
    final uri =
        Uri.parse(removeFromCart).replace(queryParameters: {'id': itemId});
    log("Removing item $itemId from cart. URI: $uri",
        name: "ShopRepository.removeItemFromCart");

    try {
      final response = await client.delete(uri);
      log("Remove from Cart API Status: ${response.statusCode}",
          name: "ShopRepository.removeItemFromCart");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final message =
            responseData['message'] as String? ?? 'Item removed successfully.';
        if (responseData['result'] == 'success') {
          return Right(message);
        } else {
          return Left(
              Failure(responseData['message'] ?? "Failed to remove item."));
        }
      } else if (response.statusCode == 204) {
        return Right('Item removed successfully.');
      } else {
        return Left(Failure(
            'Failed to remove item. API Error: ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Exception in removeItemFromCart: $e',
          error: e, stackTrace: s, name: "ShopRepository.removeItemFromCart");
      return Left(Failure('An exception occurred: $e'));
    }
  }

  Future<Either<Failure, String>> confirmPayment({
    required String phone,
    required String paymentMethodId,
    required File proofImage,
  }) async {
    final String? email = await Settings.getUserEmail();

    if (email == null || email.isEmpty) {
      log('Could not submit payment: User email is not available in Settings.',
          name: "ShopRepository");
      return Left(Failure('Your email is not available. Please log in again.'));
    }

    final uri = Uri.parse(submitEcommercePaymentConfirmation);
    log("Confirming payment to: $uri", name: "ShopRepository.confirmPayment");

    try {
      final request = http.MultipartRequest('POST', uri);
      final String? token = await Settings.getAccessToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
        log('Authorization header set for payment confirmation.',
            name: "ShopRepository.confirmPayment");
      } else {
        log('Payment confirmation failed: No access token found.',
            name: "ShopRepository.confirmPayment");
        return Left(Failure('Authentication failed. Please log in again.'));
      }

      request.fields['name'] = email;
      request.fields['email'] = email;
      request.fields['phone'] = phone;
      request.fields['method'] = paymentMethodId;

      request.files.add(
        await http.MultipartFile.fromPath(
          'proof',
          proofImage.path,
        ),
      );

      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      log("Confirm Payment API Status: ${response.statusCode}",
          name: "ShopRepository.confirmPayment");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final apiStatus = responseData['result'] as String? ?? 'unknown';
        final apiMessage = responseData['message'] as String? ??
            'Payment submitted successfully.';

        if (apiStatus == 'success') {
          return Right(apiMessage);
        } else {
          return Left(Failure(apiMessage));
        }
      } else {
        String errorMessage =
            'Failed to submit payment. API Error: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          errorMessage = errorData['message'] as String? ?? errorMessage;
        } catch (_) {}
        log(errorMessage,
            name: "ShopRepository.confirmPayment", error: response.body);
        return Left(Failure(errorMessage));
      }
    } catch (e, s) {
      log('Exception in confirmPayment: $e',
          error: e, stackTrace: s, name: "ShopRepository.confirmPayment");
      return Left(Failure('An exception occurred: $e'));
    }
  }
}
