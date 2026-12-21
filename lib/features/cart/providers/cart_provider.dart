import 'package:flutter/material.dart';
import '../../books/models/book.dart';

class CartItem {
  final Book book;
  int quantity;
  DateTime? returnDate;

  CartItem({
    required this.book,
    this.quantity = 1,
    this.returnDate,
  });
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalItems {
    return _items.values.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  bool addBook(Book book) {
    final existingItem = _items[book.id];

    if (existingItem != null) {
      if (existingItem.quantity >= book.availableCopies) {
        return false;
      }

      existingItem.quantity++;
    } else {
      if (book.availableCopies <= 0) {
        return false;
      }

      _items[book.id] = CartItem(book: book);
    }

    notifyListeners();
    return true;
  }

  void setReturnDate(int bookId, DateTime date) {
    final item = _items[bookId];

    if (item == null) return;

    item.returnDate = date;
    notifyListeners();
  }

  void decreaseQuantity(int bookId) {
    final item = _items[bookId];

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(bookId);
    }

    notifyListeners();
  }

  void removeBook(int bookId) {
    _items.remove(bookId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}