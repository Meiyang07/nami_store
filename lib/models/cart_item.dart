import '../config/app_constants.dart';
import 'product.dart';

class CartItem {
  final Product product;
  final int quantity;

  final String? selectedSize;
  final String? selectedColor;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize,
    this.selectedColor,
  });

  String get itemKey {
    return '${product.id}-'
        '${selectedSize ?? 'no-size'}-'
        '${selectedColor ?? 'no-color'}';
  }

  double get unitPriceUsd {
    return product.discountedPrice;
  }

  double get unitPrice {
    return AppConstants
        .usdToNprAmount(
          unitPriceUsd,
        )
        .toDouble();
  }

  double get subtotal {
    return unitPrice * quantity;
  }

  CartItem copyWith({
    Product? product,
    int? quantity,
    String? selectedSize,
    String? selectedColor,
    bool clearSize = false,
    bool clearColor = false,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity:
          quantity ?? this.quantity,
      selectedSize: clearSize
          ? null
          : selectedSize ??
              this.selectedSize,
      selectedColor: clearColor
          ? null
          : selectedColor ??
              this.selectedColor,
    );
  }

  factory CartItem.fromJson(
    Map<String, dynamic> json,
  ) {
    final productData =
        json['product'];

    if (productData is! Map) {
      throw const FormatException(
        'Cart item does not contain '
        'a valid product.',
      );
    }

    final parsedQuantity =
        _asInt(
      json['quantity'],
    );

    return CartItem(
      product: Product.fromJson(
        Map<String, dynamic>.from(
          productData,
        ),
      ),
      quantity:
          parsedQuantity <= 0
              ? 1
              : parsedQuantity,
      selectedSize:
          json['selectedSize']
              ?.toString(),
      selectedColor:
          json['selectedColor']
              ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product':
          product.toJson(),
      'quantity': quantity,
      'selectedSize':
          selectedSize,
      'selectedColor':
          selectedColor,
    };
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