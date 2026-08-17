import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  final StorageService _storageService;
  final CartService _cartService;

  CartProvider(
    this._storageService,
    this._cartService,
  );

  final List<CartItem> _items = [];

  bool _isInitialized = false;

  String? _promoCode;

  List<CartItem> get items =>
      List.unmodifiable(_items);

  bool get isInitialized =>
      _isInitialized;

  String? get promoCode =>
      _promoCode;

  bool get isEmpty =>
      _items.isEmpty;

  bool get isNotEmpty =>
      _items.isNotEmpty;

  bool get hasUnavailableItems {
    return _items.any(
      (item) =>
          !item.product.isInStock,
    );
  }

  int get itemCount {
    return _cartService
        .calculateItemCount(
      _items,
    );
  }

  CartSummary get summary {
    return _cartService
        .calculateSummary(
      items: _items,
      promoCode: _promoCode,
    );
  }

  double calculateSubtotal() {
    return summary.subtotal;
  }

  double calculateDiscount() {
    return summary.discount;
  }

  double calculateDelivery() {
    return summary.deliveryFee;
  }

  double calculateTax() {
    return summary.tax;
  }

  double calculateTotal() {
    return summary.total;
  }

  Future<void> loadCart() async {
    final storedItems =
        await _storageService
            .loadCart();

    final storedPromo =
        await _storageService
            .loadPromoCode();

    final sanitizedItems =
        storedItems.map(
      (item) {
        if (item.product.stock <= 0) {
          return item.copyWith(
            quantity: 1,
          );
        }

        final quantity =
            item.quantity.clamp(
          1,
          item.product.stock,
        );

        return item.copyWith(
          quantity: quantity,
        );
      },
    ).toList();

    _items
      ..clear()
      ..addAll(
        sanitizedItems,
      );

    _promoCode =
        storedPromo;

    _isInitialized = true;

    notifyListeners();

    if (sanitizedItems.isNotEmpty) {
      await _saveCart();
    }
  }

  Future<void> addToCart(
    Product product, {
    int quantity = 1,
    String? selectedSize,
    String? selectedColor,
  }) async {
    if (!product.isInStock) {
      return;
    }

    final safeQuantity =
        quantity.clamp(
      1,
      product.stock,
    );

    final newItem =
        CartItem(
      product: product,
      quantity: safeQuantity,
      selectedSize:
          selectedSize,
      selectedColor:
          selectedColor,
    );

    final index =
        _items.indexWhere(
      (item) =>
          item.itemKey ==
          newItem.itemKey,
    );

    if (index >= 0) {
      final current =
          _items[index];

      final updatedQuantity =
          (current.quantity +
                  safeQuantity)
              .clamp(
        1,
        product.stock,
      );

      _items[index] =
          current.copyWith(
        quantity:
            updatedQuantity,
      );
    } else {
      _items.add(
        newItem,
      );
    }

    notifyListeners();

    await _saveCart();
  }

  Future<void> removeFromCart(
    String itemKey,
  ) async {
    _items.removeWhere(
      (item) =>
          item.itemKey ==
          itemKey,
    );

    notifyListeners();

    await _saveCart();
  }

  Future<void> setQuantity(
    String itemKey,
    int quantity,
  ) async {
    final index =
        _items.indexWhere(
      (item) =>
          item.itemKey ==
          itemKey,
    );

    if (index < 0) {
      return;
    }

    final item =
        _items[index];

    if (quantity <= 0) {
      await removeFromCart(
        itemKey,
      );

      return;
    }

    if (item.product.stock <= 0) {
      return;
    }

    final safeQuantity =
        quantity.clamp(
      1,
      item.product.stock,
    );

    if (safeQuantity ==
        item.quantity) {
      return;
    }

    _items[index] =
        item.copyWith(
      quantity:
          safeQuantity,
    );

    notifyListeners();

    await _saveCart();
  }

  Future<void> increaseQuantity(
    String itemKey,
  ) async {
    final index =
        _items.indexWhere(
      (item) =>
          item.itemKey ==
          itemKey,
    );

    if (index < 0) {
      return;
    }

    final item =
        _items[index];

    if (!item.product.isInStock ||
        item.quantity >=
            item.product.stock) {
      return;
    }

    await setQuantity(
      itemKey,
      item.quantity + 1,
    );
  }

  Future<void> decreaseQuantity(
    String itemKey,
  ) async {
    final index =
        _items.indexWhere(
      (item) =>
          item.itemKey ==
          itemKey,
    );

    if (index < 0) {
      return;
    }

    final item =
        _items[index];

    if (item.quantity <= 1) {
      await removeFromCart(
        itemKey,
      );

      return;
    }

    await setQuantity(
      itemKey,
      item.quantity - 1,
    );
  }

  Future<void> clearCart() async {
    _items.clear();
    _promoCode = null;

    notifyListeners();

    await Future.wait([
      _storageService.saveCart(
        _items,
      ),
      _storageService
          .savePromoCode(
        null,
      ),
    ]);
  }

  Future<bool> applyPromoCode(
    String code,
  ) async {
    final normalized =
        code.trim().toUpperCase();

    if (!_cartService
        .isValidPromoCode(
      normalized,
    )) {
      return false;
    }

    _promoCode =
        normalized;

    notifyListeners();

    await _storageService
        .savePromoCode(
      normalized,
    );

    return true;
  }

  Future<void>
      removePromoCode() async {
    _promoCode = null;

    notifyListeners();

    await _storageService
        .savePromoCode(
      null,
    );
  }

  bool containsProduct(
    int productId,
  ) {
    return _items.any(
      (item) =>
          item.product.id ==
          productId,
    );
  }

  Future<void> _saveCart() {
    return _storageService
        .saveCart(
      _items,
    );
  }
}