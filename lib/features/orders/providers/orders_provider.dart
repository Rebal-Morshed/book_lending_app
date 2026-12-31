import 'package:flutter/material.dart';
import '../models/borrow_order.dart';

class OrdersProvider extends ChangeNotifier {
  final List<BorrowOrder> _orders = [];

  List<BorrowOrder> get orders => List.unmodifiable(_orders);

  int _nextOrderId = 1;

  void addOrder(
    List<BorrowOrderItem> items, {
    required String deliveryAddress,
  }) {
    if (items.isEmpty) return;

    final order = BorrowOrder(
      id: _nextOrderId++,
      items: List.unmodifiable(items),
      orderDate: DateTime.now(),
      deliveryAddress: deliveryAddress,
      status: OrderStatus.preparing,
    );

    _orders.add(order);
    notifyListeners();
  }

  bool confirmReceived(int orderId) {
    final index = _orders.indexWhere(
      (order) => order.id == orderId,
    );

    if (index == -1) return false;

    final order = _orders[index];
    if (order.status != OrderStatus.shipped) return false;

    _orders[index] = BorrowOrder(
      id: order.id,
      items: order.items,
      orderDate: order.orderDate,
      deliveryAddress: order.deliveryAddress,
      status: OrderStatus.received,
    );

    notifyListeners();
    return true;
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