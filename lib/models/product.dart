class Product {
  final int id;
  final String title;
  final String description;
  final String category;

  final double price;
  final double discountPercentage;
  final double rating;

  final int stock;

  final List<String> tags;

  final String? brand;
  final String? sku;

  final double? weight;

  final ProductDimensions? dimensions;

  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final String? returnPolicy;

  final int? minimumOrderQuantity;

  final String thumbnail;
  final List<String> images;

  final List<ProductReview> reviews;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.tags,
    required this.thumbnail,
    required this.images,
    this.brand,
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.reviews = const [],
  });

  double get discountedPrice {
    if (discountPercentage <= 0) {
      return price;
    }

    return price * (1 - discountPercentage / 100);
  }

  bool get isInStock => stock > 0;

  int get reviewCount => reviews.length;

  factory Product.fromJson(
    Map<String, dynamic> json,
  ) {
    final imageData = json['images'];
    final tagData = json['tags'];
    final reviewData = json['reviews'];

    return Product(
      id: _asInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      price: _asDouble(json['price']),
      discountPercentage:
          _asDouble(json['discountPercentage']),
      rating: _asDouble(json['rating']),
      stock: _asInt(json['stock']),
      tags: tagData is List
          ? tagData
              .map((tag) => tag.toString())
              .toList()
          : const [],
      brand: json['brand']?.toString(),
      sku: json['sku']?.toString(),
      weight: json['weight'] == null
          ? null
          : _asDouble(json['weight']),
      dimensions: json['dimensions']
              is Map<String, dynamic>
          ? ProductDimensions.fromJson(
              json['dimensions']
                  as Map<String, dynamic>,
            )
          : json['dimensions'] is Map
              ? ProductDimensions.fromJson(
                  Map<String, dynamic>.from(
                    json['dimensions'] as Map,
                  ),
                )
              : null,
      warrantyInformation:
          json['warrantyInformation']?.toString(),
      shippingInformation:
          json['shippingInformation']?.toString(),
      availabilityStatus:
          json['availabilityStatus']?.toString(),
      returnPolicy: json['returnPolicy']?.toString(),
      minimumOrderQuantity:
          json['minimumOrderQuantity'] == null
              ? null
              : _asInt(
                  json['minimumOrderQuantity'],
                ),
      thumbnail: json['thumbnail']?.toString() ?? '',
      images: imageData is List
          ? imageData
              .map((image) => image.toString())
              .toList()
          : const [],
      reviews: reviewData is List
          ? reviewData
              .whereType<Map>()
              .map(
                (review) =>
                    ProductReview.fromJson(
                  Map<String, dynamic>.from(
                    review,
                  ),
                ),
              )
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage':
          discountPercentage,
      'rating': rating,
      'stock': stock,
      'tags': tags,
      'brand': brand,
      'sku': sku,
      'weight': weight,
      'dimensions': dimensions?.toJson(),
      'warrantyInformation':
          warrantyInformation,
      'shippingInformation':
          shippingInformation,
      'availabilityStatus':
          availabilityStatus,
      'returnPolicy': returnPolicy,
      'minimumOrderQuantity':
          minimumOrderQuantity,
      'thumbnail': thumbnail,
      'images': images,
      'reviews': reviews
          .map(
            (review) => review.toJson(),
          )
          .toList(),
    };
  }

  Product copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    double? discountPercentage,
    double? rating,
    int? stock,
    List<String>? tags,
    String? brand,
    String? sku,
    double? weight,
    ProductDimensions? dimensions,
    String? warrantyInformation,
    String? shippingInformation,
    String? availabilityStatus,
    String? returnPolicy,
    int? minimumOrderQuantity,
    String? thumbnail,
    List<String>? images,
    List<ProductReview>? reviews,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description:
          description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      discountPercentage:
          discountPercentage ??
              this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      tags: tags ?? this.tags,
      brand: brand ?? this.brand,
      sku: sku ?? this.sku,
      weight: weight ?? this.weight,
      dimensions:
          dimensions ?? this.dimensions,
      warrantyInformation:
          warrantyInformation ??
              this.warrantyInformation,
      shippingInformation:
          shippingInformation ??
              this.shippingInformation,
      availabilityStatus:
          availabilityStatus ??
              this.availabilityStatus,
      returnPolicy:
          returnPolicy ?? this.returnPolicy,
      minimumOrderQuantity:
          minimumOrderQuantity ??
              this.minimumOrderQuantity,
      thumbnail:
          thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      reviews: reviews ?? this.reviews,
    );
  }
}

class ProductDimensions {
  final double width;
  final double height;
  final double depth;

  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  factory ProductDimensions.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductDimensions(
      width: _asDouble(json['width']),
      height: _asDouble(json['height']),
      depth: _asDouble(json['depth']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'depth': depth,
    };
  }
}

class ProductReview {
  final int rating;
  final String comment;
  final DateTime? date;
  final String reviewerName;
  final String reviewerEmail;

  const ProductReview({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.reviewerEmail,
    this.date,
  });

  factory ProductReview.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductReview(
      rating: _asInt(json['rating']),
      comment: json['comment']?.toString() ?? '',
      date: DateTime.tryParse(
        json['date']?.toString() ?? '',
      ),
      reviewerName:
          json['reviewerName']?.toString() ?? '',
      reviewerEmail:
          json['reviewerEmail']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'date': date?.toIso8601String(),
      'reviewerName': reviewerName,
      'reviewerEmail': reviewerEmail,
    };
  }
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}

int _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}