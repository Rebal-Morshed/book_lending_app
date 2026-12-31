import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/mock_books.dart';
import 'package:book_lending_app/core/constants/app_routes.dart';
import 'package:book_lending_app/core/localization/locale_provider.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';

class BorrowerHomeScreen extends StatefulWidget {
  const BorrowerHomeScreen({super.key});

  @override
  State<BorrowerHomeScreen> createState() =>
      _BorrowerHomeScreenState();
}

class _BorrowerHomeScreenState extends State<BorrowerHomeScreen> {
  String selectedCategory = 'الكل';

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.logout();

    if (!mounted || success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          authErrorText(
            AppLocalizations.of(context)!,
            auth.error,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final filteredBooks = selectedCategory == 'الكل'
    ? mockBooks
    : mockBooks
        .where((book) => book.category == selectedCategory)
        .toList();

    final categories = [
      'الكل',
      'روايات',
      'تاريخ',
      'علوم',
      'تطوير ذات',
    ];

    return Scaffold(
      appBar: AppBar(
  title: Text(l10n.appTitle),
  actions: [
    IconButton(
      icon: const Icon(Icons.language),
      tooltip: l10n.language,
      onPressed: () =>
          context.read<LocaleProvider>().toggle(),
    ),
    IconButton(
      icon: const Icon(Icons.favorite_border),
      tooltip: 'المفضلة',
      onPressed: () => context.push(AppRoutes.favorites),
    ),
    IconButton(
    icon: const Icon(Icons.receipt_long_outlined),
    tooltip: 'طلباتي',
    onPressed: () => context.push(AppRoutes.myOrders),
    ),
    // زر الطلبية الجديد
    IconButton(
      icon: const Icon(Icons.shopping_cart_outlined),
      tooltip: 'طلبيتي',
      onPressed: () => context.push(AppRoutes.checkout),
    ),

    IconButton(
      icon: const Icon(Icons.logout),
      tooltip: l10n.logout,
      onPressed: auth.isLoading ? null : _confirmLogout,
    ),
  ],
),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'التصنيفات',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return ChoiceChip(
                    label: Text(categories[index]),
                    selected: selectedCategory == categories[index],
                    onSelected: (selected) {
                    setState(() {
                    selectedCategory = categories[index];
                    });
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            readOnly: true,
            onTap: () => context.push(AppRoutes.search),
            decoration: InputDecoration(
              hintText: 'ابحث عن كتاب أو تصنيف...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: const Icon(Icons.tune),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 28),
          Text(
            'الكتب المتاحة',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 12),

          ...filteredBooks.map(
  (book) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      onTap: () {
      context.push(
      AppRoutes.bookDetails.replaceFirst(':id', book.id.toString()),
      extra: book,
      );
      },
      contentPadding: const EdgeInsets.all(12),
      leading: CircleAvatar(
        backgroundColor:
            Theme.of(context).colorScheme.primaryContainer,
        child: const Icon(Icons.menu_book),
      ),
      title: Text(
        book.title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('المؤلف: ${book.author}'),
            Text('التصنيف: ${book.category}'),
            Text('النسخ المتاحة: ${book.availableCopies}'),
                    ],
                  ),
                ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ),
          ),         
        ],
      ),
    );
  }
}