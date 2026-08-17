import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_layout.dart';

class ShopScreen extends StatefulWidget {
  final String title;
  final String? initialCategory;
  final List<String>? initialCategoryGroup;
  final ProductSortOption? initialSort;

  const ShopScreen({
    super.key,
    this.title = 'Shop',
    this.initialCategory,
    this.initialCategoryGroup,
    this.initialSort,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().prepareShop(
            initialCategory: widget.initialCategory,
            initialCategoryGroup: widget.initialCategoryGroup,
            initialSort: widget.initialSort,
          );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final auth = context.watch<AuthProvider>();
    final mobile = Responsive.isMobile(context);

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 1,
              cartCount: cart.itemCount,
              wishlistCount: wishlist.count,
              onTap: (index) => _mobileNav(
                index,
                auth.isAuthenticated,
              ),
            )
          : null,
      body: Column(
        children: [
          NamiNavbar(
            cartCount: cart.itemCount,
            wishlistCount: wishlist.count,
            isAuthenticated: auth.isAuthenticated,
            currentRoute: AppRoutes.shop,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 38),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${provider.totalMatchingProducts} products',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          _search(provider),
                          const SizedBox(height: 18),
                          _toolbar(provider),
                          const SizedBox(height: 18),
                          if (MediaQuery.sizeOf(context).width >= 950)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 250,
                                  child: _filters(provider),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: _products(
                                    provider,
                                    cart,
                                    wishlist,
                                  ),
                                ),
                              ],
                            )
                          else
                            _products(
                              provider,
                              cart,
                              wishlist,
                            ),
                        ],
                      ),
                    ),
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

  Widget _search(ProductProvider provider) {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty ||
                provider.searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  provider.clearSearch();
                  setState(() {});
                },
                icon: const Icon(Icons.close),
              )
            : null,
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: provider.search,
    );
  }

  Widget _toolbar(ProductProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '${provider.totalMatchingProducts} results',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        if (MediaQuery.sizeOf(context).width < 950)
          OutlinedButton.icon(
            onPressed: () => _showFilters(provider),
            icon: const Icon(Icons.tune),
            label: const Text('FILTER'),
          ),
        const SizedBox(width: 10),
        SizedBox(
          width: 210,
          child: DropdownButtonFormField<ProductSortOption>(
            initialValue: provider.sortOption,
            decoration: const InputDecoration(
              labelText: 'Sort',
            ),
            items: ProductSortOption.values
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text(option.label),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                provider.setSortOption(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _filters(ProductProvider provider) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: provider.selectedCategory ?? '',
            decoration: const InputDecoration(
              labelText: 'Category',
            ),
            items: [
              const DropdownMenuItem<String>(
                value: '',
                child: Text('All Categories'),
              ),
              ...provider.categories.map(
                (category) => DropdownMenuItem<String>(
                  value: category.slug,
                  child: Text(category.name),
                ),
              ),
            ],
            onChanged: (value) {
              provider.selectCategory(
                value == null || value.isEmpty ? null : value,
              );
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: provider.selectedBrand ?? '',
            decoration: const InputDecoration(
              labelText: 'Brand',
            ),
            items: [
              const DropdownMenuItem<String>(
                value: '',
                child: Text('All Brands'),
              ),
              ...provider.brands.map(
                (brand) => DropdownMenuItem<String>(
                  value: brand,
                  child: Text(brand),
                ),
              ),
            ],
            onChanged: (value) {
              provider.setBrand(
                value == null || value.isEmpty ? null : value,
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            'Minimum Rating',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Slider(
            min: 0,
            max: 5,
            divisions: 5,
            label: provider.minimumRating.toStringAsFixed(0),
            value: provider.minimumRating.clamp(0, 5),
            onChanged: provider.setMinimumRating,
          ),
          Text(
            'Minimum Discount',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Slider(
            min: 0,
            max: 50,
            divisions: 10,
            label: '${provider.minimumDiscount.toStringAsFixed(0)}%',
            value: provider.minimumDiscount.clamp(0, 50),
            onChanged: provider.setMinimumDiscount,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('In stock only'),
            value: provider.inStockOnly,
            onChanged: provider.setInStockOnly,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: provider.clearAllFilters,
              child: const Text('CLEAR FILTERS'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _products(
    ProductProvider provider,
    CartProvider cart,
    WishlistProvider wishlist,
  ) {
    if (provider.shopLoading && !provider.shopInitialized) {
      return const Padding(
        padding: EdgeInsets.all(70),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.shopError != null &&
        provider.visibleProducts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.error),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(provider.shopError!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: provider.refreshShop,
              child: const Text('RETRY'),
            ),
          ],
        ),
      );
    }

    final products = provider.visibleProducts;

    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(60),
        child: Center(
          child: Text('No products match your filters.'),
        ),
      );
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 1050
                ? 4
                : constraints.maxWidth > 700
                    ? 3
                    : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: count,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: count == 2 ? 0.56 : 0.62,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  product: product,
                  isWishlisted: wishlist.isWishlisted(product.id),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.productDetails(product.id),
                    );
                  },
                  onWishlistPressed: () {
                    wishlist.toggleWishlist(product);
                  },
                  onAddToCart: () {
                    cart.addToCart(product);
                  },
                );
              },
            );
          },
        ),
        if (provider.hasMore) ...[
          const SizedBox(height: 26),
          OutlinedButton(
            onPressed: provider.loadMore,
            child: const Text('LOAD MORE'),
          ),
        ],
        if (provider.shopLoading) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }

  Future<void> _showFilters(ProductProvider provider) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 18,
              bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 18,
            ),
            child: SingleChildScrollView(
              child: _filters(provider),
            ),
          ),
        );
      },
    );
  }

  void _mobileNav(int index, bool authenticated) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamed(AppRoutes.home);
        break;
      case 1:
        break;
      case 2:
        Navigator.of(context).pushNamed(AppRoutes.wishlist);
        break;
      case 3:
        Navigator.of(context).pushNamed(AppRoutes.cart);
        break;
      case 4:
        Navigator.of(context).pushNamed(
          authenticated ? AppRoutes.profile : AppRoutes.login,
        );
        break;
    }
  }
}
