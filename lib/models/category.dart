class Category {
  final String slug;
  final String name;
  final String? url;

  const Category({
    required this.slug,
    required this.name,
    this.url,
  });

  factory Category.fromJson(
    Map<String, dynamic> json,
  ) {
    return Category(
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      url: json['url']?.toString(),
    );
  }

  factory Category.fromApi(dynamic value) {
    if (value is String) {
      return Category(
        slug: value,
        name: _humanize(value),
      );
    }

    if (value is Map) {
      return Category.fromJson(
        Map<String, dynamic>.from(value),
      );
    }

    return const Category(
      slug: '',
      name: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'name': name,
      'url': url,
    };
  }

  static String _humanize(String value) {
    if (value.isEmpty) {
      return value;
    }

    final words = value
        .replaceAll('_', '-')
        .split('-')
        .where(
          (word) => word.isNotEmpty,
        );

    return words.map((word) {
      return '${word[0].toUpperCase()}'
          '${word.substring(1)}';
    }).join(' ');
  }
}