import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/category_item.dart';
import '../models/product.dart';

/// Loads bundled JSON assets declared in `pubspec.yaml`.
class AssetService {
  const AssetService({this.bundle});

  final AssetBundle? bundle;

  AssetBundle get _effectiveBundle => bundle ?? rootBundle;

  static const String categoriesAssetPath = 'assets/data/categories.json';
  static const String fallbackProductsAssetPath =
      'assets/data/products_fallback.json';

  /// Reads store metadata and curated categories from `assets/data/categories.json`.
  Future<CatalogConfig> loadCatalogConfig() async {
    final raw = await _effectiveBundle.loadString(categoriesAssetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return CatalogConfig.fromJson(decoded);
  }

  /// Reads offline product data from `assets/data/products_fallback.json`.
  Future<List<Product>> loadFallbackProducts() async {
    final raw = await _effectiveBundle.loadString(fallbackProductsAssetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }
}
