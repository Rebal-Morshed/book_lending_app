import 'loan_item_model.dart';

// Order lifecycle statuses
enum OrderStatus {
  preparing,
  sent,
  received,
  returned,
}

// Payment statuses
enum PaymentStatus {
  unpaid,
  paid,
}

// Order status display labels
extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.preparing:
        return 'Preparing';

      case OrderStatus.sent:
        return 'Sent';

      case OrderStatus.received:
        return 'Received';

      case OrderStatus.returned:
        return 'Returned';
    }
  }

  // Get the next order status
  OrderStatus? get nextStatus {
    final index = OrderStatus.values.indexOf(this);

    if (index >= OrderStatus.values.length - 1) {
      return null;
    }

    return OrderStatus.values[index + 1];
  }

  // Get the previous order status
  OrderStatus? get previousStatus {
    final index = OrderStatus.values.indexOf(this);

    if (index <= 0) {
      return null;
    }

    return OrderStatus.values[index - 1];
  }
}

// Payment status display labels
extension PaymentStatusExtension on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'Unpaid';

      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}

class OrderModel {
  final int id;
  final String borrowerName;

  final OrderStatus status;
  final PaymentStatus paymentStatus;

  final DateTime createdAt;

  // Actual order return date
  final DateTime? returnedAt;

  // Books included in the order
  final List<LoanItemModel> items;

  // Support existing order data
  final int _booksCount;

  const OrderModel({
    required this.id,
    required this.borrowerName,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    this.returnedAt,
    this.items = const [],
    int booksCount = 0,
    // ignore: prefer_initializing_formals
  }) : _booksCount = booksCount;

  // Formatted order number
  String get orderNumber {
    return '#ORD-${id.toString().padLeft(3, '0')}';
  }

  // Calculate total quantity of ordered books
  int get booksCount {
    if (items.isEmpty) {
      return _booksCount;
    }

    return items.fold<int>(
      0,
      (total, item) => total + item.quantity,
    );
  }

  // Number of different book titles
  int get uniqueBooksCount => items.length;

  // Calculate total order amount
  double get totalAmount {
    return items.fold<double>(
      0,
      (total, item) => total + item.totalPrice,
    );
  }

  // Check if the order has been returned
  bool get isReturned {
    return status == OrderStatus.returned;
  }

  // Check whether the order is still active
  bool get isActive {
    return status != OrderStatus.returned;
  }

  // Create an updated order
  OrderModel copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? returnedAt,
    bool clearReturnedAt = false,
  }) {
    return OrderModel(
      id: id,
      borrowerName: borrowerName,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt,

      // Preserve or clear the actual return date
      returnedAt: clearReturnedAt
          ? null
          : returnedAt ?? this.returnedAt,

      items: items,
      booksCount: _booksCount,
    );
  }
}