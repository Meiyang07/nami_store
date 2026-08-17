import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class ProductSizeSelector
    extends StatelessWidget {
  final List<String> sizes;

  final String? selectedSize;

  final ValueChanged<String> onChanged;

  const ProductSizeSelector({
    super.key,
    required this.sizes,
    required this.selectedSize,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'SIZE',
          style: AppTextStyles.label(),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: sizes.map(
            (size) {
              final selected =
                  selectedSize == size;

              return ChoiceChip(
                label: Text(size),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) {
                  onChanged(size);
                },
              );
            },
          ).toList(),
        ),
      ],
    );
  }
}

class ProductColorSelector
    extends StatelessWidget {
  final List<String> colors;

  final String? selectedColor;

  final ValueChanged<String> onChanged;

  const ProductColorSelector({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'COLOR',
          style: AppTextStyles.label(),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: colors.map(
            (color) {
              final selected =
                  selectedColor == color;

              return InkWell(
                borderRadius:
                    BorderRadius.circular(
                  30,
                ),
                onTap: () {
                  onChanged(color);
                },
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 160,
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                    border: Border.all(
                      color: selected
                          ? AppColors.black
                          : AppColors.gray300,
                      width:
                          selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      Container(
                        width: 17,
                        height: 17,
                        decoration: BoxDecoration(
                          color: _colorValue(
                            color,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color == 'White'
                                ? AppColors.gray300
                                : Colors.transparent,
                          ),
                        ),
                      ),

                      const SizedBox(width: 7),

                      Text(
                        color,
                        style:
                            AppTextStyles.bodySmall(
                          color: AppColors.black,
                        ).copyWith(
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  Color _colorValue(
    String name,
  ) {
    switch (name.toLowerCase()) {
      case 'black':
        return AppColors.black;

      case 'white':
        return AppColors.white;

      case 'gray':
      case 'grey':
        return AppColors.gray500;

      case 'navy':
        return const Color(
          0xFF1E2A3A,
        );

      case 'brown':
        return const Color(
          0xFF705548,
        );

      default:
        return AppColors.gray400;
    }
  }
}