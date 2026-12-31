import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/orders_provider.dart';
import '../models/borrow_order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;
    final activeOrders = orders
        .where((order) => order.status != OrderStatus.received)
        .toList();
    final archivedOrders = orders
        .where((order) => order.status == OrderStatus.received)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('طلباتي'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الطلبات الحالية'),
              Tab(text: 'أرشيف الاستعارات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ordersList(context, activeOrders, emptyText: 'لا توجد طلبات حالياً'),
            _ordersList(context, archivedOrders,
                emptyText: 'لا توجد استعارات مكتملة في الأرشيف'),
          ],
        ),
      ),
    );
  }

  Widget _ordersList(
    BuildContext context,
    List<BorrowOrder> orders, {
    required String emptyText,
  }) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined,
                size: 70, color: Colors.grey),
            const SizedBox(height: 12),
            Text(emptyText),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final totalBooks = order.items.fold<int>(
          0,
          (total, item) => total + item.quantity,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            onTap: () => _showOrderDetails(context, order),
            leading: const Icon(Icons.receipt_long, size: 35),
            title: Text(
              'طلبية رقم ${order.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'عدد الكتب: $totalBooks\n'
              'تاريخ الطلب: ${_formatDate(order.orderDate)}\n'
              'الحالة: ${_statusText(order.status)}',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }

  void _showOrderDetails(BuildContext context, BorrowOrder order) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('تفاصيل الطلبية رقم ${order.id}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detail('تاريخ الطلب', _formatDate(order.orderDate)),
                _detail('الحالة', _statusText(order.status)),
                _detail('عنوان التسليم', order.deliveryAddress),
                const Divider(),
                const Text(
                  'الكتب الموجودة في الطلبية:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...order.items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${item.book.title}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        _detail('المؤلف', item.book.author),
                        _detail('التصنيف', item.book.category),
                        _detail('الكمية', item.quantity.toString()),
                        _detail('موعد الإرجاع', _formatDate(item.returnDate)),
                        if (index != order.items.length - 1) const Divider(),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            if (order.status == OrderStatus.shipped)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  final success = context
                      .read<OrdersProvider>()
                      .confirmReceived(order.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'تم تأكيد الاستلام ونقل الطلبية إلى الأرشيف'
                          : 'تعذر تأكيد الاستلام'),
                    ),
                  );
                },
                child: const Text('تأكيد الاستلام'),
              ),
            if (order.status == OrderStatus.preparing)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  final success =
                      context.read<OrdersProvider>().cancelOrder(order.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'تم إلغاء الطلبية بنجاح'
                          : 'تعذر إلغاء الطلبية'),
                    ),
                  );
                },
                child: const Text('إلغاء الطلبية',
                    style: TextStyle(color: Colors.red)),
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
      padding: const EdgeInsets.only(bottom: 6),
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
