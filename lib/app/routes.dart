import '../models/product.dart';

/// Named route constants for Navigator transitions.
abstract final class AppRoutes {
  static const String home = '/';
  static const String productList = '/products';
  static const String productDetail = '/product-detail';
}

/// Typed Route Arguments passed when navigating to [AppRoutes.productList].
class ProductListArguments {
  const ProductListArguments({
    this.initialCategory = 'all',
    this.title = 'Ürün Kataloğu',
    this.onlyFavorites = false,
  });

  final String initialCategory;
  final String title;
  final bool onlyFavorites;
}

/// Typed Route Arguments passed when navigating to [AppRoutes.productDetail].
class ProductDetailArguments {
  const ProductDetailArguments({
    required this.product,
  });

  final Product product;
}
