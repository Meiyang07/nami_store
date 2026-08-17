import 'package:flutter/foundation.dart';

import '../config/app_constants.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../services/admin_service.dart';
import '../services/product_service.dart';

class AdminProvider
    extends ChangeNotifier {
  final ProductService
      _productService;

  final AdminService
      _adminService;

  AdminProvider(
    this._productService,
    this._adminService,
  );

  final List<Product>
      _products = [];

  final List<AppUser>
      _users = [];

  bool _isLoading = false;
  bool _isMutating = false;
  bool _isLoaded = false;

  String? _errorMessage;

  List<Product> get products {
    return List.unmodifiable(
      _products,
    );
  }

  List<AppUser> get users {
    return List.unmodifiable(
      _users,
    );
  }

  bool get isLoading =>
      _isLoading;

  bool get isMutating =>
      _isMutating;

  bool get isLoaded =>
      _isLoaded;

  String? get errorMessage =>
      _errorMessage;

  int get productCount =>
      _products.length;

  int get userCount =>
      _users.length;

  int get adminCount {
    return _users
        .where(
          (user) =>
              user.isAdmin,
        )
        .length;
  }

  List<Product>
      get lowStockProducts {
    final list =
        _products.where(
      (product) {
        return product.stock <= 10;
      },
    ).toList();

    list.sort(
      (a, b) =>
          a.stock.compareTo(
        b.stock,
      ),
    );

    return list;
  }

  List<String>
      get availableCategories {
    final categories =
        _products
            .map(
              (product) =>
                  product.category,
            )
            .where(
              (category) =>
                  category
                      .trim()
                      .isNotEmpty,
            )
            .toSet()
            .toList();

    categories.sort();

    return categories;
  }

  Future<void>
      loadAdminData() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final results =
          await Future.wait<Object>([
        _productService
            .getProducts(
          limit: 0,
          skip: 0,
        ),
        _adminService
            .getUsers(),
      ]);

      final productPage =
          results[0]
              as ProductPage;

      final users =
          results[1]
              as List<AppUser>;

      _products
        ..clear()
        ..addAll(
          productPage.products,
        );

      _users
        ..clear()
        ..addAll(
          users,
        );

      _isLoaded = true;
    } catch (error) {
      _errorMessage =
          'Could not load admin data: '
          '$error';
    } finally {
      _isLoading = false;

      notifyListeners();
    }
  }

  Future<bool> addProduct({
    required String title,
    required String description,
    required String category,
    required double priceNpr,
    required int stock,
    required double discountPercentage,
    required String imageUrl,
  }) async {
    _startMutation();

    try {
      final priceUsd =
          priceNpr /
              AppConstants.usdToNpr;

      final payload =
          <String, dynamic>{
        'title': title,
        'description':
            description,
        'category':
            category,
        'price': priceUsd,
        'stock': stock,
        'discountPercentage':
            discountPercentage,
        'thumbnail':
            imageUrl,
        'images': imageUrl
                .trim()
                .isEmpty
            ? <String>[]
            : <String>[
                imageUrl,
              ],
      };

      final response =
          await _adminService
              .addProduct(
        payload,
      );

      final id =
          _asInt(
            response['id'],
          ) ??
          _nextProductId();

      final localJson =
          <String, dynamic>{
        ...payload,
        'id': id,
        'rating': 0.0,
        'tags': [
          category,
        ],
        'brand': 'नाMI',
        'reviews':
            <dynamic>[],
        'availabilityStatus':
            stock > 0
                ? 'In Stock'
                : 'Out of Stock',
      };

      _products.insert(
        0,
        Product.fromJson(
          localJson,
        ),
      );

      notifyListeners();

      return true;
    } catch (error) {
      _errorMessage =
          'Could not add product: '
          '$error';

      return false;
    } finally {
      _finishMutation();
    }
  }

  Future<bool> updateProduct({
    required Product product,
    required String title,
    required String description,
    required String category,
    required double priceNpr,
    required int stock,
    required double discountPercentage,
    required String imageUrl,
  }) async {
    _startMutation();

    try {
      final priceUsd =
          priceNpr /
              AppConstants.usdToNpr;

      final payload =
          <String, dynamic>{
        'title': title,
        'description':
            description,
        'category':
            category,
        'price': priceUsd,
        'stock': stock,
        'discountPercentage':
            discountPercentage,
        'thumbnail':
            imageUrl,
        'images': imageUrl
                .trim()
                .isEmpty
            ? product.images
            : [
                imageUrl,
              ],
      };

      await _adminService
          .updateProduct(
        product.id,
        payload,
      );

      final index =
          _products.indexWhere(
        (item) =>
            item.id ==
            product.id,
      );

      if (index >= 0) {
        final updatedJson =
            <String, dynamic>{
          ...product.toJson(),
          ...payload,
          'availabilityStatus':
              stock > 0
                  ? stock <= 10
                      ? 'Low Stock'
                      : 'In Stock'
                  : 'Out of Stock',
        };

        _products[index] =
            Product.fromJson(
          updatedJson,
        );
      }

      notifyListeners();

      return true;
    } catch (error) {
      _errorMessage =
          'Could not update product: '
          '$error';

      return false;
    } finally {
      _finishMutation();
    }
  }

  Future<bool> deleteProduct(
    int productId,
  ) async {
    _startMutation();

    try {
      await _adminService
          .deleteProduct(
        productId,
      );

      _products.removeWhere(
        (product) =>
            product.id ==
            productId,
      );

      notifyListeners();

      return true;
    } catch (error) {
      _errorMessage =
          'Could not delete product: '
          '$error';

      return false;
    } finally {
      _finishMutation();
    }
  }

  Future<bool> updateUserRole(
    AppUser user,
    String role,
  ) async {
    if (user.role == role) {
      return true;
    }

    _startMutation();

    try {
      await _adminService
          .updateUserRole(
        user.id,
        role,
      );

      final index =
          _users.indexWhere(
        (item) =>
            item.id ==
            user.id,
      );

      if (index >= 0) {
        _users[index] =
            user.copyWith(
          role: role,
        );
      }

      notifyListeners();

      return true;
    } catch (error) {
      _errorMessage =
          'Could not update user: '
          '$error';

      return false;
    } finally {
      _finishMutation();
    }
  }

  Future<bool> deleteUser(
    int userId,
  ) async {
    _startMutation();

    try {
      await _adminService
          .deleteUser(
        userId,
      );

      _users.removeWhere(
        (user) =>
            user.id ==
            userId,
      );

      notifyListeners();

      return true;
    } catch (error) {
      _errorMessage =
          'Could not delete user: '
          '$error';

      return false;
    } finally {
      _finishMutation();
    }
  }

  void clearError() {
    _errorMessage = null;

    notifyListeners();
  }

  void _startMutation() {
    _isMutating = true;
    _errorMessage = null;

    notifyListeners();
  }

  void _finishMutation() {
    _isMutating = false;

    notifyListeners();
  }

  int _nextProductId() {
    if (_products.isEmpty) {
      return 1;
    }

    var maxId = 0;

    for (final product
        in _products) {
      if (product.id > maxId) {
        maxId = product.id;
      }
    }

    return maxId + 1;
  }
}

int? _asInt(
  dynamic value,
) {
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
    value?.toString() ?? '',
  );
}