import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/api_service.dart';
import '../../services/product_service.dart';
import '../../services/storage_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/footer.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_layout.dart';
import 'widgets/product_delivery_info.dart';
import 'widgets/product_image_gallery.dart';
import 'widgets/product_option_selector.dart';
import 'widgets/product_reviews.dart';
import 'widgets/quantity_selector.dart';

class ProductDetailsScreen
    extends StatefulWidget {
  final int productId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailsScreen>
      createState() =>
          _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  Product? _product;

  List<Product> _relatedProducts = [];

  List<Product>
      _recommendedProducts = [];

  List<Product>
      _recentlyViewedProducts = [];

  bool _isLoading = true;

  String? _errorMessage;

  int _quantity = 1;

  String? _selectedSize;

  String? _selectedColor;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) {
        _loadProduct();
      },
    );
  }

  @override
  void didUpdateWidget(
    covariant ProductDetailsScreen
        oldWidget,
  ) {
    super.didUpdateWidget(
      oldWidget,
    );

    if (oldWidget.productId !=
        widget.productId) {
      _loadProduct();
    }
  }

  // ===========================================================================
  // LOAD PRODUCT
  // ===========================================================================

  Future<void> _loadProduct() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = true;

      _errorMessage = null;

      _product = null;

      _quantity = 1;

      _selectedSize = null;

      _selectedColor = null;
    });

    try {
      final productService =
          context.read<ProductService>();

      final storageService =
          context.read<StorageService>();

      // Load main product
      final product =
          await productService
              .getProductById(
        widget.productId,
      );

      // Load related + recommendation source
      final pages =
          await Future.wait<ProductPage>([
        productService
            .getProductsByCategory(
          product.category,
          limit: 12,
        ),

        productService.getProducts(
          limit: 30,
        ),
      ]);

      // Load Recently Viewed
      List<Product> previousViewed = [];

      try {
        previousViewed =
            await storageService
                .loadRecentlyViewed();
      } catch (_) {
        previousViewed = [];
      }

      // Related products
      final related =
          pages[0]
              .products
              .where(
                (item) =>
                    item.id !=
                    product.id,
              )
              .take(4)
              .toList();

      final excludedIds = <int>{
        product.id,
        ...related.map(
          (item) => item.id,
        ),
      };

      // Recommended products
      final recommended =
          pages[1]
              .products
              .where(
                (item) =>
                    !excludedIds
                        .contains(
                  item.id,
                ),
              )
              .toList();

      recommended.sort(
        (a, b) =>
            b.rating.compareTo(
          a.rating,
        ),
      );

      // Recently viewed before current product
      final recentForDisplay =
          previousViewed
              .where(
                (item) =>
                    item.id !=
                    product.id,
              )
              .take(4)
              .toList();

      // Add current product to recent history
      final updatedRecent = [
        product,
        ...previousViewed.where(
          (item) =>
              item.id !=
              product.id,
        ),
      ].take(8).toList();

      try {
        await storageService
            .saveRecentlyViewed(
          updatedRecent,
        );
      } catch (_) {
        // Recently viewed should never
        // stop product page from loading.
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _product = product;

        _relatedProducts =
            related;

        _recommendedProducts =
            recommended
                .take(4)
                .toList();

        _recentlyViewedProducts =
            recentForDisplay;

        // Default clothing options
        _selectedSize =
            _supportsSize(
          product,
        )
                ? 'M'
                : null;

        _selectedColor =
            _supportsColor(
          product,
        )
                ? 'Black'
                : null;

        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage =
            error.message;

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage =
            'Could not load product: '
            '$error';

        _isLoading = false;
      });
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final cart =
        context.watch<CartProvider>();

    final wishlist =
        context.watch<WishlistProvider>();

    final auth =
        context.watch<AuthProvider>();

    final mobile =
        Responsive.isMobile(
      context,
    );

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 1,
              cartCount:
                  cart.itemCount,
              wishlistCount:
                  wishlist.count,
              onTap: (index) {
                _handleMobileNavigation(
                  index,
                  auth.isAuthenticated,
                );
              },
            )
          : null,
      body: Column(
        children: [
          NamiNavbar(
            cartCount:
                cart.itemCount,
            wishlistCount:
                wishlist.count,
            isAuthenticated:
                auth.isAuthenticated,
            currentRoute:
                ModalRoute.of(context)
                    ?.settings
                    .name,
          ),

          Expanded(
            child:
                SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 34,
                      ),
                      child:
                          _buildBody(),
                    ),
                  ),

                  const SizedBox(
                    height: 40,
                  ),

                  const NamiFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MAIN BODY
  // ===========================================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const SizedBox(
        height: 500,
        child:
            NamiLoadingIndicator(
          message:
              'Loading product...',
        ),
      );
    }

    if (_errorMessage != null) {
      return NamiErrorState(
        title:
            'Product unavailable',
        message:
            _errorMessage!,
        onRetry:
            _loadProduct,
      );
    }

    final product =
        _product;

    if (product == null) {
      return const NamiEmptyState(
        icon:
            Icons.inventory_2_outlined,
        title:
            'Product not found',
        message:
            'This product is '
            'not available.',
      );
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _breadcrumbs(
          product,
        ),

        const SizedBox(
          height: 28,
        ),

        // Desktop
        if (Responsive.isDesktop(
          context,
        ))
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child:
                    ProductImageGallery(
                  product:
                      product,
                ),
              ),

              const SizedBox(
                width: 48,
              ),

              Expanded(
                flex: 9,
                child:
                    _productInformation(
                  product,
                ),
              ),
            ],
          )

        // Tablet / Mobile
        else
          Column(
            children: [
              ProductImageGallery(
                product:
                    product,
              ),

              const SizedBox(
                height: 32,
              ),

              _productInformation(
                product,
              ),
            ],
          ),

        // Reviews
        if (product.reviews
            .isNotEmpty) ...[
          const SizedBox(
            height: 72,
          ),

          ProductReviews(
            product:
                product,
          ),
        ],

        // Related
        if (_relatedProducts
            .isNotEmpty) ...[
          const SizedBox(
            height: 72,
          ),

          _productCollection(
            title:
                'Related Products',
            subtitle:
                'More from '
                '${_categoryLabel(product.category)}.',
            products:
                _relatedProducts,
          ),
        ],

        // Recommended
        if (_recommendedProducts
            .isNotEmpty) ...[
          const SizedBox(
            height: 72,
          ),

          _productCollection(
            title:
                'Recommended For You',
            subtitle:
                'Highly rated products '
                'you may also like.',
            products:
                _recommendedProducts,
          ),
        ],

        // Recently viewed
        if (_recentlyViewedProducts
            .isNotEmpty) ...[
          const SizedBox(
            height: 72,
          ),

          _productCollection(
            title:
                'Recently Viewed',
            subtitle:
                'Products you viewed '
                'recently.',
            products:
                _recentlyViewedProducts,
          ),
        ],
      ],
    );
  }

  // ===========================================================================
  // BREADCRUMBS
  // ===========================================================================

  Widget _breadcrumbs(
    Product product,
  ) {
    return Wrap(
      crossAxisAlignment:
          WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        _breadcrumbLink(
          'Home',
          () {
            Navigator.of(context)
                .pushNamed(
              AppRoutes.home,
            );
          },
        ),

        _separator(),

        _breadcrumbLink(
          'Shop',
          () {
            Navigator.of(context)
                .pushNamed(
              AppRoutes.shop,
            );
          },
        ),

        _separator(),

        _breadcrumbLink(
          _categoryLabel(
            product.category,
          ),
          () {
            Navigator.of(context)
                .pushNamed(
              AppRoutes.category(
                product.category,
              ),
            );
          },
        ),

        _separator(),

        Text(
          product.title,
          style:
              AppTextStyles.bodySmall(
            color:
                _primaryColor(),
          ),
        ),
      ],
    );
  }

  Widget _breadcrumbLink(
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style:
            AppTextStyles.bodySmall(
          color:
              AppColors.gray500,
        ),
      ),
    );
  }

  Widget _separator() {
    return const Icon(
      Icons.chevron_right,
      size: 14,
      color:
          AppColors.gray400,
    );
  }

  // ===========================================================================
  // PRODUCT INFORMATION
  // ===========================================================================

  Widget _productInformation(
    Product product,
  ) {
    final wishlist =
        context.watch<WishlistProvider>();

    final isWishlisted =
        wishlist.isWishlisted(
      product.id,
    );

    final originalPrice =
        AppConstants.usdToNprAmount(
      product.price,
    );

    final salePrice =
        AppConstants.usdToNprAmount(
      product.discountedPrice,
    );

    final discount =
        product.discountPercentage;

    final supportsSize =
        _supportsSize(
      product,
    );

    final supportsColor =
        _supportsColor(
      product,
    );

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        // Brand
        if (product.brand
                ?.trim()
                .isNotEmpty ==
            true) ...[
          Text(
            product.brand!
                .toUpperCase(),
            style:
                AppTextStyles.label(),
          ),

          const SizedBox(
            height: 10,
          ),
        ],

        // Title
        Text(
          product.title,
          style:
              AppTextStyles
                  .displayMedium(
            color:
                _primaryColor(),
          ).copyWith(
            fontSize:
                Responsive.isMobile(
              context,
            )
                    ? 34
                    : 44,
          ),
        ),

        const SizedBox(
          height: 15,
        ),

        // Rating + stock
        Wrap(
          crossAxisAlignment:
              WrapCrossAlignment.center,
          spacing: 7,
          runSpacing: 8,
          children: [
            const Icon(
              Icons.star,
              color:
                  AppColors.warning,
              size: 19,
            ),

            Text(
              product.rating
                  .toStringAsFixed(
                1,
              ),
              style:
                  AppTextStyles
                      .bodyMedium(
                color:
                    _primaryColor(),
              ).copyWith(
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            Text(
              '(${product.reviewCount} reviews)',
              style:
                  AppTextStyles
                      .bodySmall(),
            ),

            const Text(
              '•',
              style: TextStyle(
                color:
                    AppColors.gray400,
              ),
            ),

            Text(
              product.isInStock
                  ? '${product.stock} in stock'
                  : 'Out of stock',
              style:
                  AppTextStyles
                      .bodySmall(
                color:
                    product.isInStock
                        ? AppColors.success
                        : AppColors.error,
              ).copyWith(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(
          height: 24,
        ),

        // Price
        Wrap(
          crossAxisAlignment:
              WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              AppConstants.formatNpr(
                salePrice,
              ),
              style:
                  AppTextStyles
                      .headingLarge(
                color:
                    _primaryColor(),
              ),
            ),

            if (discount > 0)
              Text(
                AppConstants.formatNpr(
                  originalPrice,
                ),
                style:
                    AppTextStyles
                        .bodyLarge(
                  color:
                      AppColors.gray500,
                ).copyWith(
                  decoration:
                      TextDecoration
                          .lineThrough,
                ),
              ),

            if (discount > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFFFEEEE,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    6,
                  ),
                ),
                child: Text(
                  '${discount.round()}% OFF',
                  style:
                      AppTextStyles
                          .label(
                    color:
                        AppColors.error,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(
          height: 26,
        ),

        // Description
        Text(
          product.description,
          style:
              AppTextStyles
                  .bodyLarge(
            color:
                _secondaryColor(),
          ),
        ),

        const SizedBox(
          height: 26,
        ),

        // Information chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _infoChip(
              'Category',
              _categoryLabel(
                product.category,
              ),
            ),

            if (product
                    .availabilityStatus
                    ?.trim()
                    .isNotEmpty ==
                true)
              _infoChip(
                'Availability',
                product
                    .availabilityStatus!,
              ),

            if (product.sku
                    ?.trim()
                    .isNotEmpty ==
                true)
              _infoChip(
                'SKU',
                product.sku!,
              ),
          ],
        ),

        // Size
        if (supportsSize) ...[
          const SizedBox(
            height: 30,
          ),

          ProductSizeSelector(
            sizes:
                AppConstants
                    .clothingSizes,
            selectedSize:
                _selectedSize,
            onChanged: (value) {
              setState(() {
                _selectedSize =
                    value;
              });
            },
          ),
        ],

        // Color
        if (supportsColor) ...[
          const SizedBox(
            height: 28,
          ),

          ProductColorSelector(
            colors:
                AppConstants
                    .clothingColors,
            selectedColor:
                _selectedColor,
            onChanged: (value) {
              setState(() {
                _selectedColor =
                    value;
              });
            },
          ),
        ],

        // Quantity
        const SizedBox(
          height: 28,
        ),

        Text(
          'QUANTITY',
          style:
              AppTextStyles.label(),
        ),

        const SizedBox(
          height: 12,
        ),

        QuantitySelector(
          quantity:
              _quantity,
          maxQuantity:
              product.stock <= 0
                  ? 1
                  : product.stock,
          onChanged: (value) {
            setState(() {
              _quantity =
                  value;
            });
          },
        ),

        const SizedBox(
          height: 30,
        ),

        // Buttons
        LayoutBuilder(
          builder: (
            context,
            constraints,
          ) {
            if (constraints.maxWidth <
                520) {
              return Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  _addToCartButton(
                    product,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  _buyNowButton(
                    product,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  _wishlistButton(
                    product,
                    isWishlisted,
                  ),
                ],
              );
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child:
                          _addToCartButton(
                        product,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child:
                          _buyNowButton(
                        product,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 10,
                ),

                SizedBox(
                  width:
                      double.infinity,
                  child:
                      _wishlistButton(
                    product,
                    isWishlisted,
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(
          height: 30,
        ),

        ProductDeliveryInfo(
          product:
              product,
        ),
      ],
    );
  }

  // ===========================================================================
  // ADD TO CART BUTTON
  // ===========================================================================

  Widget _addToCartButton(
    Product product,
  ) {
    return FilledButton.icon(
      onPressed:
          product.isInStock
              ? () {
                  _addToCart(
                    product,
                  );
                }
              : null,
      icon: const Icon(
        Icons.add_shopping_cart,
      ),
      label:
          const Text(
        'ADD TO CART',
      ),
    );
  }

  // ===========================================================================
  // BUY NOW BUTTON
  // ===========================================================================

  Widget _buyNowButton(
    Product product,
  ) {
    return OutlinedButton.icon(
      onPressed:
          product.isInStock
              ? () {
                  _buyNow(
                    product,
                  );
                }
              : null,
      icon: const Icon(
        Icons.bolt_outlined,
      ),
      label:
          const Text(
        'BUY NOW',
      ),
    );
  }

  // ===========================================================================
  // WISHLIST BUTTON
  // ===========================================================================

  Widget _wishlistButton(
    Product product,
    bool isWishlisted,
  ) {
    return TextButton.icon(
      onPressed: () {
        _toggleWishlist(
          product,
        );
      },
      icon: Icon(
        isWishlisted
            ? Icons.favorite
            : Icons.favorite_border,
        color:
            isWishlisted
                ? AppColors.error
                : null,
      ),
      label: Text(
        isWishlisted
            ? 'REMOVE FROM WISHLIST'
            : 'ADD TO WISHLIST',
      ),
    );
  }

  // ===========================================================================
  // INFO CHIP
  // ===========================================================================

  Widget _infoChip(
    String label,
    String value,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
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
          8,
        ),
      ),
      child: Text(
        '$label: $value',
        style:
            AppTextStyles.bodySmall(
          color:
              _secondaryColor(),
        ),
      ),
    );
  }

  // ===========================================================================
  // PRODUCT COLLECTION
  // ===========================================================================

  Widget _productCollection({
    required String title,
    required String subtitle,
    required List<Product> products,
  }) {
    final wishlist =
        context.watch<WishlistProvider>();

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              AppTextStyles
                  .headingLarge(
            color:
                _primaryColor(),
          ),
        ),

        const SizedBox(
          height: 7,
        ),

        Text(
          subtitle,
          style:
              AppTextStyles
                  .bodyMedium(
            color:
                _secondaryColor(),
          ),
        ),

        const SizedBox(
          height: 24,
        ),

        ResponsiveGrid(
          itemCount:
              products.length,
          itemBuilder: (
            context,
            index,
          ) {
            final product =
                products[index];

            return ProductCard(
              product:
                  product,

              isWishlisted:
                  wishlist.isWishlisted(
                product.id,
              ),

              onTap: () {
                Navigator.of(context)
                    .pushNamed(
                  AppRoutes.productDetails(
                    product.id,
                  ),
                );
              },

              onWishlistPressed:
                  () {
                _toggleWishlist(
                  product,
                );
              },

              onAddToCart:
                  () {
                _quickAdd(
                  product,
                );
              },
            );
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // ADD TO CART
  // ===========================================================================

  Future<void> _addToCart(
    Product product,
  ) async {
    if (!product.isInStock) {
      _message(
        'This product is '
        'currently out of stock.',
      );

      return;
    }

    await context
        .read<CartProvider>()
        .addToCart(
          product,
          quantity:
              _quantity,
          selectedSize:
              _selectedSize,
          selectedColor:
              _selectedColor,
        );

    if (!mounted) {
      return;
    }

    _message(
      '${product.title} '
      'added to cart.',
    );
  }

  // ===========================================================================
  // CONNECT PRODUCT BUY NOW -> CHECKOUT
  // ===========================================================================

  Future<void> _buyNow(
    Product product,
  ) async {
    if (!product.isInStock) {
      _message(
        'This product is '
        'currently out of stock.',
      );

      return;
    }

    // Add currently selected product configuration
    // to the cart first.
    await context
        .read<CartProvider>()
        .addToCart(
          product,
          quantity:
              _quantity,
          selectedSize:
              _selectedSize,
          selectedColor:
              _selectedColor,
        );

    if (!mounted) {
      return;
    }

    // Then immediately enter Checkout.
    Navigator.of(context)
        .pushNamed(
      AppRoutes.checkout,
    );
  }

  // ===========================================================================
  // QUICK ADD
  // ===========================================================================

  Future<void> _quickAdd(
    Product product,
  ) async {
    if (!product.isInStock) {
      _message(
        'This product is '
        'currently out of stock.',
      );

      return;
    }

    await context
        .read<CartProvider>()
        .addToCart(
          product,
        );

    if (!mounted) {
      return;
    }

    _message(
      '${product.title} '
      'added to cart.',
    );
  }

  // ===========================================================================
  // WISHLIST
  // ===========================================================================

  Future<void> _toggleWishlist(
    Product product,
  ) async {
    final added =
        await context
            .read<WishlistProvider>()
            .toggleWishlist(
              product,
            );

    if (!mounted) {
      return;
    }

    _message(
      added
          ? 'Added to wishlist'
          : 'Removed from wishlist',
    );
  }

  // ===========================================================================
  // SIZE SUPPORT
  // ===========================================================================

  bool _supportsSize(
    Product product,
  ) {
    final category =
        product.category
            .toLowerCase();

    return category.contains(
          'shirt',
        ) ||
        category.contains(
          'top',
        ) ||
        category.contains(
          'dress',
        ) ||
        category.contains(
          'shoe',
        );
  }

  // ===========================================================================
  // COLOR SUPPORT
  // ===========================================================================

  bool _supportsColor(
    Product product,
  ) {
    final category =
        product.category
            .toLowerCase();

    return _supportsSize(
          product,
        ) ||
        category.contains(
          'bag',
        ) ||
        category.contains(
          'sunglasses',
        );
  }

  // ===========================================================================
  // CATEGORY LABEL
  // ===========================================================================

  String _categoryLabel(
    String value,
  ) {
    return value
        .split('-')
        .where(
          (word) =>
              word.isNotEmpty,
        )
        .map(
          (word) =>
              '${word[0].toUpperCase()}'
              '${word.substring(1)}',
        )
        .join(' ');
  }

  // ===========================================================================
  // MOBILE NAVIGATION
  // ===========================================================================

  void _handleMobileNavigation(
    int index,
    bool authenticated,
  ) {
    switch (index) {
      case 0:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.home,
        );
        break;

      case 1:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.shop,
        );
        break;

      case 2:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.wishlist,
        );
        break;

      case 3:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.cart,
        );
        break;

      case 4:
        Navigator.of(context)
            .pushNamed(
          authenticated
              ? AppRoutes.profile
              : AppRoutes.login,
        );
        break;
    }
  }

  // ===========================================================================
  // COLORS
  // ===========================================================================

  Color _primaryColor() {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }

  Color _secondaryColor() {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors
            .darkTextSecondary
        : AppColors.gray600;
  }

  // ===========================================================================
  // MESSAGE
  // ===========================================================================

  void _message(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
          ),
        ),
      );
  }
}