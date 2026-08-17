import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/product.dart';

class ProductImageGallery extends StatefulWidget {
  final Product product;

  const ProductImageGallery({
    super.key,
    required this.product,
  });

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  int _selected = 0;

  List<String> get _images {
    final values = <String>[
      widget.product.thumbnail,
      ...widget.product.images,
    ].where((value) => value.trim().isNotEmpty).toSet().toList();

    return values.isEmpty ? [widget.product.thumbnail] : values;
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final selected = _selected.clamp(0, images.length - 1).toInt();

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.95,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              color: AppColors.gray100,
              child: CachedNetworkImage(
                imageUrl: images[selected],
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const Center(
                  child: Icon(Icons.image_not_supported_outlined, size: 42),
                ),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final active = index == selected;

                return InkWell(
                  onTap: () => setState(() => _selected = index),
                  child: Container(
                    width: 70,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: active ? 2 : 1,
                        color: active
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) =>
                            const Icon(Icons.image_outlined),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
