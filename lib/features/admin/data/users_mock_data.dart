import '../models/user_model.dart';
import '../models/order_model.dart';

import 'orders_mock_data.dart';

class UsersMockData {
  // Temporary borrowing duration for local development
  static const int mockLoanDurationDays = 14;

  // Temporary user identifiers for mock data
  static final Map<String, int> _userIds = {};

  // Build users from the shared order records
  static List<AdminUserModel> get users {
    final groupedOrders = <String, List<OrderModel>>{};

    for (final order in OrdersMockData.orders) {
      groupedOrders
          .putIfAbsent(order.borrowerName, () => [])
          .add(order);
    }

    final result = <AdminUserModel>[];

    for (final entry in groupedOrders.entries) {
      final name = entry.key;
      final orders = entry.value;

      final userId = _userIds.putIfAbsent(
        name,
        () => _userIds.length + 1,
      );

      final records = <UserBorrowingRecord>[];

      for (final order in orders) {
        // Temporary due date based on order creation
        final dueDate = order.createdAt.add(
          const Duration(days: mockLoanDurationDays),
        );

        for (final item in order.items) {
          records.add(
            UserBorrowingRecord(
              orderNumber: order.orderNumber,
              bookTitle: item.bookTitle,
              quantity: item.quantity,
              requestedAt: order.createdAt,
              dueDate: dueDate,
              status: order.status,

              // Read actual return date from shared order
              returnedAt: order.isReturned
                  ? order.returnedAt
                  : null,
            ),
          );
        }
      }

      // Display latest borrowing records first
      records.sort(
        (a, b) => b.requestedAt.compareTo(a.requestedAt),
      );

      result.add(
        AdminUserModel(
          id: userId,
          name: name,
          borrowingHistory: List.unmodifiable(records),
        ),
      );
    }

    // Sort users alphabetically
    result.sort(
      (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
    );

    return List.unmodifiable(result);
  }

  // Total registered mock borrowers
  static int get totalUsers => users.length;

  // Users with currently borrowed books
  static int get activeBorrowers {
    return users.where(
      (user) => user.hasActiveBorrowings,
    ).length;
  }

  // Users with overdue books
  static int get overdueUsers {
    return users.where(
      (user) => user.hasOverdueBooks,
    ).length;
  }

  // Total currently borrowed copies
  static int get borrowedBooks {
    return users.fold(
      0,
      (total, user) => total + user.borrowedBooksCount,
    );
  }
}