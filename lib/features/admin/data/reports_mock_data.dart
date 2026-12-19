
import '../models/order_model.dart';
import 'orders_mock_data.dart';

// Book borrowing statistics
class BookBorrowingStat {
  final int bookId;
  final String title;
  final String authorName;
  final int quantity;

  const BookBorrowingStat({
    required this.bookId,
    required this.title,
    required this.authorName,
    required this.quantity,
  });
}

// Activity statistics for a date interval
class ReportActivityPoint {
  final DateTime date;
  final String label;
  final int ordersCount;
  final double collected;
  final double outstanding;

  const ReportActivityPoint({
    required this.date,
    required this.label,
    required this.ordersCount,
    required this.collected,
    required this.outstanding,
  });

  double get totalAmount => collected + outstanding;
}

class ReportsMockData {
  // Filter orders by inclusive date range
  static List<OrderModel> getOrdersByDate({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final endExclusive = DateTime(
      endDate.year,
      endDate.month,
      endDate.day + 1,
    );

    final orders = OrdersMockData.orders.where((order) {
      return !order.createdAt.isBefore(start) &&
          order.createdAt.isBefore(endExclusive);
    }).toList();

    orders.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return orders;
  }

  // Total requested book copies
  static int totalBooks(List<OrderModel> orders) {
    return orders.fold<int>(
      0,
      (total, order) => total + order.booksCount,
    );
  }

  // Count orders by status
  static int countByStatus(
    List<OrderModel> orders,
    OrderStatus status,
  ) {
    return orders.where(
      (order) => order.status == status,
    ).length;
  }

  // Count active orders
  static int activeOrders(List<OrderModel> orders) {
    return orders.where(
      (order) => order.isActive,
    ).length;
  }

  // Count currently borrowed books
  static int borrowedBooks(List<OrderModel> orders) {
    return totalBooks(
      orders.where((order) {
        return order.status == OrderStatus.sent ||
            order.status == OrderStatus.received;
      }).toList(),
    );
  }

  // Count returned book copies
  static int returnedBooks(List<OrderModel> orders) {
    return totalBooks(
      orders.where(
        (order) => order.status == OrderStatus.returned,
      ).toList(),
    );
  }

  // Total order amounts
  static double totalAmount(List<OrderModel> orders) {
    return orders.fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Total paid amounts
  static double collectedAmount(List<OrderModel> orders) {
    return orders.where(
      (order) => order.paymentStatus == PaymentStatus.paid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Total unpaid amounts
  static double outstandingAmount(List<OrderModel> orders) {
    return orders.where(
      (order) => order.paymentStatus == PaymentStatus.unpaid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Count paid orders
  static int paidOrders(List<OrderModel> orders) {
    return orders.where(
      (order) => order.paymentStatus == PaymentStatus.paid,
    ).length;
  }

  // Count unpaid orders
  static int unpaidOrders(List<OrderModel> orders) {
    return orders.where(
      (order) => order.paymentStatus == PaymentStatus.unpaid,
    ).length;
  }

  // Payment collection percentage
  static double collectionRate(List<OrderModel> orders) {
    final total = totalAmount(orders);

    if (total == 0) {
      return 0;
    }

    return collectedAmount(orders) / total * 100;
  }

  // Calculate most requested books
  static List<BookBorrowingStat> mostRequestedBooks(
    List<OrderModel> orders, {
    int limit = 5,
  }) {
    final statistics = <int, BookBorrowingStat>{};

    for (final order in orders) {
      for (final item in order.items) {
        final existing = statistics[item.bookId];

        statistics[item.bookId] = BookBorrowingStat(
          bookId: item.bookId,
          title: item.bookTitle,
          authorName: item.authorName,
          quantity:
              (existing?.quantity ?? 0) + item.quantity,
        );
      }
    }

    final result = statistics.values.toList();

    result.sort((a, b) {
      final comparison =
          b.quantity.compareTo(a.quantity);

      if (comparison != 0) {
        return comparison;
      }

      return a.title.compareTo(b.title);
    });

    return result.take(limit).toList();
  }

  // Group borrowing requests by creation date
  static Map<DateTime, int> borrowingActivity(
    List<OrderModel> orders,
  ) {
    final activity = <DateTime, int>{};

    for (final order in orders) {
      final date = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );

      activity.update(
        date,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    final dates = activity.keys.toList()..sort();

    return {
      for (final date in dates)
        date: activity[date]!,
    };
  }

  // Build activity intervals for the selected period
  static List<ReportActivityPoint> activityPoints({
    required List<OrderModel> orders,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final endExclusive = DateTime(
      endDate.year,
      endDate.month,
      endDate.day + 1,
    );

    if (!start.isBefore(endExclusive)) {
      return [];
    }

    final days = DateTime.utc(
      endDate.year,
      endDate.month,
      endDate.day,
    ).difference(
      DateTime.utc(
        startDate.year,
        startDate.month,
        startDate.day,
      ),
    ).inDays + 1;

    final points = <ReportActivityPoint>[];

    DateTime cursor = start;

    while (cursor.isBefore(endExclusive)) {
      DateTime next;
      String label;

      // Daily intervals
      if (days <= 31) {
        next = DateTime(
          cursor.year,
          cursor.month,
          cursor.day + 1,
        );

        label = _shortDate(cursor);

      // Weekly intervals
      } else if (days <= 120) {
        next = DateTime(
          cursor.year,
          cursor.month,
          cursor.day + 7,
        );

        label = _shortDate(cursor);

      // Monthly intervals
      } else {
        next = DateTime(
          cursor.year,
          cursor.month + 1,
          1,
        );

        label =
            '${cursor.month.toString().padLeft(2, '0')}'
            '/${cursor.year}';
      }

      // Keep the last interval inside the selected range
      if (next.isAfter(endExclusive)) {
        next = endExclusive;
      }

      final intervalOrders = orders.where((order) {
        return !order.createdAt.isBefore(cursor) &&
            order.createdAt.isBefore(next);
      }).toList();

      points.add(
        ReportActivityPoint(
          date: cursor,
          label: label,
          ordersCount: intervalOrders.length,
          collected: collectedAmount(intervalOrders),
          outstanding: outstandingAmount(intervalOrders),
        ),
      );

      cursor = next;
    }

    return points;
  }

  // Format chart date labels
  static String _shortDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month';
  }
}
