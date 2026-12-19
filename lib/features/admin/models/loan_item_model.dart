
class LoanItemModel {
  final int bookId;
  final String bookTitle;
  final String authorName;
  final int quantity;
  final double unitPrice;

  const LoanItemModel({
    required this.bookId,
    required this.bookTitle,
    required this.authorName,
    required this.quantity,
    required this.unitPrice,
  });

  // Calculate total item price
  double get totalPrice => quantity * unitPrice;
}
