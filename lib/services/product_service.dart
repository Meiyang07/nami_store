import '../config/api_config.dart';
import '../models/category.dart';
import '../models/product.dart';
import 'api_service.dart';

class ProductPage {
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductPage.fromJson(
    Map<String, dynamic> json,
  ) {
    final productData = json['products'];

    final products = productData is List
        ? productData
            .whereType<Map>()
            .map(
              (item) => Product.fromJson(
                Map<String, dynamic>.from(
                  item,
                ),
              ),
            )
            .toList()
        : <Product>[];

    return ProductPage(
      products: products,
      total: _asInt(json['total']),
      skip: _asInt(json['skip']),
      limit: _asInt(json['limit']),
    );
  }
}

class ProductService {
  final ApiService _apiService;

  ProductService(
    this._apiService,
  );

  Future<ProductPage> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    final uri =
        Uri.parse(
      ApiConfig.products,
    ).replace(
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    final response =
        await _apiService.get(
      uri.toString(),
    );

    return _parseProductPage(
      response,
    );
  }

  Future<Product> getProductById(
    int productId,
  ) async {
    final response =
        await _apiService.get(
      ApiConfig.productById(
        productId,
      ),
    );

    if (response is! Map) {
      throw const ApiException(
        'Invalid product response.',
      );
    }

    return Product.fromJson(
      Map<String, dynamic>.from(
        response,
      ),
    );
  }

  Future<ProductPage> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/products/search',
    ).replace(
      queryParameters: {
        'q': query,
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    final response =
        await _apiService.get(
      uri.toString(),
    );

    return _parseProductPage(
      response,
    );
  }

  Future<List<Category>>
      getCategories() async {
    final response =
        await _apiService.get(
      ApiConfig.categories,
    );

    if (response is! List) {
      throw const ApiException(
        'Invalid category response.',
      );
    }

    return response
        .map(Category.fromApi)
        .where(
          (category) =>
              category.slug.isNotEmpty,
        )
        .toList();
  }

  Future<ProductPage>
      getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) async {
    final baseUrl =
        ApiConfig.productsByCategory(
      category,
    );

    final uri =
        Uri.parse(
      baseUrl,
    ).replace(
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    final response =
        await _apiService.get(
      uri.toString(),
    );

    return _parseProductPage(
      response,
    );
  }

  /// Loads several API categories and merges them into
  /// one unique product collection.
  ///
  /// Used for NAMI navigation collections such as Men,
  /// Women and Unisex.
  Future<ProductPage>
      getProductsForCategories(
    List<String> categories,
  ) async {
    if (categories.isEmpty) {
      return getProducts(
        limit: 0,
      );
    }

    final pages =
        await Future.wait(
      categories.map(
        (category) {
          return getProductsByCategory(
            category,
            limit: 0,
          );
        },
      ),
    );

    final uniqueProducts =
        <int, Product>{};

    for (final page in pages) {
      for (final product
          in page.products) {
        uniqueProducts[product.id] =
            product;
      }
    }

    final products =
        uniqueProducts.values.toList();

    return ProductPage(
      products: products,
      total: products.length,
      skip: 0,
      limit: products.length,
    );
  }

  ProductPage _parseProductPage(
    dynamic response,
  ) {
    if (response is! Map) {
      throw const ApiException(
        'Invalid product list response.',
      );
    }

    return ProductPage.fromJson(
      Map<String, dynamic>.from(
        response,
      ),
    );
  }
}

int _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}