import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class QuantitySelector extends StatelessWidget {
  final int quantity;

  final int maxQuantity;

  final ValueChanged<int> onChanged;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QuantityButton(
          icon: Icons.remove,
          enabled: quantity > 1,
          onPressed: () {
            onChanged(
              quantity - 1,
            );
          },
        ),

        Container(
          width: 52,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(
                color: AppColors.gray300,
              ),
            ),
          ),
          child: Text(
            quantity.toString(),
            style:
                AppTextStyles.title(),
          ),
        ),

        _QuantityButton(
          icon: Icons.add,
          enabled:
              quantity < maxQuantity,
          onPressed: () {
            onChanged(
              quantity + 1,
            );
          },
        ),
      ],
    );
  }
}

class _QuantityButton
    extends StatelessWidget {
  final IconData icon;

  final bool enabled;

  final VoidCallback onPressed;

  const _QuantityButton({
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        onPressed:
            enabled ? onPressed : null,
        style:
            OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              0,
            ),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
        ),
      ),
    );
  }
}