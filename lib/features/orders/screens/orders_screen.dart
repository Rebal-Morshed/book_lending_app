import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/orders_provider.dart';
import '../models/borrow_order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        centerTitle: true,
      ),
      body: orders.orders.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('لا توجد طلبات حالياً'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.orders.length,
              itemBuilder: (context, index) {
                final order = orders.orders[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () {
                      _showOrderDetails(context, order);
                    },
                    leading: const Icon(
                      Icons.menu_book,
                      size: 35,
                    ),
                    title: Text(
                      order.book.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'المؤلف: ${order.book.author}\n'
                      'تاريخ الطلب: '
                      '${order.orderDate.day}/'
                      '${order.orderDate.month}/'
                      '${order.orderDate.year}\n'
                      'الحالة: ${_statusText(order.status)}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showOrderDetails(
    BuildContext context,
    BorrowOrder order,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تفاصيل الطلب'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detail('رقم الطلب', order.id.toString()),
              _detail('اسم الكتاب', order.book.title),
              _detail('المؤلف', order.book.author),
              _detail('التصنيف', order.book.category),
              _detail(
                'تاريخ الطلب',
                '${order.orderDate.day}/'
                '${order.orderDate.month}/'
                '${order.orderDate.year}',
              ),
              _detail(
                'موعد الإرجاع',
                '${order.returnDate.day}/'
                '${order.returnDate.month}/'
                '${order.returnDate.year}',
              ),
              _detail(
                'الحالة',
                _statusText(order.status),
              ),
            ],
          ),
          actions: [
            if (order.status == OrderStatus.preparing)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  final success = context
                      .read<OrdersProvider>()
                      .cancelOrder(order.id);
                       ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'تم إلغاء الطلب بنجاح'
                            : 'تعذر إلغاء الطلب',
                      ),
                    ),
                  );
                },
                child: const Text(
                  'إلغاء الطلب',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Widget _detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text('$title: $value'),
    );
  }

  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return 'قيد التحضير';
      case OrderStatus.shipped:
        return 'تم الإرسال';
      case OrderStatus.received:
        return 'مستلمة';
    }
  }
}