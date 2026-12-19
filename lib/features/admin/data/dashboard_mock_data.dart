
import '../models/order_model.dart';

import 'books_mock_data.dart';
import 'orders_mock_data.dart';

class DashboardMockData {
  // Shared orders source
  static List<OrderModel> get _orders {
    return OrdersMockData.orders;
  }

  // Total book titles
  static int get totalBooks {
    return BooksMockData.books.length;
  }

  // Total borrowing orders
  static int get totalOrders {
    return _orders.length;
  }

  // Orders that have not been returned
  static int get activeOrders {
    return _orders.where(
      (order) => order.isActive,
    ).length;
  }

  // Preparing orders
  static int get preparingOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.preparing,
    ).length;
  }

  // Sent orders
  static int get sentOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.sent,
    ).length;
  }

  // Received orders
  static int get receivedOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.received,
    ).length;
  }

  // Returned orders
  static int get returnedOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.returned,
    ).length;
  }

  // Books currently outside the library
  static int get borrowedBooks {
    return _orders.where((order) {
      return order.status == OrderStatus.sent ||
          order.status == OrderStatus.received;
    }).fold<int>(
      0,
      (total, order) => total + order.booksCount,
    );
  }

  // Number of paid orders
  static int get paidOrders {
    return _orders.where(
      (order) =>
          order.paymentStatus == PaymentStatus.paid,
    ).length;
  }

  // Number of unpaid orders
  static int get unpaidOrders {
    return _orders.where(
      (order) =>
          order.paymentStatus == PaymentStatus.unpaid,
    ).length;
  }

  // Total amount of paid orders
  static double get collectedAmount {
    return _orders.where(
      (order) =>
          order.paymentStatus == PaymentStatus.paid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Total amount of unpaid orders
  static double get outstandingAmount {
    return _orders.where(
      (order) =>
          order.paymentStatus == PaymentStatus.unpaid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Recent orders sorted by creation date
  static List<OrderModel> get recentOrders {
    final sorted = List<OrderModel>.of(_orders);

    sorted.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return sorted.take(5).toList();
  }

  // Borrowing requests during the latest mock week
  static Map<String, int> get weeklyBorrowing {
    final result = <String, int>{
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    };

    if (_orders.isEmpty) {
      return result;
    }

    final latest = _orders
        .map((order) => order.createdAt)
        .reduce(
          (a, b) => a.isAfter(b) ? a : b,
        );

    final end = DateTime(
      latest.year,
      latest.month,
      latest.day,
    );

    final start = DateTime(
      end.year,
      end.month,
      end.day - 6,
    );

    final endExclusive = DateTime(
      end.year,
      end.month,
      end.day + 1,
    );

    final days = result.keys.toList();

    for (final order in _orders) {
      if (order.createdAt.isBefore(start) ||
          !order.createdAt.isBefore(endExclusive)) {
        continue;
      }

      final day = days[order.createdAt.weekday - 1];

      result[day] =
          result[day]! + order.booksCount;
    }

    return result;
  }
}
