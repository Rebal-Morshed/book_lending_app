import 'package:flutter/material.dart';
import '../models/borrow_order.dart';
import '../../books/data/mock_books.dart';

class OrdersProvider extends ChangeNotifier {
  final List<BorrowOrder> _orders = [];

  List<BorrowOrder> get orders => List.unmodifiable(_orders);

  void addOrder(int bookId, DateTime returnDate) {
    final book = mockBooks.firstWhere(
      (book) => book.id == bookId,
    );

    final order = BorrowOrder(
      id: DateTime.now().millisecondsSinceEpoch,
      book: book,
      orderDate: DateTime.now(),
      returnDate: returnDate,
      status: OrderStatus.preparing,
    );

    _orders.add(order);
    notifyListeners();
  }

  bool cancelOrder(int orderId) {
    final index = _orders.indexWhere(
      (order) => order.id == orderId,
    );

    if (index == -1) return false;

    if (_orders[index].status != OrderStatus.preparing) {
      return false;
    }

    _orders.removeAt(index);
    notifyListeners();
    return true;
  }
}