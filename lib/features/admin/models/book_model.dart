
import 'author_model.dart';
import 'category_model.dart';

class BookModel {
  final int id;
  final String title;
  final String? description;
  final double price;
  final int stockQuantity;

  final AuthorModel author;
  final CategoryModel category;

  final List<Map<String, dynamic>> images;

  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const BookModel({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.stockQuantity,
    required this.author,
    required this.category,
    required this.createdAt,
    this.images = const [],
    this.updatedAt,
    this.deletedAt,
  });

  // Author identifier
  int get authorId => author.id;

  // Category identifier
  int get categoryId => category.id;

  // Book availability
  bool get isAvailable => stockQuantity > 0;

  // Soft delete status
  bool get isDeleted => deletedAt != null;

  // Formatted book number
  String get bookNumber {
    return '#BK-${id.toString().padLeft(3, '0')}';
  }

  // Convert API response into a BookModel
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as int,

      title: json['title'] as String,

      description: json['description'] as String?,

      // The backend returns price as a string
      price: double.parse(json['price'].toString()),

      stockQuantity: json['stock_quantity'] as int,

      // Parse nested author object
      author: AuthorModel.fromJson(
        json['author'] as Map<String, dynamic>,
      ),

      // Parse nested category object
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),

      // Parse book images
      images: (json['images'] as List<dynamic>? ?? [])
          .map((image) => Map<String, dynamic>.from(image as Map))
          .toList(),

      // Parse creation date
      createdAt: DateTime.parse(
        json['created_at'] as String,
      ),

      // Parse last update date
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),

      // Parse soft deletion date
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );
  }

  // Convert book information into API request data
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author_id': authorId,
      'category_id': categoryId,
      'description': description,
      'price': price,
      'stock_quantity': stockQuantity,
    };
  }
}
