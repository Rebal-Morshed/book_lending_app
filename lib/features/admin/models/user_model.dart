import 'order_model.dart';

// Individual borrowing record
class UserBorrowingRecord {
  final String orderNumber;
  final String bookTitle;
  final int quantity;
  final DateTime requestedAt;
  final DateTime? dueDate;
  final DateTime? returnedAt;
  final OrderStatus status;

  const UserBorrowingRecord({
    required this.orderNumber,
    required this.bookTitle,
    required this.quantity,
    required this.requestedAt,
    required this.status,
    this.dueDate,
    this.returnedAt,
  });

  // Check whether books are currently loaned out
  bool get isActive {
    return status == OrderStatus.sent ||
        status == OrderStatus.received;
  }

  bool get isReturned {
    return status == OrderStatus.returned;
  }

  // Compare calendar dates without time components
  bool get isOverdue {
    if (!isActive || dueDate == null) {
      return false;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final due = DateTime(
      dueDate!.year,
      dueDate!.month,
      dueDate!.day,
    );

    return today.isAfter(due);
  }
}

// Library user model
class AdminUserModel {
  final int id;
  final String name;
  final List<UserBorrowingRecord> borrowingHistory;

  const AdminUserModel({
    required this.id,
    required this.name,
    this.borrowingHistory = const [],
  });

  // Currently borrowed records
  List<UserBorrowingRecord> get activeBorrowings {
    return borrowingHistory
        .where((record) => record.isActive)
        .toList();
  }

  // Currently borrowed book copies
  int get borrowedBooksCount {
    return activeBorrowings.fold(
      0,
      (total, record) => total + record.quantity,
    );
  }

  // Previously returned book copies
  int get returnedBooksCount {
    return borrowingHistory
        .where((record) => record.isReturned)
        .fold(
          0,
          (total, record) => total + record.quantity,
        );
  }

  // Total overdue book copies
  int get overdueBooksCount {
    return borrowingHistory
        .where((record) => record.isOverdue)
        .fold(
          0,
          (total, record) => total + record.quantity,
        );
  }

  bool get hasActiveBorrowings {
    return activeBorrowings.isNotEmpty;
  }

  bool get hasOverdueBooks {
    return overdueBooksCount > 0;
  }

  // Earliest expected return date
  DateTime? get nextReturnDate {
    DateTime? nearest;

    for (final record in activeBorrowings) {
      final date = record.dueDate;

      if (date == null) continue;

      if (nearest == null || date.isBefore(nearest)) {
        nearest = date;
      }
    }

    return nearest;
  }
}