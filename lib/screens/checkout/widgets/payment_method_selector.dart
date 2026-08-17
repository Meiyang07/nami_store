import 'package:flutter/material.dart';

enum CheckoutPaymentMethod {
  cashOnDelivery,
  esewa,
  khalti,
  fonepay,
  card,
}

extension CheckoutPaymentMethodX on CheckoutPaymentMethod {
  String get label {
    switch (this) {
      case CheckoutPaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case CheckoutPaymentMethod.esewa:
        return 'eSewa';
      case CheckoutPaymentMethod.khalti:
        return 'Khalti';
      case CheckoutPaymentMethod.fonepay:
        return 'Fonepay';
      case CheckoutPaymentMethod.card:
        return 'Visa / Mastercard';
    }
  }

  IconData get icon {
    switch (this) {
      case CheckoutPaymentMethod.cashOnDelivery:
        return Icons.payments_outlined;
      case CheckoutPaymentMethod.esewa:
        return Icons.account_balance_wallet_outlined;
      case CheckoutPaymentMethod.khalti:
        return Icons.wallet_outlined;
      case CheckoutPaymentMethod.fonepay:
        return Icons.qr_code_2_outlined;
      case CheckoutPaymentMethod.card:
        return Icons.credit_card_outlined;
    }
  }

  bool get simulated {
    return this != CheckoutPaymentMethod.cashOnDelivery;
  }
}

class PaymentMethodSelector extends StatelessWidget {
  final CheckoutPaymentMethod selected;
  final ValueChanged<CheckoutPaymentMethod> onChanged;

  const PaymentMethodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: CheckoutPaymentMethod.values.map((method) {
        final active = method == selected;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(method),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  width: active ? 2 : 1,
                  color: active
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(method.icon),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          method.label,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (method.simulated)
                          Text(
                            'Demo payment method',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    active
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: active
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
