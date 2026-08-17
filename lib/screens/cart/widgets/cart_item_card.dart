import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../models/cart_item.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onProductTap;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onProductTap,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? AppColors.darkDivider : AppColors.gray200,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _mainRow(context),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _quantityControl(),
                    const Spacer(),
                    Text(
                      AppConstants.formatNpr(item.subtotal),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _mainRow(context)),
              const SizedBox(width: 16),
              _quantityControl(),
              const SizedBox(width: 22),
              SizedBox(
                width: 105,
                child: Text(
                  AppConstants.formatNpr(item.subtotal),
                  textAlign: TextAlign.right,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mainRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onProductTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 92,
              height: 106,
              child: CachedNetworkImage(
                imageUrl: item.product.thumbnail,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(
                  color: AppColors.gray100,
                  child: const Icon(Icons.image_outlined),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((item.product.brand ?? '').isNotEmpty)
                Text(
                  item.product.brand!.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              const SizedBox(height: 4),
              InkWell(
                onTap: onProductTap,
                child: Text(
                  item.product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                AppConstants.formatNpr(item.unitPrice),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (item.selectedSize != null)
                Text(
                  'Size: ${item.selectedSize}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (item.selectedColor != null)
                Text(
                  'Color: ${item.selectedColor}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: 4),
              Text(
                item.product.isInStock
                    ? '${item.product.stock} available'
                    : 'Out of stock',
                style: TextStyle(
                  fontSize: 12,
                  color: item.product.isInStock
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('Remove'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quantityControl() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.gray300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove, size: 18),
            tooltip: 'Decrease',
          ),
          Text(
            item.quantity.toString(),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          IconButton(
            onPressed:
                item.quantity < item.product.stock ? onIncrease : null,
            icon: const Icon(Icons.add, size: 18),
            tooltip: 'Increase',
          ),
        ],
      ),
    );
  }
}
