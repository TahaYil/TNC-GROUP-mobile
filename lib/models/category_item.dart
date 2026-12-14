/// Store header metadata loaded from `assets/data/categories.json`.
class StoreInfo {
  const StoreInfo({
    required this.name,
    required this.subtitle,
    required this.bannerTitle,
    required this.bannerDescription,
    required this.bannerBadge,
  });

  final String name;
  final String subtitle;
  final String bannerTitle;
  final String bannerDescription;
  final String bannerBadge;

  factory StoreInfo.fromJson(Map<String, dynamic> json) {
    return StoreInfo(
      name: (json['name'] as String?) ?? 'NovaStore',
      subtitle: (json['subtitle'] as String?) ?? 'Mini Katalog Uygulaması',
      bannerTitle: (json['bannerTitle'] as String?) ?? 'Yeni Sezon Koleksiyonu',
      bannerDescription: (json['bannerDescription'] as String?) ?? '',
      bannerBadge: (json['bannerBadge'] as String?) ?? 'Katalog',
    );
  }
}

/// Curated category card definition loaded from `assets/data/categories.json`.
class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.apiKey,
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.colorHex,
  });

  final String id;
  final String apiKey;
  final String title;
  final String subtitle;
  final String iconName;
  final String colorHex;

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: (json['id'] as String?) ?? 'all',
      apiKey: (json['apiKey'] as String?) ?? 'all',
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      iconName: (json['icon'] as String?) ?? 'apps',
      colorHex: (json['colorHex'] as String?) ?? '#4F46E5',
    );
  }
}

/// Combined catalog configuration decoded from `assets/data/categories.json`.
class CatalogConfig {
  const CatalogConfig({
    required this.store,
    required this.categories,
  });

  final StoreInfo store;
  final List<CategoryItem> categories;

  factory CatalogConfig.fromJson(Map<String, dynamic> json) {
    final storeRaw = json['store'] as Map<String, dynamic>? ?? const {};
    final categoriesRaw = json['categories'] as List<dynamic>? ?? const [];
    return CatalogConfig(
      store: StoreInfo.fromJson(storeRaw),
      categories: categoriesRaw
          .whereType<Map<String, dynamic>>()
          .map(CategoryItem.fromJson)
          .toList(),
    );
  }
}
