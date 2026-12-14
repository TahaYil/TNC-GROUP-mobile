import 'package:material_ui/material_ui.dart';

import '../app/routes.dart';
import '../models/category_item.dart';
import '../models/product.dart';
import '../services/asset_service.dart';
import '../services/product_service.dart';
import '../state/catalog_state.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/category_card.dart';
import '../widgets/product_card.dart';

/// Home screen displaying store hero banner, JSON-driven categories,
/// and featured products fetched from FakeStoreAPI.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.catalogState,
    required this.productService,
    required this.assetService,
  });

  final CatalogState catalogState;
  final ProductService productService;
  final AssetService assetService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CatalogConfig? _config;
  List<Product> _products = const [];
  bool _isLoading = true;
  bool _isFromFallback = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        widget.assetService.loadCatalogConfig(),
        widget.productService.fetchProducts(),
      ]);

      final config = results[0] as CatalogConfig;
      final fetchResult = results[1] as ProductsFetchResult;

      if (!mounted) return;
      setState(() {
        _config = config;
        _products = fetchResult.products;
        _isFromFallback = fetchResult.isFromFallback;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Veriler yüklenirken hata oluştu: $e';
        _isLoading = false;
      });
    }
  }

  void _openProductList({
    String category = 'all',
    String title = 'Ürün Kataloğu',
    bool onlyFavorites = false,
  }) {
    Navigator.pushNamed(
      context,
      AppRoutes.productList,
      arguments: ProductListArguments(
        initialCategory: category,
        title: title,
        onlyFavorites: onlyFavorites,
      ),
    );
  }

  void _openProductDetail(Product product) {
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: ProductDetailArguments(product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = _config?.store;
    final categories = _config?.categories ?? const <CategoryItem>[];
    final featured = _products.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/store_logo.png',
                width: 34,
                height: 34,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store?.name ?? 'NovaStore',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  store?.subtitle ?? 'Mini Katalog Uygulaması',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: widget.catalogState,
            builder: (context, _) {
              final favCount = widget.catalogState.favoriteIds.length;
              return IconButton(
                tooltip: 'Favorilerim',
                onPressed: () => _openProductList(
                  title: 'Favori Ürünlerim',
                  onlyFavorites: true,
                ),
                icon: Badge(
                  isLabelVisible: favCount > 0,
                  label: Text('$favCount'),
                  child: const Icon(Icons.favorite_outline),
                ),
              );
            },
          ),
          CartActionButton(catalogState: widget.catalogState),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 48,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _loadInitialData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadInitialData,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      _HeroBannerCard(
                        store: store,
                        onExplorePressed: () => _openProductList(
                          title: 'Tüm Ürünler',
                        ),
                      ),
                      if (_isFromFallback) ...[
                        const SizedBox(height: 12),
                        Material(
                          color: theme.colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.offline_bolt_outlined,
                                  size: 18,
                                  color: theme.colorScheme.onTertiaryContainer,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Çevrimdışı mod: Yerel JSON yedeği gösteriliyor.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          theme.colorScheme.onTertiaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kategoriler',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                _openProductList(title: 'Tüm Ürünler'),
                            child: const Text('Tümünü Gör'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 156,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return CategoryCard(
                              category: category,
                              onTap: () => _openProductList(
                                category: category.apiKey,
                                title: category.title,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Öne Çıkan Ürünler',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _openProductList(title: 'Ürün Kataloğu'),
                            icon: const Icon(Icons.grid_view_rounded, size: 18),
                            label: Text('${_products.length} Ürün'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListenableBuilder(
                        listenable: widget.catalogState,
                        builder: (context, _) {
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: featured.length,
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.66,
                            ),
                            itemBuilder: (context, index) {
                              final product = featured[index];
                              return ProductCard(
                                product: product,
                                isFavorite:
                                    widget.catalogState.isFavorite(product.id),
                                onTap: () => _openProductDetail(product),
                                onToggleFavorite: () => widget.catalogState
                                    .toggleFavorite(product.id),
                                onAddToCart: () {
                                  widget.catalogState.addToCart(product);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${product.title} sepete eklendi.',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.store,
    required this.onExplorePressed,
  });

  final StoreInfo? store;
  final VoidCallback onExplorePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 196),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/hero_banner.png',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF1E1B4B).withValues(alpha: 0.88),
                      const Color(0xFF312E81).withValues(alpha: 0.48),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      store?.bannerBadge ?? 'Yeni Koleksiyon',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: Text(
                      store?.bannerTitle ?? 'Yeni Sezon Koleksiyonu',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: Text(
                      store?.bannerDescription ??
                          'Elektronikten modaya seçkin ürünleri keşfedin.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF312E81),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    onPressed: onExplorePressed,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Kataloğu Keşfet'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
