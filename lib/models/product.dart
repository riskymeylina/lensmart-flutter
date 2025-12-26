//lib/models/product_model.dart
class Product {
  final String id;
  final String name;
  final int price;
  final String imageUrl;
  final double rating;
  final bool isPowered;
  final String category;
  final String? description; 

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.rating,
    required this.isPowered,
    required this.category,
    this.description,
  });

  // Untuk mengubah JSON dari Laravel menjadi objek Flutter (Read)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      price: json['price'] ?? 0,
      imageUrl: json['image_url'] ?? '', // Pastikan key sesuai dengan API Laravel
      rating: (json['rating'] ?? 0).toDouble(),
      isPowered: json['is_powered'] == 1 || json['is_powered'] == true,
      category: json['category'] ?? '',
      description: json['description'],
    );
  }

  // Untuk mengirim data ke Laravel (Create/Update)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'image_url': imageUrl,
      'rating': rating,
      'is_powered': isPowered ? 1 : 0,
      'category': category,
      'description': description,
    };
  }
}