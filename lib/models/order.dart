import 'address.dart';
import 'cart_item.dart';

enum OrderStatus {
  processing,
  confirmed,
  packed,
  shipped,
  outForDelivery,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.processing:
        return 'Processing';

      case OrderStatus.confirmed:
        return 'Confirmed';

      case OrderStatus.packed:
        return 'Packed';

      case OrderStatus.shipped:
        return 'Shipped';

      case OrderStatus.outForDelivery:
        return 'Out for Delivery';

      case OrderStatus.delivered:
        return 'Delivered';

      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Order {
  final String id;

  final int? userId;

  final List<CartItem> items;

  final Address shippingAddress;

  final String paymentMethod;

  final double subtotal;

  final double discount;

  final double deliveryFee;

  final double tax;

  final double total;

  final String currency;

  final OrderStatus status;

  final DateTime createdAt;

  final DateTime? estimatedDelivery;

  const Order({
    required this.id,
    this.userId,
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    this.currency = 'NPR',
    this.status = OrderStatus.processing,
    required this.createdAt,
    this.estimatedDelivery,
  });

  int get itemCount {
    return items.fold<int>(
      0,
      (total, item) {
        return total + item.quantity;
      },
    );
  }

  bool get isCancelled {
    return status == OrderStatus.cancelled;
  }

  bool get isDelivered {
    return status == OrderStatus.delivered;
  }

  bool get isActive {
    return !isCancelled && !isDelivered;
  }

  bool get canCancel {
    return status == OrderStatus.processing ||
        status == OrderStatus.confirmed;
  }

  Order copyWith({
    String? id,
    int? userId,
    List<CartItem>? items,
    Address? shippingAddress,
    String? paymentMethod,
    double? subtotal,
    double? discount,
    double? deliveryFee,
    double? tax,
    double? total,
    String? currency,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? estimatedDelivery,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      shippingAddress:
          shippingAddress ?? this.shippingAddress,
      paymentMethod:
          paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      deliveryFee:
          deliveryFee ?? this.deliveryFee,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      estimatedDelivery:
          estimatedDelivery ?? this.estimatedDelivery,
    );
  }

  factory Order.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'];

    return Order(
      id: json['id']?.toString() ?? '',
      userId: _asNullableInt(
        json['userId'],
      ),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CartItem.fromJson(
                  Map<String, dynamic>.from(
                    item,
                  ),
                ),
              )
              .toList()
          : [],
      shippingAddress:
          json['shippingAddress'] is Map
              ? Address.fromJson(
                  Map<String, dynamic>.from(
                    json['shippingAddress'],
                  ),
                )
              : const Address(),
      paymentMethod:
          json['paymentMethod']?.toString() ?? '',
      subtotal: _asDouble(
        json['subtotal'],
      ),
      discount: _asDouble(
        json['discount'],
      ),
      deliveryFee: _asDouble(
        json['deliveryFee'],
      ),
      tax: _asDouble(
        json['tax'],
      ),
      total: _asDouble(
        json['total'],
      ),
      currency:
          json['currency']?.toString() ?? 'NPR',
      status: _parseStatus(
        json['status']?.toString(),
      ),
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      estimatedDelivery: DateTime.tryParse(
        json['estimatedDelivery']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items
          .map(
            (item) => item.toJson(),
          )
          .toList(),
      'shippingAddress':
          shippingAddress.toJson(),
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'discount': discount,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'total': total,
      'currency': currency,
      'status': status.name,
      'createdAt':
          createdAt.toIso8601String(),
      'estimatedDelivery':
          estimatedDelivery?.toIso8601String(),
    };
  }

  static OrderStatus _parseStatus(
    String? value,
  ) {
    for (final status
        in OrderStatus.values) {
      if (status.name == value) {
        return status;
      }
    }

    return OrderStatus.processing;
  }
}

double _asDouble(
  dynamic value,
) {
  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}

int? _asNullableInt(
  dynamic value,
) {
  if (value == null) {
    return null;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
    value.toString(),
  );
}