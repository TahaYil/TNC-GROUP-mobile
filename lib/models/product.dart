/// Product rating information returned by FakeStoreAPI.
class ProductRating {
  const ProductRating({
    required this.rate,
    required this.count,
  });

  final double rate;
  final int count;

  factory ProductRating.fromJson(Map<String, dynamic> json) {
    return ProductRating(
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'rate': rate,
        'count': count,
      };
}

/// Product entity mapped from FakeStoreAPI (`https://fakestoreapi.com/products`)
/// or the local fallback JSON asset.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final ProductRating rating;

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingRaw = json['rating'];
    return Product(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      image: (json['image'] as String?) ?? '',
      rating: ratingRaw is Map<String, dynamic>
          ? ProductRating.fromJson(ratingRaw)
          : const ProductRating(rate: 0.0, count: 0),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': image,
        'rating': rating.toJson(),
      };

  /// Returns a formatted USD price string, e.g. `$109.95`.
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}
