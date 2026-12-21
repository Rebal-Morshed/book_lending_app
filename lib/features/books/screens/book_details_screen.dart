import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/features/cart/providers/cart_provider.dart';
import '../models/book.dart';
import 'package:book_lending_app/features/favorites/providers/favorites_provider.dart';

class BookDetailsScreen extends StatelessWidget {
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('تفاصيل الكتاب'),
  centerTitle: true,
  actions: [
    Consumer<FavoritesProvider>(
      builder: (context, favorites, child) {
        final isFavorite = favorites.isFavorite(book.id);

        return IconButton(
          onPressed: () {
            favorites.toggleFavorite(book);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isFavorite
                      ? 'تمت إزالة الكتاب من المفضلة'
                      : 'تمت إضافة الكتاب إلى المفضلة',
                ),
              ),
            );
          },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 130,
              height: 170,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.menu_book,
                size: 75,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            book.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 20),

          _info('المؤلف', book.author),
          _info('التصنيف', book.category),
          _info('النسخ المتاحة', book.availableCopies.toString()),

          const SizedBox(height: 24),

          Text(
            'وصف الكتاب',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 10),

          Text(
            book.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 32),

          FilledButton.icon(
          onPressed: book.availableCopies > 0 ? () {
          final added =
          context.read<CartProvider>().addBook(book);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                added
                    ? 'تمت إضافة الكتاب إلى الطلبية'
                    : 'لا توجد نسخ إضافية متاحة',
              ),
            ),
          );
        }
      : null,
        icon: const Icon(Icons.add_shopping_cart),
        label: Text(
        book.availableCopies > 0
        ? 'إضافة إلى الطلبية'
        : 'الكتاب غير متاح حالياً',
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}