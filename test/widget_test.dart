import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile_project/app/app.dart';
import 'package:mobile_project/models/product.dart';
import 'package:mobile_project/services/asset_service.dart';
import 'package:mobile_project/services/product_service.dart';

void main() {
  final sampleJson = jsonEncode([
    {
      'id': 1,
      'title': 'Wireless Headphones',
      'price': 50.0,
      'description': 'High quality sound.',
      'category': 'electronics',
      'image': '',
      'rating': {'rate': 4.6, 'count': 80},
    },
    {
      'id': 2,
      'title': 'Silver Ring',
      'price': 25.0,
      'description': 'Minimalist ring.',
      'category': 'jewelery',
      'image': '',
      'rating': {'rate': 4.2, 'count': 35},
    },
  ]);

  test('Product.fromJson parses FakeStoreAPI fields accurately', () {
    final product = Product.fromJson(
      jsonDecode(sampleJson)[0] as Map<String, dynamic>,
    );
    expect(product.id, 1);
    expect(product.title, 'Wireless Headphones');
    expect(product.price, 50.0);
    expect(product.formattedPrice, '\$50.00');
    expect(product.rating.rate, 4.6);
    expect(product.rating.count, 80);
  });

  test('ProductService fetches products from API and falls back on error',
      () async {
    final successClient = MockClient((request) async {
      expect(request.url.toString(), ProductService.baseUrl);
      return http.Response(sampleJson, 200);
    });

    final apiService = ProductService(client: successClient);
    final apiResult = await apiService.fetchProducts();
    expect(apiResult.isFromFallback, isFalse);
    expect(apiResult.products.length, 2);

    final failingClient = MockClient((_) async => http.Response('Error', 500));
    final fallbackService = ProductService(
      client: failingClient,
      assetService: const AssetService(),
    );
    final fallbackResult = await fallbackService.fetchProducts();
    expect(fallbackResult.isFromFallback, isTrue);
    expect(fallbackResult.products, isNotEmpty);
  });

  testWidgets('Full catalog navigation, route arguments, and state updates',
      (WidgetTester tester) async {
    final mockClient = MockClient((_) async => http.Response(sampleJson, 200));
    final productService = ProductService(client: mockClient);

    await tester.pumpWidget(
      MiniCatalogApp(productService: productService),
    );
    await tester.pumpAndSettle();

    // Home screen renders JSON asset store info & categories
    expect(find.text('NovaStore'), findsOneWidget);
    expect(find.text('Kataloğu Keşfet'), findsOneWidget);
    expect(find.text('Elektronik'), findsOneWidget);

    // Navigate to ProductListScreen via Navigator
    await tester.tap(find.text('Kataloğu Keşfet'));
    await tester.pumpAndSettle();

    expect(find.text('Tüm Ürünler'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Silver Ring'), findsOneWidget);

    // Filter by category chip via setState
    await tester.tap(find.widgetWithText(ChoiceChip, 'Elektronik'));
    await tester.pumpAndSettle();
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Silver Ring'), findsNothing);

    // Navigate to ProductDetailScreen with Route Arguments
    await tester.tap(find.text('Wireless Headphones'));
    await tester.pumpAndSettle();

    expect(find.text('Ürün Detayı'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Sepete Ekle (1)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('High quality sound.'), 200);
    expect(find.text('High quality sound.'), findsOneWidget);

    // Simple setState quantity update on detail screen
    await tester.scrollUntilVisible(find.byIcon(Icons.add), 200);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Sepete Ekle (2)'), findsOneWidget);
    expect(find.text('\$100.00'), findsOneWidget);

    // Add to cart updates shared badge state
    await tester.tap(find.text('Sepete Ekle (2)'));
    await tester.pump();
    expect(find.text('2'), findsWidgets);
  });
}
