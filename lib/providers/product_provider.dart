import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../config/app_constants.dart';
import '../models/category.dart' as app_category;
import '../models/product.dart';
import '../services/product_service.dart';

enum ProductSortOption {
  newest,
  priceLowToHigh,
  priceHighToLow,
  topRated,
  popular,
}

extension ProductSortOptionX on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.newest:
        return 'Newest';
      case ProductSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ProductSortOption.priceHighToLow:
        return 'Price: High to Low';
      case ProductSortOption.topRated:
        return 'Top Rated';
      case ProductSortOption.popular:
        return 'Popular';
    }
  }
}

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider(this._productService);

  final List<Product> _homeProducts = [];
  final List<Product> _shopSourceProducts = [];
  final List<app_category.Category> _categories = [];

  bool _homeLoading = false;
  bool _shopLoading = false;
  bool _shopInitialized = false;

  String? _homeError;
  String? _shopError;

  int _visibleCount = 20;
  final int _pageSize = 20;

  String? _selectedCategory;
  List<String> _selectedCategoryGroup = [];

  String _searchQuery = '';
  ProductSortOption _sortOption = ProductSortOption.newest;

  double? _minimumPriceNpr;
  double? _maximumPriceNpr;
  double _minimumRating = 0;
  double _minimumDiscount = 0;
  String? _selectedBrand;
  bool _inStockOnly = false;

  int _requestId = 0;

  List<Product> get allProducts => List.unmodifiable(_homeProducts);

  List<app_category.Category> get categories =>
      List.unmodifiable(_categories);

  bool get homeLoading => _homeLoading;
  bool get shopLoading => _shopLoading;
  bool get shopInitialized => _shopInitialized;

  String? get homeError => _homeError;
  String? get shopError => _shopError;

  String? get selectedCategory => _selectedCategory;
  List<String> get selectedCategoryGroup =>
      List.unmodifiable(_selectedCategoryGroup);

  String get searchQuery => _searchQuery;
  ProductSortOption get sortOption => _sortOption;

  double? get minimumPriceNpr => _minimumPriceNpr;
  double? get maximumPriceNpr => _maximumPriceNpr;
  double get minimumRating => _minimumRating;
  double get minimumDiscount => _minimumDiscount;
  String? get selectedBrand => _selectedBrand;
  bool get inStockOnly => _inStockOnly;

  List<String> get brands {
    final values = _shopSourceProducts
        .map((product) => product.brand?.trim())
        .whereType<String>()
        .where((brand) => brand.isNotEmpty)
        .toSet()
        .toList();

    values.sort();
    return values;
  }

  List<Product> get filteredProducts {
    final result = _shopSourceProducts.where((product) {
      final priceNpr =
          AppConstants.usdToNprAmount(product.discountedPrice);

      if (_minimumPriceNpr != null &&
          priceNpr < _minimumPriceNpr!) {
        return false;
      }

      if (_maximumPriceNpr != null &&
          priceNpr > _maximumPriceNpr!) {
        return false;
      }

      if (product.rating < _minimumRating) {
        return false;
      }

      if (product.discountPercentage < _minimumDiscount) {
        return false;
      }

      if (_selectedBrand != null &&
          (product.brand ?? '') != _selectedBrand) {
        return false;
      }

      if (_inStockOnly && !product.isInStock) {
        return false;
      }

      return true;
    }).toList();

    _sortProducts(result);
    return result;
  }

  List<Product> get visibleProducts {
    final products = filteredProducts;
    final end = _visibleCount.clamp(0, products.length).toInt();
    return products.take(end).toList();
  }

  int get totalMatchingProducts => filteredProducts.length;

  bool get hasMore => visibleProducts.length < filteredProducts.length;

  Future<void> loadInitialData() async {
    if (_homeLoading) return;

    _homeLoading = true;
    _homeError = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _productService.getProducts(limit: 24, skip: 0),
        _productService.getCategories(),
      ]);

      final page = results[0] as ProductPage;
      final categories = results[1] as List<app_category.Category>;

      _homeProducts
        ..clear()
        ..addAll(page.products);

      _categories
        ..clear()
        ..addAll(categories);
    } catch (error) {
      _homeError = 'Could not load products: $error';
    } finally {
      _homeLoading = false;
      notifyListeners();
    }
  }

  Future<void> prepareShop({
    String? initialCategory,
    List<String>? initialCategoryGroup,
    ProductSortOption? initialSort,
  }) async {
    _selectedCategory = initialCategory;
    _selectedCategoryGroup =
        List<String>.from(initialCategoryGroup ?? const []);
    _sortOption = initialSort ?? ProductSortOption.newest;
    _searchQuery = '';
    _visibleCount = _pageSize;

    await _loadShopSource();
  }

  Future<void> refreshShop() async {
    await _loadShopSource();
  }

  Future<void> refresh() async {
    await loadInitialData();
    await refreshShop();
  }

  Future<void> search(String query) async {
    _searchQuery = query.trim();
    _selectedCategory = null;
    _selectedCategoryGroup = [];
    _visibleCount = _pageSize;
    await _loadShopSource();
  }

  Future<void> clearSearch() async {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    _visibleCount = _pageSize;
    await _loadShopSource();
  }

  Future<void> selectCategory(String? slug) async {
    _selectedCategory = slug;
    _selectedCategoryGroup = [];
    _visibleCount = _pageSize;
    await _loadShopSource();
  }

  void setSortOption(ProductSortOption value) {
    if (_sortOption == value) return;
    _sortOption = value;
    notifyListeners();
  }

  void setPriceRange({
    double? minimumNpr,
    double? maximumNpr,
  }) {
    _minimumPriceNpr = minimumNpr;
    _maximumPriceNpr = maximumNpr;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void setMinimumRating(double value) {
    _minimumRating = value;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void setMinimumDiscount(double value) {
    _minimumDiscount = value;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void setBrand(String? value) {
    _selectedBrand = value;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void setInStockOnly(bool value) {
    _inStockOnly = value;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void clearClientFilters() {
    _minimumPriceNpr = null;
    _maximumPriceNpr = null;
    _minimumRating = 0;
    _minimumDiscount = 0;
    _selectedBrand = null;
    _inStockOnly = false;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  Future<void> clearAllFilters() async {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedCategoryGroup = [];
    _sortOption = ProductSortOption.newest;
    clearClientFilters();
    await _loadShopSource();
  }

  void loadMore() {
    if (!hasMore) return;
    _visibleCount += _pageSize;
    notifyListeners();
  }

  Future<void> _loadShopSource() async {
    final requestId = ++_requestId;

    _shopLoading = true;
    _shopError = null;
    notifyListeners();

    try {
      ProductPage page;

      if (_searchQuery.isNotEmpty) {
        page = await _productService.searchProducts(
          _searchQuery,
          limit: 0,
          skip: 0,
        );
      } else if (_selectedCategory != null &&
          _selectedCategory!.isNotEmpty) {
        page = await _productService.getProductsByCategory(
          _selectedCategory!,
          limit: 0,
          skip: 0,
        );
      } else if (_selectedCategoryGroup.isNotEmpty) {
        page = await _productService.getProductsForCategories(
          _selectedCategoryGroup,
        );
      } else {
        page = await _productService.getProducts(
          limit: 0,
          skip: 0,
        );
      }

      if (requestId != _requestId) return;

      _shopSourceProducts
        ..clear()
        ..addAll(page.products);

      if (_categories.isEmpty) {
        final categories = await _productService.getCategories();
        if (requestId == _requestId) {
          _categories
            ..clear()
            ..addAll(categories);
        }
      }

      _shopInitialized = true;
    } catch (error) {
      if (requestId == _requestId) {
        _shopError = 'Could not load shop products: $error';
      }
    } finally {
      if (requestId == _requestId) {
        _shopLoading = false;
        notifyListeners();
      }
    }
  }

  void _sortProducts(List<Product> products) {
    switch (_sortOption) {
      case ProductSortOption.newest:
        products.sort((a, b) => b.id.compareTo(a.id));
        break;

      case ProductSortOption.priceLowToHigh:
        products.sort(
          (a, b) => a.discountedPrice.compareTo(b.discountedPrice),
        );
        break;

      case ProductSortOption.priceHighToLow:
        products.sort(
          (a, b) => b.discountedPrice.compareTo(a.discountedPrice),
        );
        break;

      case ProductSortOption.topRated:
        products.sort((a, b) => b.rating.compareTo(a.rating));
        break;

      case ProductSortOption.popular:
        products.sort((a, b) {
          final ratingCompare = b.rating.compareTo(a.rating);
          if (ratingCompare != 0) return ratingCompare;
          return b.stock.compareTo(a.stock);
        });
        break;
    }
  }
}
