class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://dummyjson.com';

  // Product endpoints
  static const String products = '$baseUrl/products';
  static const String categories = '$baseUrl/products/categories';
  static const String productCategoryList =
      '$baseUrl/products/category-list';

  // Authentication
  static const String login = '$baseUrl/auth/login';
  static const String currentUser = '$baseUrl/auth/me';
  static const String refreshToken = '$baseUrl/auth/refresh';

  // Users
  static const String users = '$baseUrl/users';

  // Carts
  static const String carts = '$baseUrl/carts';

  static String productById(int productId) {
    return '$products/$productId';
  }

  static String productsByCategory(String category) {
    final encodedCategory = Uri.encodeComponent(category);

    return '$baseUrl/products/category/$encodedCategory';
  }

  static String searchProducts(String query) {
    final encodedQuery = Uri.encodeQueryComponent(query);

    return '$baseUrl/products/search?q=$encodedQuery';
  }

  static String userById(int userId) {
    return '$users/$userId';
  }

  static String cartById(int cartId) {
    return '$carts/$cartId';
  }

  static String cartsByUser(int userId) {
    return '$baseUrl/carts/user/$userId';
  }
}