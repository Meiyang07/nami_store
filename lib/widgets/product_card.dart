import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_text_styles.dart';
import '../config/routes.dart';
import '../models/product.dart';

class ProductCard
    extends StatefulWidget {
  final Product product;

  final bool isWishlisted;

  final VoidCallback?
      onWishlistPressed;

  final VoidCallback?
      onAddToCart;

  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isWishlisted = false,
    this.onWishlistPressed,
    this.onAddToCart,
    this.onTap,
  });

  @override
  State<ProductCard>
      createState() =>
          _ProductCardState();
}

class _ProductCardState
    extends State<ProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    final originalPrice =
        AppConstants.usdToNprAmount(
      widget.product.price,
    );

    final discountedPrice =
        AppConstants.usdToNprAmount(
      widget.product.discountedPrice,
    );

    final hasDiscount =
        widget.product
                .discountPercentage >
            0;

    return Semantics(
      button: true,
      label:
          '${widget.product.title}, '
          '${AppConstants.formatNpr(discountedPrice)}',
      child: MouseRegion(
        cursor:
            SystemMouseCursors.click,
        onEnter: (_) {
          setState(() {
            _hovered = true;
          });
        },
        onExit: (_) {
          setState(() {
            _hovered = false;
          });
        },
        child: AnimatedScale(
          duration:
              const Duration(
            milliseconds: 180,
          ),
          scale:
              _hovered ? 1.015 : 1,
          child: AnimatedContainer(
            duration:
                const Duration(
              milliseconds: 180,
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
                    ? AppColors
                        .darkDivider
                    : AppColors.gray200,
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: Colors.black
                            .withValues(
                          alpha: 0.08,
                        ),
                        blurRadius: 18,
                        offset:
                            const Offset(
                          0,
                          8,
                        ),
                      ),
                    ]
                  : [],
            ),
            clipBehavior:
                Clip.antiAlias,
            child: Material(
              color:
                  Colors.transparent,
              child: InkWell(
                onTap:
                    widget.onTap ??
                        () {
                          Navigator.of(
                            context,
                          ).pushNamed(
                            AppRoutes
                                .productDetails(
                              widget
                                  .product.id,
                            ),
                          );
                        },
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Expanded(
                      child:
                          _buildImage(
                        context,
                        hasDiscount,
                      ),
                    ),

                    Padding(
                      padding:
                          const EdgeInsets
                              .fromLTRB(
                        14,
                        14,
                        14,
                        5,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          if (widget
                                  .product
                                  .brand
                                  ?.trim()
                                  .isNotEmpty ==
                              true) ...[
                            Text(
                              widget
                                  .product
                                  .brand!
                                  .toUpperCase(),
                              maxLines: 1,
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  AppTextStyles
                                      .label(),
                            ),

                            const SizedBox(
                              height: 5,
                            ),
                          ],

                          Text(
                            widget
                                .product
                                .title,
                            maxLines: 2,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                AppTextStyles
                                    .title(
                              color: darkMode
                                  ? AppColors
                                      .white
                                  : AppColors
                                      .black,
                            ).copyWith(
                              fontSize:
                                  15,
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 15,
                                color:
                                    AppColors
                                        .warning,
                              ),

                              const SizedBox(
                                width: 4,
                              ),

                              Text(
                                widget
                                    .product
                                    .rating
                                    .toStringAsFixed(
                                  1,
                                ),
                                style:
                                    AppTextStyles
                                        .bodySmall(),
                              ),

                              const Spacer(),

                              if (!widget
                                  .product
                                  .isInStock)
                                Text(
                                  'OUT OF STOCK',
                                  style:
                                      AppTextStyles
                                          .label(
                                    color:
                                        AppColors
                                            .error,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Wrap(
                            crossAxisAlignment:
                                WrapCrossAlignment
                                    .center,
                            spacing: 7,
                            runSpacing: 3,
                            children: [
                              Text(
                                AppConstants
                                    .formatNpr(
                                  discountedPrice,
                                ),
                                style:
                                    AppTextStyles
                                        .price(
                                  color: darkMode
                                      ? AppColors
                                          .white
                                      : AppColors
                                          .black,
                                ),
                              ),

                              if (hasDiscount)
                                Text(
                                  AppConstants
                                      .formatNpr(
                                    originalPrice,
                                  ),
                                  style:
                                      AppTextStyles
                                          .bodySmall()
                                          .copyWith(
                                    decoration:
                                        TextDecoration
                                            .lineThrough,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          SizedBox(
                            width:
                                double.infinity,
                            height: 38,
                            child:
                                OutlinedButton.icon(
                              onPressed: widget
                                      .product
                                      .isInStock
                                  ? widget
                                      .onAddToCart
                                  : null,
                              icon:
                                  const Icon(
                                Icons
                                    .add_shopping_cart,
                                size: 16,
                              ),
                              label:
                                  const Text(
                                'Quick Add',
                              ),
                              style:
                                  OutlinedButton
                                      .styleFrom(
                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  horizontal:
                                      8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(
    BuildContext context,
    bool hasDiscount,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: AppColors.gray100,
          child: widget
                  .product
                  .thumbnail
                  .trim()
                  .isEmpty
              ? _imageFallback()
              : CachedNetworkImage(
                  imageUrl: widget
                      .product
                      .thumbnail,
                  fit: BoxFit.cover,
                  placeholder: (
                    context,
                    url,
                  ) {
                    return Container(
                      color:
                          AppColors
                              .gray100,
                      alignment:
                          Alignment
                              .center,
                      child:
                          const SizedBox(
                        width: 24,
                        height: 24,
                        child:
                            CircularProgressIndicator(
                          strokeWidth:
                              2,
                        ),
                      ),
                    );
                  },
                  errorWidget: (
                    context,
                    url,
                    error,
                  ) {
                    return _imageFallback();
                  },
                ),
        ),

        if (hasDiscount)
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration:
                  BoxDecoration(
                color:
                    AppColors.black,
                borderRadius:
                    BorderRadius.circular(
                  5,
                ),
              ),
              child: Text(
                '-${widget.product.discountPercentage.round()}%',
                style:
                    const TextStyle(
                  color:
                      AppColors.white,
                  fontSize: 11,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
          ),

        Positioned(
          right: 9,
          top: 9,
          child: Material(
            color: AppColors.white
                .withValues(
              alpha: 0.94,
            ),
            shape:
                const CircleBorder(),
            child: IconButton(
              tooltip: widget
                      .isWishlisted
                  ? 'Remove from wishlist'
                  : 'Add to wishlist',
              onPressed: widget
                  .onWishlistPressed,
              icon: AnimatedSwitcher(
                duration:
                    const Duration(
                  milliseconds: 180,
                ),
                child: Icon(
                  widget.isWishlisted
                      ? Icons.favorite
                      : Icons
                          .favorite_border,
                  key: ValueKey(
                    widget.isWishlisted,
                  ),
                  color: widget
                          .isWishlisted
                      ? AppColors.error
                      : AppColors.black,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageFallback() {
    return const Center(
      child: Icon(
        Icons
            .image_not_supported_outlined,
        color: AppColors.gray400,
        size: 42,
      ),
    );
  }
}