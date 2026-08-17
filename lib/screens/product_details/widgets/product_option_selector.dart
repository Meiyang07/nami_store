import 'package:flutter/material.dart';

class ProductSizeSelector extends StatelessWidget {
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
    return _OptionBlock(
      title: 'SIZE',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: sizes.map((size) {
          return ChoiceChip(
            label: Text(size),
            selected: selectedSize == size,
            onSelected: (_) => onChanged(size),
          );
        }).toList(),
      ),
    );
  }
}

class ProductColorSelector extends StatelessWidget {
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
    return _OptionBlock(
      title: 'COLOR',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: colors.map((name) {
          final selected = selectedColor == name;

          return InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () => onChanged(name),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  width: selected ? 2 : 1,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _swatch(name),
                      border: Border.all(color: Colors.black12),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(name),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _swatch(String value) {
    switch (value.toLowerCase()) {
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      case 'gray':
      case 'grey':
        return Colors.grey;
      case 'navy':
        return const Color(0xFF1D2A44);
      case 'brown':
        return Colors.brown;
      default:
        return Colors.blueGrey;
    }
  }
}

class _OptionBlock extends StatelessWidget {
  final String title;
  final Widget child;

  const _OptionBlock({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
