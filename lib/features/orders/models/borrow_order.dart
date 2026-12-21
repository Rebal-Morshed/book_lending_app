import '../../books/models/book.dart';

enum OrderStatus {
  preparing,
  shipped,
  received,
}

class BorrowOrder {
  final int id;
  final Book book;
  final DateTime orderDate;
  final DateTime returnDate;
  final OrderStatus status;

  const BorrowOrder({
    required this.id,
    required this.book,
    required this.orderDate,
    required this.returnDate,
    required this.status,
  });
}