import 'package:material_ui/material_ui.dart';

/// Displays a network product image with loading feedback and a local
/// placeholder asset fallback (`assets/images/placeholder_product.png`).
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.contain,
  });

  final String imageUrl;
  final BoxFit fit;

  static const String placeholderAsset =
      'assets/images/placeholder_product.png';

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Image.asset(placeholderAsset, fit: fit);
    }

    return Image.network(
      imageUrl,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(placeholderAsset, fit: fit);
      },
    );
  }
}
