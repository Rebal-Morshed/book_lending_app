import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        centerTitle: true,
      ),
      body: favorites.favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('لا توجد كتب في المفضلة حالياً'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.favorites.length,
              itemBuilder: (context, index) {
                final book = favorites.favorites[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.menu_book,
                      size: 35,
                    ),
                    title: Text(book.title),
                    subtitle: Text(
                      '${book.author} - ${book.category}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        favorites.toggleFavorite(book);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}