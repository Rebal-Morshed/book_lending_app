import 'package:flutter/material.dart';
import '../../books/models/book.dart';

class FavoritesProvider extends ChangeNotifier {
  final Map<int, Book> _favorites = {};

  List<Book> get favorites => _favorites.values.toList();

  bool isFavorite(int bookId) {
    return _favorites.containsKey(bookId);
  }

  void toggleFavorite(Book book) {
    if (isFavorite(book.id)) {
      _favorites.remove(book.id);
    } else {
      _favorites[book.id] = book;
    }

    notifyListeners();
  }
}