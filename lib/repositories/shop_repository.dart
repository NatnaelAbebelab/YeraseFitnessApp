import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../data/shop_item_model.dart';
import '../data/shop_item_category_model.dart';

class ShopRepository {
  final InterceptedClient client;

  ShopRepository({required this.client});

  Future<Either<Failure, List<ShopItem>>> getShopItems() async {
    try {
      final response = await client.get(Uri.parse(getShopItem));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final content = data['content'] as Map<String, dynamic>?;

        if (content == null || content['results'] == null) {
          return const Right([]);
        }

        final List<dynamic> itemsList = content['results'] as List<dynamic>;

        log('Shop items received: $itemsList');
        final shopItems = itemsList.map((item) => ShopItem.fromJson(item as Map<String, dynamic>)).toList();

        return Right(shopItems);
      } else {
        return Left(Failure('Failed to get shop items: status code ${response.statusCode}'));
      }
    } catch (e) {
      return Left(Failure('Failed to get shop items: $e'));
    }
  }

  Future<Either<Failure, List<ShopItemCategoryModel>>> getShopCategories() async {
    try {
      final response = await client.get(Uri.parse(getShopItemsCategories));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map;
        final categoriesList = data['content'] as List;
        return Right(
            categoriesList.map((cat) => ShopItemCategoryModel.fromJson(cat)).toList());
      } else {
        return Left(Failure('Failed to get shop categories'));
      }
    } catch (e) {
      return Left(Failure('Failed to get shop categories: $e'));
    }
  }
}
