import '../../books/models/book.dart';

enum OrderStatus {
  preparing,
  shipped,
  received,
}

// يمثل كتاباً واحداً ضمن الطلبية
class BorrowOrderItem {
  final Book book;
  final int quantity;
  final DateTime returnDate;

  const BorrowOrderItem({
    required this.book,
    required this.quantity,
    required this.returnDate,
  });
}

// يمثل الطلبية كاملة
class BorrowOrder {
  final int id;
  final List<BorrowOrderItem> items;
  final DateTime orderDate;
  final String deliveryAddress;
  final OrderStatus status;

  const BorrowOrder({
    required this.id,
    required this.items,
    required this.orderDate,
    required this.deliveryAddress,
    required this.status,
  });
}