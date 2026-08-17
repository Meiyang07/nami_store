import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/product.dart';
import '../../../providers/admin_provider.dart';
import 'admin_product_dialog.dart';

class AdminProductsSection
    extends StatefulWidget {
  final AdminProvider provider;

  const AdminProductsSection({
    super.key,
    required this.provider,
  });

  @override
  State<AdminProductsSection>
      createState() =>
          _AdminProductsSectionState();
}

class _AdminProductsSectionState
    extends State<AdminProductsSection> {
  final _searchController =
      TextEditingController();

  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products =
        widget.provider.products.where(
      (product) {
        if (_search.isEmpty) {
          return true;
        }

        final query =
            _search.toLowerCase();

        return product.title
                .toLowerCase()
                .contains(
                  query,
                ) ||
            product.category
                .toLowerCase()
                .contains(
                  query,
                ) ||
            (product.brand ?? '')
                .toLowerCase()
                .contains(
                  query,
                );
      },
    ).toList();

    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(
        28,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Products',
                      style:
                          AppTextStyles
                              .displayMedium(),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      '${widget.provider.productCount} products',
                    ),
                  ],
                ),
              ),

              FilledButton.icon(
                onPressed:
                    widget.provider
                            .isMutating
                        ? null
                        : _addProduct,
                icon: const Icon(
                  Icons.add,
                ),
                label:
                    const Text(
                  'ADD PRODUCT',
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 24,
          ),

          TextField(
            controller:
                _searchController,
            onChanged: (value) {
              setState(() {
                _search =
                    value.trim();
              });
            },
            decoration:
                const InputDecoration(
              hintText:
                  'Search products...',
              prefixIcon: Icon(
                Icons.search,
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(
              12,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFFFF8E8,
              ),
              borderRadius:
                  BorderRadius.circular(
                8,
              ),
            ),
            child: const Text(
              'Demo admin mutations are '
              'simulated by DummyJSON and '
              'are not permanent on its server.',
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          ...products.map(
            (product) {
              return Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 12,
                ),
                child:
                    _ProductAdminCard(
                  product:
                      product,
                  onEdit: () {
                    _editProduct(
                      product,
                    );
                  },
                  onDelete: () {
                    _deleteProduct(
                      product,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _addProduct() async {
    final input =
        await showDialog<
            AdminProductInput>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AdminProductDialog(
          categories:
              widget.provider
                  .availableCategories,
        );
      },
    );

    if (input == null ||
        !mounted) {
      return;
    }

    final success =
        await widget.provider
            .addProduct(
      title:
          input.title,
      description:
          input.description,
      category:
          input.category,
      priceNpr:
          input.priceNpr,
      stock:
          input.stock,
      discountPercentage:
          input.discountPercentage,
      imageUrl:
          input.imageUrl,
    );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'Product added.'
          : widget.provider
                  .errorMessage ??
              'Could not add product.',
    );
  }

  Future<void> _editProduct(
    Product product,
  ) async {
    final input =
        await showDialog<
            AdminProductInput>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AdminProductDialog(
          product:
              product,
          categories:
              widget.provider
                  .availableCategories,
        );
      },
    );

    if (input == null ||
        !mounted) {
      return;
    }

    final success =
        await widget.provider
            .updateProduct(
      product:
          product,
      title:
          input.title,
      description:
          input.description,
      category:
          input.category,
      priceNpr:
          input.priceNpr,
      stock:
          input.stock,
      discountPercentage:
          input.discountPercentage,
      imageUrl:
          input.imageUrl,
    );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'Product updated.'
          : widget.provider
                  .errorMessage ??
              'Could not update product.',
    );
  }

  Future<void> _deleteProduct(
    Product product,
  ) async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          title:
              const Text(
            'Delete product?',
          ),
          content: Text(
            'Delete "${product.title}" '
            'from the admin view?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  false,
                );
              },
              child:
                  const Text(
                'Cancel',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  true,
                );
              },
              child:
                  const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    final success =
        await widget.provider
            .deleteProduct(
      product.id,
    );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'Product removed.'
          : widget.provider
                  .errorMessage ??
              'Delete failed.',
    );
  }

  void _message(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
              Text(message),
        ),
      );
  }
}

class _ProductAdminCard
    extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductAdminCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(
        14,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color:
              product.stock <= 10
                  ? AppColors.warning
                  : AppColors
                      .gray200,
        ),
        borderRadius:
            BorderRadius.circular(
          12,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              8,
            ),
            child: SizedBox(
              width: 72,
              height: 72,
              child:
                  CachedNetworkImage(
                imageUrl:
                    product.thumbnail,
                fit:
                    BoxFit.cover,
                errorWidget: (
                  context,
                  url,
                  error,
                ) {
                  return Container(
                    color:
                        AppColors
                            .gray100,
                    child:
                        const Icon(
                      Icons
                          .image_outlined,
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style:
                      AppTextStyles
                          .title(),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  product.category,
                  style:
                      AppTextStyles
                          .bodySmall(),
                ),

                const SizedBox(
                  height: 6,
                ),

                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text(
                      AppConstants
                          .formatNpr(
                        AppConstants
                            .usdToNprAmount(
                          product.price,
                        ),
                      ),
                    ),

                    Text(
                      'Stock: '
                      '${product.stock}',
                      style: TextStyle(
                        color: product
                                    .stock <=
                                10
                            ? AppColors
                                .warning
                            : null,
                        fontWeight:
                            FontWeight
                                .w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            tooltip:
                'Edit product',
            onPressed:
                onEdit,
            icon: const Icon(
              Icons.edit_outlined,
            ),
          ),

          IconButton(
            tooltip:
                'Delete product',
            onPressed:
                onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color:
                  AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}