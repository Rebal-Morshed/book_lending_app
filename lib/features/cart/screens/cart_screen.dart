import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../../orders/providers/orders_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final allDatesSelected = cart.items.every(
      (item) => item.returnDate != null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبيتي'),
        centerTitle: true,
      ),
      body: cart.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'الطلبية فارغة حالياً',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.menu_book,
                                  size: 35,
                                ),
                                title: Text(
                                  item.book.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'المؤلف: ${item.book.author}\n'
                                  'الكمية: ${item.quantity}',
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      onPressed: () {
                                        cart.decreaseQuantity(
                                          item.book.id,
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                      onPressed: () {
                                        final success =
                                            cart.addBook(item.book);

                                        if (!success) {
                                          ScaffoldMessenger.of(context)
                                             .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'عذراً، لا توجد نسخ إضافية متاحة من هذا الكتاب',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        cart.removeBook(item.book.id);
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(),

                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.returnDate == null
                                          ? 'لم يتم تحديد موعد الإرجاع'
                                          : 'موعد الإرجاع: ${formatDate(item.returnDate!)}',
                                    ),
                                  ),
                                  TextButton.icon(
                                    icon: const Icon(
                                      Icons.calendar_month,
                                    ),
                                    label: const Text('اختيار الموعد'),
                                    onPressed: () async {
                                      final selectedDate =
                                          await showDatePicker(
                                        context: context,
                                        initialDate: item.returnDate ??
                                            DateTime.now().add(
                                              const Duration(days: 1),
                                            ),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(
                                          const Duration(days: 365),
                                        ),
                                      );

                                      if (selectedDate != null) {
                                        cart.setReturnDate(
                                          item.book.id,
                                          selectedDate,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text('تأكيد الطلبية'),
                      onPressed: allDatesSelected
                          ? () {
                              final orders =
                                  context.read<OrdersProvider>();
                              final items = [...cart.items];
                                for (final item in items) {
                                for (int i = 0;
                                    i < item.quantity;
                                    i++) {
                                      orders.addOrder(
                                      item.book.id,
                                      item.returnDate!,
                                  );
                                }
                              }

                              cart.clearCart();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'تم إرسال طلبات الاستعارة بنجاح',
                                  ),
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}