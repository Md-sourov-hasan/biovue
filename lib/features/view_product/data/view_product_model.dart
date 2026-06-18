class ViewProductModel {
  const ViewProductModel({
    required this.name,
    required this.url,
    required this.price,
    required this.imageUrl,
    required this.description,
  });

  final String name;
  final String url;
  final double price;
  final String imageUrl;
  final String description;

  factory ViewProductModel.fromMap(Map<String, dynamic> map) {
    return ViewProductModel(
      name: map['name']?.toString() ?? '',
      url: map['url']?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      imageUrl: map['imageUrl']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'url': url,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
