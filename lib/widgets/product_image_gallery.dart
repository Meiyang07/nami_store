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
  State<ProductImageGallery> createState() =>
      _ProductImageGalleryState();
}

class _ProductImageGalleryState
    extends State<ProductImageGallery> {
  late final PageController _pageController;

  int _selectedIndex = 0;

  List<String> get _images {
    final uniqueImages = <String>{};

    if (widget.product.thumbnail.trim().isNotEmpty) {
      uniqueImages.add(
        widget.product.thumbnail,
      );
    }

    for (final image in widget.product.images) {
      if (image.trim().isNotEmpty) {
        uniqueImages.add(image);
      }
    }

    return uniqueImages.toList();
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;

    if (images.isEmpty) {
      return AspectRatio(
        aspectRatio: 1,
        child: _fallback(),
      );
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(
                16,
              ),
            ),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: images.length,
                  onPageChanged: (index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  itemBuilder: (
                    context,
                    index,
                  ) {
                    return CachedNetworkImage(
                      imageUrl: images[index],
                      fit: BoxFit.contain,
                      placeholder: (
                        context,
                        url,
                      ) {
                        return const Center(
                          child:
                              CircularProgressIndicator(),
                        );
                      },
                      errorWidget: (
                        context,
                        url,
                        error,
                      ) {
                        return _fallback();
                      },
                    );
                  },
                ),

                if (images.length > 1)
                  Positioned(
                    right: 14,
                    bottom: 14,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black
                            .withValues(
                          alpha: 0.72,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: Text(
                        '${_selectedIndex + 1}/${images.length}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        if (images.length > 1) ...[
          const SizedBox(height: 14),

          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (
                context,
                index,
              ) {
                return const SizedBox(
                  width: 10,
                );
              },
              itemBuilder: (
                context,
                index,
              ) {
                final selected =
                    index == _selectedIndex;

                return InkWell(
                  borderRadius:
                      BorderRadius.circular(
                    10,
                  ),
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(
                        milliseconds: 250,
                      ),
                      curve: Curves.easeOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 160,
                    ),
                    width: 76,
                    padding:
                        const EdgeInsets.all(
                      3,
                    ),
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                      border: Border.all(
                        color: selected
                            ? AppColors.black
                            : AppColors.gray200,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                        7,
                      ),
                      child:
                          CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.cover,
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
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.gray100,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.gray400,
        size: 60,
      ),
    );
  }
}