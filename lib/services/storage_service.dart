import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

class StorageService {
  static const String _accessTokenKey =
      'nami_access_token';

  static const String _refreshTokenKey =
      'nami_refresh_token';

  static const String _userKey =
      'nami_user';

  static const String _cartKey =
      'nami_cart';

  static const String _wishlistKey =
      'nami_wishlist';

  static const String _themeKey =
      'nami_theme';

  static const String _promoCodeKey =
      'nami_promo_code';

  static const String _recentlyViewedKey =
      'nami_recently_viewed';

  static const String _shippingKey =
      'nami_shipping_address';

  static const String _ordersKey =
      'nami_orders';

  final SharedPreferencesAsync _preferences =
      SharedPreferencesAsync();

  // ---------------------------------------------------------------------------
  // AUTH
  // ---------------------------------------------------------------------------

  Future<void> saveAuthSession({
    required String accessToken,
    required String refreshToken,
    required AppUser user,
  }) async {
    await Future.wait([
      _preferences.setString(
        _accessTokenKey,
        accessToken,
      ),
      _preferences.setString(
        _refreshTokenKey,
        refreshToken,
      ),
      _preferences.setString(
        _userKey,
        jsonEncode(
          user.toJson(),
        ),
      ),
    ]);
  }

  Future<String?> getAccessToken() async {
    return _preferences.getString(
      _accessTokenKey,
    );
  }

  Future<String?> getRefreshToken() async {
    return _preferences.getString(
      _refreshTokenKey,
    );
  }

  Future<AppUser?> getSavedUser() async {
    final raw =
        await _preferences.getString(
      _userKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return null;
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! Map) {
        return null;
      }

      return AppUser.fromJson(
        Map<String, dynamic>.from(
          decoded,
        ),
      );
    } catch (_) {
      await _preferences.remove(
        _userKey,
      );

      return null;
    }
  }

  Future<void> saveUser(
    AppUser user,
  ) async {
    await _preferences.setString(
      _userKey,
      jsonEncode(
        user.toJson(),
      ),
    );
  }

  Future<void> clearAuthSession() async {
    await Future.wait([
      _preferences.remove(
        _accessTokenKey,
      ),
      _preferences.remove(
        _refreshTokenKey,
      ),
      _preferences.remove(
        _userKey,
      ),
    ]);
  }

  // ---------------------------------------------------------------------------
  // CART
  // ---------------------------------------------------------------------------

  Future<void> saveCart(
    List<CartItem> items,
  ) async {
    final data = items
        .map(
          (item) => item.toJson(),
        )
        .toList();

    await _preferences.setString(
      _cartKey,
      jsonEncode(data),
    );
  }

  Future<List<CartItem>> loadCart() async {
    final raw =
        await _preferences.getString(
      _cartKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return [];
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                CartItem.fromJson(
              Map<String, dynamic>.from(
                item,
              ),
            ),
          )
          .toList();
    } catch (_) {
      await _preferences.remove(
        _cartKey,
      );

      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // WISHLIST
  // ---------------------------------------------------------------------------

  Future<void> saveWishlist(
    List<Product> products,
  ) async {
    final data = products
        .map(
          (product) =>
              product.toJson(),
        )
        .toList();

    await _preferences.setString(
      _wishlistKey,
      jsonEncode(data),
    );
  }

  Future<List<Product>>
      loadWishlist() async {
    final raw =
        await _preferences.getString(
      _wishlistKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return [];
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                Product.fromJson(
              Map<String, dynamic>.from(
                item,
              ),
            ),
          )
          .toList();
    } catch (_) {
      await _preferences.remove(
        _wishlistKey,
      );

      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // THEME
  // ---------------------------------------------------------------------------

  Future<void> saveThemeMode(
    String mode,
  ) async {
    await _preferences.setString(
      _themeKey,
      mode,
    );
  }

  Future<String?> loadThemeMode() async {
    return _preferences.getString(
      _themeKey,
    );
  }

  // ---------------------------------------------------------------------------
  // PROMO CODE
  // ---------------------------------------------------------------------------

  Future<void> savePromoCode(
    String? promoCode,
  ) async {
    if (promoCode == null ||
        promoCode.trim().isEmpty) {
      await _preferences.remove(
        _promoCodeKey,
      );

      return;
    }

    await _preferences.setString(
      _promoCodeKey,
      promoCode.trim(),
    );
  }

  Future<String?> loadPromoCode() async {
    return _preferences.getString(
      _promoCodeKey,
    );
  }

  // ---------------------------------------------------------------------------
  // RECENTLY VIEWED
  // ---------------------------------------------------------------------------

  Future<void> saveRecentlyViewed(
    List<Product> products,
  ) async {
    final data = products
        .map(
          (product) =>
              product.toJson(),
        )
        .toList();

    await _preferences.setString(
      _recentlyViewedKey,
      jsonEncode(data),
    );
  }

  Future<List<Product>>
      loadRecentlyViewed() async {
    final raw =
        await _preferences.getString(
      _recentlyViewedKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return [];
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                Product.fromJson(
              Map<String, dynamic>.from(
                item,
              ),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // SHIPPING ADDRESS
  // ---------------------------------------------------------------------------

  Future<void> saveShippingAddress(
    Address address,
  ) async {
    await _preferences.setString(
      _shippingKey,
      jsonEncode(
        address.toJson(),
      ),
    );
  }

  Future<Address?>
      loadShippingAddress() async {
    final raw =
        await _preferences.getString(
      _shippingKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return null;
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! Map) {
        return null;
      }

      return Address.fromJson(
        Map<String, dynamic>.from(
          decoded,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // ORDERS
  // ---------------------------------------------------------------------------

  Future<List<Order>>
      loadOrders() async {
    final raw =
        await _preferences.getString(
      _ordersKey,
    );

    if (raw == null ||
        raw.isEmpty) {
      return [];
    }

    try {
      final decoded =
          jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                Order.fromJson(
              Map<String, dynamic>.from(
                item,
              ),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(
    List<Order> orders,
  ) async {
    final data = orders
        .map(
          (order) =>
              order.toJson(),
        )
        .toList();

    await _preferences.setString(
      _ordersKey,
      jsonEncode(data),
    );
  }

  Future<void> addOrder(
    Order order,
  ) async {
    final orders =
        await loadOrders();

    orders.insert(
      0,
      order,
    );

    await saveOrders(
      orders,
    );
  }
}