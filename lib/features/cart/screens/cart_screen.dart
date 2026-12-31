import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../../orders/models/borrow_order.dart';
import '../../orders/providers/orders_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _addressController = TextEditingController();

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _confirmOrder(CartProvider cart) {
    final address = _addressController.text.trim();

    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال عنوان التسليم')),
      );
      return;
    }

    final orderItems = cart.items.map((item) {
      return BorrowOrderItem(
        book: item.book,
        quantity: item.quantity,
        returnDate: item.returnDate!,
      );
    }).toList();

    context.read<OrdersProvider>().addOrder(
      orderItems,
      deliveryAddress: address,
    );

    cart.clearCart();
    _addressController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إنشاء الطلبية بنجاح'),
      ),
    );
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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...cart.items.map((item) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.menu_book, size: 35),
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
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      cart.decreaseQuantity(item.book.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () {
                                    final success = cart.addBook(item.book);
                                    if (!success) {
                                      ScaffoldMessenger.of(context).showSnackBar(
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
                                  onPressed: () => cart.removeBook(item.book.id),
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
                                icon: const Icon(Icons.calendar_month),
                                label: const Text('اختيار الموعد'),
                                onPressed: () async {
                                  final selectedDate = await showDatePicker(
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
                                    cart.setReturnDate(item.book.id, selectedDate);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const Text(
                  'عنوان التسليم',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _addressController,
                  minLines: 2,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'مثال: المحافظة، المنطقة، الشارع، البناء...',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('تأكيد الطلبية'),
                    onPressed: allDatesSelected
                        ? () => _confirmOrder(cart)
                        : null,
                  ),
                ),
              ],
            ),
    );
  }
}
