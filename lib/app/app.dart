import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/product_list_screen.dart';
import '../services/asset_service.dart';
import '../services/product_service.dart';
import '../state/catalog_state.dart';
import 'routes.dart';

/// Root widget configuring the Material theme and Navigator routes.
class MiniCatalogApp extends StatefulWidget {
  MiniCatalogApp({
    super.key,
    ProductService? productService,
    AssetService? assetService,
    CatalogState? catalogState,
  })  : productService = productService ?? ProductService(),
        assetService = assetService ?? const AssetService(),
        catalogState = catalogState ?? CatalogState();

  final ProductService productService;
  final AssetService assetService;
  final CatalogState catalogState;

  @override
  State<MiniCatalogApp> createState() => _MiniCatalogAppState();
}

class _MiniCatalogAppState extends State<MiniCatalogApp> {
  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.productList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProductListScreen(
            catalogState: widget.catalogState,
            productService: widget.productService,
            assetService: widget.assetService,
          ),
        );
      case AppRoutes.productDetail:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProductDetailScreen(
            catalogState: widget.catalogState,
          ),
        );
      case AppRoutes.home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HomeScreen(
            catalogState: widget.catalogState,
            productService: widget.productService,
            assetService: widget.assetService,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NovaStore Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      initialRoute: AppRoutes.home,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
