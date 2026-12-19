import '../models/order_model.dart';
import '../models/loan_item_model.dart';

class OrdersMockData {
  // Shared borrowing orders
  static final List<OrderModel> orders = [
    OrderModel(
      id: 105,
      borrowerName: 'Ahmad Ali',
      status: OrderStatus.preparing,
      paymentStatus: PaymentStatus.unpaid,
      createdAt: DateTime(2026, 12, 12, 10, 30),
      items: const [
        LoanItemModel(
          bookId: 1,
          bookTitle: 'Clean Code',
          authorName: 'Robert C. Martin',
          quantity: 2,
          unitPrice: 15,
        ),
        LoanItemModel(
          bookId: 2,
          bookTitle: 'Atomic Habits',
          authorName: 'James Clear',
          quantity: 1,
          unitPrice: 10,
        ),
      ],
    ),

    OrderModel(
      id: 104,
      borrowerName: 'Sara Omar',
      status: OrderStatus.sent,
      paymentStatus: PaymentStatus.paid,
      createdAt: DateTime(2026, 12, 11),
      items: const [
        LoanItemModel(
          bookId: 3,
          bookTitle: 'The Psychology of Money',
          authorName: 'Morgan Housel',
          quantity: 1,
          unitPrice: 12,
        ),
        LoanItemModel(
          bookId: 5,
          bookTitle: '1984',
          authorName: 'George Orwell',
          quantity: 1,
          unitPrice: 8,
        ),
      ],
    ),

    OrderModel(
      id: 103,
      borrowerName: 'Omar Khaled',
      status: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
      createdAt: DateTime(2026, 12, 10),
      items: const [
        LoanItemModel(
          bookId: 4,
          bookTitle: 'The Pragmatic Programmer',
          authorName: 'David Thomas',
          quantity: 1,
          unitPrice: 20,
        ),
      ],
    ),

    OrderModel(
      id: 102,
      borrowerName: 'Lina Hassan',
      status: OrderStatus.preparing,
      paymentStatus: PaymentStatus.unpaid,
      createdAt: DateTime(2026, 12, 9),
      items: const [
        LoanItemModel(
          bookId: 2,
          bookTitle: 'Atomic Habits',
          authorName: 'James Clear',
          quantity: 2,
          unitPrice: 10,
        ),
        LoanItemModel(
          bookId: 5,
          bookTitle: '1984',
          authorName: 'George Orwell',
          quantity: 2,
          unitPrice: 8,
        ),
      ],
    ),

    OrderModel(
      id: 101,
      borrowerName: 'Mohammad Ahmad',
      status: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
      createdAt: DateTime(2026, 12, 8),
      items: const [
        LoanItemModel(
          bookId: 1,
          bookTitle: 'Clean Code',
          authorName: 'Robert C. Martin',
          quantity: 2,
          unitPrice: 15,
        ),
      ],
    ),

    OrderModel(
      id: 100,
      borrowerName: 'Khaled Ibrahim',
      status: OrderStatus.sent,
      paymentStatus: PaymentStatus.paid,
      createdAt: DateTime(2026, 12, 7),
      items: const [
        LoanItemModel(
          bookId: 2,
          bookTitle: 'Atomic Habits',
          authorName: 'James Clear',
          quantity: 1,
          unitPrice: 10,
        ),
        LoanItemModel(
          bookId: 3,
          bookTitle: 'The Psychology of Money',
          authorName: 'Morgan Housel',
          quantity: 1,
          unitPrice: 12,
        ),
      ],
    ),

    OrderModel(
      id: 99,
      borrowerName: 'Rama Ahmad',
      status: OrderStatus.preparing,
      paymentStatus: PaymentStatus.unpaid,
      createdAt: DateTime(2026, 12, 6),
      items: const [
        LoanItemModel(
          bookId: 1,
          bookTitle: 'Clean Code',
          authorName: 'Robert C. Martin',
          quantity: 1,
          unitPrice: 15,
        ),
        LoanItemModel(
          bookId: 5,
          bookTitle: '1984',
          authorName: 'George Orwell',
          quantity: 2,
          unitPrice: 8,
        ),
      ],
    ),

    OrderModel(
      id: 98,
      borrowerName: 'Yazan Omar',
      status: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
      createdAt: DateTime(2026, 12, 5),
      items: const [
        LoanItemModel(
          bookId: 3,
          bookTitle: 'The Psychology of Money',
          authorName: 'Morgan Housel',
          quantity: 1,
          unitPrice: 12,
        ),
      ],
    ),
  ];

  // Update order status
  static bool updateOrderStatus(
    int orderId,
    OrderStatus newStatus,
  ) {
    final index = orders.indexWhere(
      (order) => order.id == orderId,
    );

    if (index == -1) {
      return false;
    }

    final currentOrder = orders[index];

    // Only allow adjacent status transitions
    final isAllowed =
        newStatus == currentOrder.status.nextStatus ||
        newStatus == currentOrder.status.previousStatus;

    if (!isAllowed) {
      return false;
    }

    // Record actual return date
    if (newStatus == OrderStatus.returned) {
      orders[index] = currentOrder.copyWith(
        status: newStatus,
        returnedAt: DateTime.now(),
      );

      return true;
    }

    // Clear return date when correcting returned status
    if (currentOrder.status == OrderStatus.returned) {
      orders[index] = currentOrder.copyWith(
        status: newStatus,
        clearReturnedAt: true,
      );

      return true;
    }

    // Update other order statuses
    orders[index] = currentOrder.copyWith(
      status: newStatus,
    );

    return true;
  }

  // Update order payment status
  static bool updatePaymentStatus(
    int orderId,
    PaymentStatus newStatus,
  ) {
    final index = orders.indexWhere(
      (order) => order.id == orderId,
    );

    if (index == -1) {
      return false;
    }

    orders[index] = orders[index].copyWith(
      paymentStatus: newStatus,
    );

    return true;
  }

  // Get order by identifier
  static OrderModel? getOrderById(int orderId) {
    for (final order in orders) {
      if (order.id == orderId) {
        return order;
      }
    }

    return null;
  }
}