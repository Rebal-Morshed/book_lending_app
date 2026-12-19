
import '../models/author_model.dart';
import '../models/category_model.dart';
import '../models/book_model.dart';

class BooksMockData {
  // Available authors
  static const List<AuthorModel> authors = [
    AuthorModel(
      id: 1,
      name: 'Robert C. Martin',
    ),

    AuthorModel(
      id: 2,
      name: 'James Clear',
    ),

    AuthorModel(
      id: 3,
      name: 'Morgan Housel',
    ),

    AuthorModel(
      id: 4,
      name: 'David Thomas',
    ),

    AuthorModel(
      id: 5,
      name: 'George Orwell',
    ),
  ];

  // Available categories
  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 1,
      name: 'Programming',
    ),

    CategoryModel(
      id: 2,
      name: 'Self Development',
    ),

    CategoryModel(
      id: 3,
      name: 'Finance',
    ),

    CategoryModel(
      id: 4,
      name: 'Literature',
    ),

    CategoryModel(
      id: 5,
      name: 'Science',
    ),
  ];

  // Initial library inventory
  static final List<BookModel> books = [
    BookModel(
      id: 1,
      title: 'Clean Code',
      description:
          'A handbook of agile software craftsmanship.',
      price: 15.00,
      stockQuantity: 12,
      author: authors[0],
      category: categories[0],
      createdAt: DateTime(2026, 12, 1),
    ),

    BookModel(
      id: 2,
      title: 'Atomic Habits',
      description:
          'A guide to building good habits and breaking bad ones.',
      price: 10.00,
      stockQuantity: 8,
      author: authors[1],
      category: categories[1],
      createdAt: DateTime(2026, 12, 2),
    ),

    BookModel(
      id: 3,
      title: 'The Psychology of Money',
      description:
          'Lessons about wealth, greed, and happiness.',
      price: 12.00,
      stockQuantity: 5,
      author: authors[2],
      category: categories[2],
      createdAt: DateTime(2026, 12, 3),
    ),

    BookModel(
      id: 4,
      title: 'The Pragmatic Programmer',
      description:
          'Practical advice for software developers.',
      price: 20.00,
      stockQuantity: 0,
      author: authors[3],
      category: categories[0],
      createdAt: DateTime(2026, 12, 4),
    ),

    BookModel(
      id: 5,
      title: '1984',
      description:
          'A dystopian novel about surveillance and control.',
      price: 8.00,
      stockQuantity: 6,
      author: authors[4],
      category: categories[3],
      createdAt: DateTime(2026, 12, 5),
    ),
  ];
}
