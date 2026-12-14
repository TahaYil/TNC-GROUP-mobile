import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'asset_service.dart';

/// Result wrapper indicating whether products came from the live API or local fallback asset.
class ProductsFetchResult {
  const ProductsFetchResult({
    required this.products,
    required this.isFromFallback,
  });

  final List<Product> products;
  final bool isFromFallback;
}

/// Fetches catalog products from FakeStoreAPI (`https://fakestoreapi.com/products`).
class ProductService {
  ProductService({
    http.Client? client,
    AssetService? assetService,
  })  : _client = client ?? http.Client(),
        _assetService = assetService ?? const AssetService();

  static const String baseUrl = 'https://fakestoreapi.com/products';

  final http.Client _client;
  final AssetService _assetService;

  /// Fetches all products from the API. Falls back to `assets/data/products_fallback.json`
  /// only when [allowFallback] is true and the network request fails.
  Future<ProductsFetchResult> fetchProducts({bool allowFallback = true}) async {
    try {
      final response = await _client
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('API yanıt hatası: HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      final products = decoded
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();

      return ProductsFetchResult(
        products: products,
        isFromFallback: false,
      );
    } catch (_) {
      if (!allowFallback) rethrow;
      final fallback = await _assetService.loadFallbackProducts();
      return ProductsFetchResult(
        products: fallback,
        isFromFallback: true,
      );
    }
  }
}
