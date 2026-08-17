import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

class WishlistProvider
    extends ChangeNotifier {
  final StorageService
      _storageService;

  WishlistProvider(
    this._storageService,
  );

  final List<Product>
      _products = [];

  bool _isInitialized = false;

  List<Product> get products =>
      List.unmodifiable(_products);

  bool get isInitialized =>
      _isInitialized;

  int get count =>
      _products.length;

  bool get isEmpty =>
      _products.isEmpty;

  Future<void>
      loadWishlist() async {
    final savedProducts =
        await _storageService
            .loadWishlist();

    _products
      ..clear()
      ..addAll(savedProducts);

    _isInitialized = true;

    notifyListeners();
  }

  bool isWishlisted(
    int productId,
  ) {
    return _products.any(
      (product) =>
          product.id ==
          productId,
    );
  }

  Future<void> addToWishlist(
    Product product,
  ) async {
    if (isWishlisted(
      product.id,
    )) {
      return;
    }

    _products.add(product);

    notifyListeners();

    await _save();
  }

  Future<void>
      removeFromWishlist(
    int productId,
  ) async {
    _products.removeWhere(
      (product) =>
          product.id ==
          productId,
    );

    notifyListeners();

    await _save();
  }

  Future<bool> toggleWishlist(
    Product product,
  ) async {
    if (isWishlisted(
      product.id,
    )) {
      await removeFromWishlist(
        product.id,
      );

      return false;
    }

    await addToWishlist(
      product,
    );

    return true;
  }

  Future<void>
      clearWishlist() async {
    _products.clear();

    notifyListeners();

    await _save();
  }

  Future<void> _save() {
    return _storageService
        .saveWishlist(
      _products,
    );
  }
}