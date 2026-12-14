import 'package:material_ui/material_ui.dart';

import '../app/routes.dart';
import '../models/category_item.dart';
import '../models/product.dart';
import '../services/asset_service.dart';
import '../services/product_service.dart';
import '../state/catalog_state.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/product_card.dart';

/// Product catalog screen displaying a searchable, filterable GridView of cards.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.catalogState,
    required this.productService,
    required this.assetService,
    this.args,
  });

  final CatalogState catalogState;
  final ProductService productService;
  final AssetService assetService;
  final ProductListArguments? args;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = const [];
  List<CategoryItem> _categories = const [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  String _screenTitle = 'Ürün Kataloğu';
  bool _onlyFavorites = false;
  bool _isLoading = true;
  bool _argsInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsInitialized) return;
    _argsInitialized = true;

    final routeArgs =
        ModalRoute.of(context)?.settings.arguments as ProductListArguments?;
    final effectiveArgs = widget.args ?? routeArgs;

    if (effectiveArgs != null) {
      _selectedCategory = effectiveArgs.initialCategory;
      _screenTitle = effectiveArgs.title;
      _onlyFavorites = effectiveArgs.onlyFavorites;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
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
        _categories = config.categories;
        _allProducts = fetchResult.products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Ürünler alınamadı: $e';
        _isLoading = false;
      });
    }
  }

  List<Product> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return _allProducts.where((product) {
      if (_onlyFavorites && !widget.catalogState.isFavorite(product.id)) {
        return false;
      }
      if (_selectedCategory != 'all' &&
          product.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty &&
          !product.title.toLowerCase().contains(query) &&
          !product.category.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          IconButton(
            tooltip: _onlyFavorites ? 'Tüm ürünleri göster' : 'Sadece favoriler',
            onPressed: () {
              setState(() {
                _onlyFavorites = !_onlyFavorites;
              });
            },
            icon: Icon(
              _onlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: _onlyFavorites ? Colors.redAccent : null,
            ),
          ),
          CartActionButton(catalogState: widget.catalogState),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Ürün veya kategori ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected =
                      _selectedCategory.toLowerCase() == cat.apiKey.toLowerCase();
                  return ChoiceChip(
                    label: Text(cat.title),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = cat.apiKey;
                      });
                    },
                  );
                },
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_errorMessage!),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _loadProducts,
                              child: const Text('Yeniden Dene'),
                            ),
                          ],
                        ),
                      )
                    : ListenableBuilder(
                        listenable: widget.catalogState,
                        builder: (context, _) {
                          final items = _filteredProducts;
                          if (items.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 48,
                                      color: theme.colorScheme.outline,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Seçili filtrelere uygun ürün bulunamadı.',
                                      style: theme.textTheme.bodyLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          _selectedCategory = 'all';
                                          _searchQuery = '';
                                          _onlyFavorites = false;
                                        });
                                      },
                                      child: const Text('Filtreleri Sıfırla'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: _loadProducts,
                            child: GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                              itemCount: items.length,
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.65,
                              ),
                              itemBuilder: (context, index) {
                                final product = items[index];
                                return ProductCard(
                                  product: product,
                                  isFavorite: widget.catalogState
                                      .isFavorite(product.id),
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
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
