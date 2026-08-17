import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../services/storage_service.dart';

class OrderProvider
    extends ChangeNotifier {
  final StorageService
      _storageService;

  OrderProvider(
    this._storageService,
  );

  final List<Order>
      _orders = [];

  bool _isLoading = false;

  String? _errorMessage;

  List<Order> get orders {
    return List.unmodifiable(
      _orders,
    );
  }

  bool get isLoading =>
      _isLoading;

  String? get errorMessage =>
      _errorMessage;

  bool get isEmpty =>
      _orders.isEmpty;

  int get orderCount =>
      _orders.length;

  int get activeOrderCount {
    return _orders
        .where(
          (order) =>
              order.isActive,
        )
        .length;
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final loaded =
          await _storageService
              .loadOrders();

      loaded.sort(
        (a, b) =>
            b.createdAt
                .compareTo(
          a.createdAt,
        ),
      );

      _orders
        ..clear()
        ..addAll(
          loaded,
        );
    } catch (error) {
      _errorMessage =
          'Could not load orders: '
          '$error';
    } finally {
      _isLoading = false;

      notifyListeners();
    }
  }

  Future<void> addOrder(
    Order order,
  ) async {
    _orders.insert(
      0,
      order,
    );

    notifyListeners();

    await _storageService
        .saveOrders(
      _orders,
    );
  }

  Order? findById(
    String orderId,
  ) {
    for (final order
        in _orders) {
      if (order.id ==
          orderId) {
        return order;
      }
    }

    return null;
  }

  Future<bool> cancelOrder(
    String orderId,
  ) async {
    final order =
        findById(
      orderId,
    );

    if (order == null ||
        !order.canCancel) {
      return false;
    }

    return updateOrderStatus(
      orderId,
      OrderStatus.cancelled,
    );
  }

  Future<bool>
      updateOrderStatus(
    String orderId,
    OrderStatus status,
  ) async {
    final index =
        _orders.indexWhere(
      (order) =>
          order.id ==
          orderId,
    );

    if (index < 0) {
      return false;
    }

    _orders[index] =
        _orders[index]
            .copyWith(
      status: status,
    );

    notifyListeners();

    try {
      await _storageService
          .saveOrders(
        _orders,
      );

      return true;
    } catch (_) {
      return false;
    }
  }
} 