import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/cart_item.dart';

class CartItemCard
    extends StatelessWidget {
  final CartItem item;

  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;
  final VoidCallback onProductTap;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context)
                .brightness ==
            Brightness.dark;

    return Container(
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: LayoutBuilder(
        builder: (
          context,
          constraints,
        ) {
          if (constraints.maxWidth <
              620) {
            return _mobileLayout(
              context,
            );
          }

          return _desktopLayout(
            context,
          );
        },
      ),
    );
  }

  Widget _desktopLayout(
    BuildContext context,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _image(),

        const SizedBox(width: 18),

        Expanded(
          child: _details(
            context,
          ),
        ),

        const SizedBox(width: 20),

        Column(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Text(
              AppConstants.formatNpr(
                item.subtotal,
              ),
              style:
                  AppTextStyles.price(
                color:
                    _primaryColor(
                  context,
                ),
              ),
            ),

            const SizedBox(height: 18),

            _quantityControls(),

            const SizedBox(height: 12),

            TextButton.icon(
              onPressed: onRemove,
              icon: const Icon(
                Icons.delete_outline,
                size: 17,
              ),
              label:
                  const Text(
                'Remove',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _mobileLayout(
    BuildContext context,
  ) {
    return Column(
      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _image(
              width: 105,
              height: 120,
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(
              child: _details(
                context,
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        const Divider(),

        const SizedBox(height: 12),

        Row(
          children: [
            _quantityControls(),

            const Spacer(),

            Text(
              AppConstants.formatNpr(
                item.subtotal,
              ),
              style:
                  AppTextStyles.price(
                color:
                    _primaryColor(
                  context,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Align(
          alignment:
              Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(
              Icons.delete_outline,
              size: 17,
            ),
            label:
                const Text(
              'Remove',
            ),
          ),
        ),
      ],
    );
  }

  Widget _image({
    double width = 125,
    double height = 145,
  }) {
    return InkWell(
      onTap: onProductTap,
      borderRadius:
          BorderRadius.circular(
        10,
      ),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        child: SizedBox(
          width: width,
          height: height,
          child: item.product.thumbnail
                  .trim()
                  .isEmpty
              ? _fallback()
              : CachedNetworkImage(
                  imageUrl:
                      item.product.thumbnail,
                  fit: BoxFit.cover,
                  placeholder: (
                    context,
                    url,
                  ) {
                    return Container(
                      color:
                          AppColors.gray100,
                    );
                  },
                  errorWidget: (
                    context,
                    url,
                    error,
                  ) {
                    return _fallback();
                  },
                ),
        ),
      ),
    );
  }

  Widget _details(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        if (item.product.brand
                ?.trim()
                .isNotEmpty ==
            true) ...[
          Text(
            item.product.brand!
                .toUpperCase(),
            style:
                AppTextStyles.label(),
          ),

          const SizedBox(height: 5),
        ],

        InkWell(
          onTap: onProductTap,
          child: Text(
            item.product.title,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style:
                AppTextStyles.title(
              color:
                  _primaryColor(
                context,
              ),
            ),
          ),
        ),

        const SizedBox(height: 9),

        Text(
          AppConstants.formatNpr(
            item.unitPrice,
          ),
          style:
              AppTextStyles.bodyMedium(
            color:
                _primaryColor(
              context,
            ),
          ).copyWith(
            fontWeight:
                FontWeight.w600,
          ),
        ),

        if (item.selectedSize !=
                null ||
            item.selectedColor !=
                null) ...[
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.selectedSize !=
                  null)
                _optionChip(
                  'Size',
                  item.selectedSize!,
                  context,
                ),

              if (item.selectedColor !=
                  null)
                _optionChip(
                  'Color',
                  item.selectedColor!,
                  context,
                ),
            ],
          ),
        ],

        const SizedBox(height: 12),

        Text(
          item.product.isInStock
              ? item.quantity >=
                      item.product.stock
                  ? 'Maximum stock selected'
                  : '${item.product.stock} available'
              : 'Currently out of stock',
          style:
              AppTextStyles.bodySmall(
            color:
                item.product.isInStock
                    ? AppColors.success
                    : AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _optionChip(
    String label,
    String value,
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context)
                    .brightness ==
                Brightness.dark
            ? AppColors
                .darkSurfaceSecondary
            : AppColors.gray100,
        borderRadius:
            BorderRadius.circular(
          6,
        ),
      ),
      child: Text(
        '$label: $value',
        style:
            AppTextStyles.bodySmall(),
      ),
    );
  }

  Widget _quantityControls() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(
          color:
              AppColors.gray300,
        ),
        borderRadius:
            BorderRadius.circular(
          8,
        ),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          IconButton(
            tooltip:
                item.quantity <= 1
                    ? 'Remove item'
                    : 'Decrease quantity',
            onPressed:
                onDecrease,
            icon: Icon(
              item.quantity <= 1
                  ? Icons.delete_outline
                  : Icons.remove,
              size: 17,
            ),
          ),

          SizedBox(
            width: 32,
            child: Text(
              item.quantity.toString(),
              textAlign:
                  TextAlign.center,
              style:
                  AppTextStyles.bodyMedium(
                color:
                    AppColors.black,
              ).copyWith(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          IconButton(
            tooltip:
                'Increase quantity',
            onPressed:
                item.product.isInStock &&
                        item.quantity <
                            item.product
                                .stock
                    ? onIncrease
                    : null,
            icon: const Icon(
              Icons.add,
              size: 17,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.gray100,
      alignment:
          Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        color:
            AppColors.gray400,
      ),
    );
  }

  Color _primaryColor(
    BuildContext context,
  ) {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}