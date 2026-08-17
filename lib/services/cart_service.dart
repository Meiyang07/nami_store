import '../config/app_constants.dart';
import '../models/cart_item.dart';

class CartSummary {
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double tax;
  final double total;

  const CartSummary({
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.tax,
    required this.total,
  });
}

class CartService {
  const CartService();

  int calculateItemCount(
    List<CartItem> items,
  ) {
    return items.fold(
      0,
      (total, item) =>
          total + item.quantity,
    );
  }

  double calculateSubtotal(
    List<CartItem> items,
  ) {
    return items.fold<double>(
      0,
      (total, item) =>
          total + item.subtotal,
    );
  }

  double calculateDiscount({
    required double subtotal,
    String? promoCode,
  }) {
    switch (
        promoCode?.trim().toUpperCase()) {
      case 'NAMI10':
        return subtotal * 0.10;

      case 'WELCOME15':
        return subtotal * 0.15;

      default:
        return 0;
    }
  }

  double calculateDelivery({
    required double subtotal,
    String? promoCode,
  }) {
    if (subtotal <= 0) {
      return 0;
    }

    if (promoCode
            ?.trim()
            .toUpperCase() ==
        'FREESHIP') {
      return 0;
    }

    if (subtotal >=
        AppConstants
            .freeDeliveryThreshold) {
      return 0;
    }

    return AppConstants
        .defaultDeliveryFee;
  }

  double calculateTax({
    required double subtotal,
  }) {
    // Demo project:
    // tax is intentionally kept at 0.
    return 0;
  }

  double calculateTotal({
    required double subtotal,
    required double discount,
    required double deliveryFee,
    required double tax,
  }) {
    final total = subtotal -
        discount +
        deliveryFee +
        tax;

    return total < 0 ? 0 : total;
  }

  CartSummary calculateSummary({
    required List<CartItem> items,
    String? promoCode,
  }) {
    final subtotal =
        calculateSubtotal(items);

    final discount =
        calculateDiscount(
      subtotal: subtotal,
      promoCode: promoCode,
    );

    final deliveryFee =
        calculateDelivery(
      subtotal: subtotal,
      promoCode: promoCode,
    );

    final tax = calculateTax(
      subtotal: subtotal,
    );

    final total = calculateTotal(
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      tax: tax,
    );

    return CartSummary(
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      tax: tax,
      total: total,
    );
  }

  bool isValidPromoCode(
    String code,
  ) {
    const validCodes = {
      'NAMI10',
      'WELCOME15',
      'FREESHIP',
    };

    return validCodes.contains(
      code.trim().toUpperCase(),
    );
  }
}