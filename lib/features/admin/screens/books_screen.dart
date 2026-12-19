
import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/book_model.dart';

import '../data/books_mock_data.dart';
import '../data/admin_settings_data.dart';
import '../data/notifications_mock_data.dart';

import '../widgets/stat_card.dart';

import '../widgets/books/books_table.dart';
import '../widgets/books/books_toolbar.dart';
import '../widgets/books/add_book_dialog.dart';
import '../widgets/books/edit_book_dialog.dart';
import '../widgets/books/delete_book_dialog.dart';
import '../widgets/books/book_details_dialog.dart';

class BooksScreen extends StatefulWidget {
  final VoidCallback onBack;

  const BooksScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  // Translate books interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Shared books data
  final List<BookModel> _books = BooksMockData.books;

  // Available authors and categories
  final _authors = BooksMockData.authors;
  final _categories = BooksMockData.categories;

  // Shared notifications source
  final _notificationData = NotificationsMockData.instance;

  // Search and filter state
  String _searchQuery = '';
  int? _selectedCategoryId;
  String _stockFilter = 'all';

  int _toolbarVersion = 0;

  // Total book titles
  int get _totalTitles => _books.length;

  // Total available copies
  int get _availableCopies {
    return _books.fold<int>(
      0,
      (total, book) => total + book.stockQuantity,
    );
  }

  // Count out-of-stock titles
  int get _outOfStock {
    return _books.where(
      (book) => book.stockQuantity == 0,
    ).length;
  }

  // Filter books by search, category and stock status
  List<BookModel> get _filteredBooks {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _books.where((book) {
      // Search matching
      final matchesSearch =
          book.title.toLowerCase().contains(query) ||
          book.author.name.toLowerCase().contains(query) ||
          book.category.name.toLowerCase().contains(query);

      // Category matching
      final matchesCategory =
          _selectedCategoryId == null ||
          book.category.id == _selectedCategoryId;

      // Stock matching
      final bool matchesStock;

      switch (_stockFilter) {
        case 'available':
          matchesStock = book.stockQuantity > 0;
          break;

        case 'out_of_stock':
          matchesStock = book.stockQuantity == 0;
          break;

        default:
          matchesStock = true;
      }

      return matchesSearch &&
          matchesCategory &&
          matchesStock;
    }).toList();

    // Display newest books first
    filtered.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return filtered;
  }

  // Generate unique mock book identifier
  int _generateBookId() {
    int maxId = 0;

    for (final book in _books) {
      if (book.id > maxId) {
        maxId = book.id;
      }
    }

    return maxId + 1;
  }

  // Reset search and filters
  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedCategoryId = null;
      _stockFilter = 'all';
      _toolbarVersion++;
    });
  }

  // Refresh stock notifications after book changes
  void _synchronizeNotifications() {
    _notificationData.synchronize();
  }

  // Add new book
  Future<void> _showAddBookDialog() async {
    final result = await showDialog<BookModel>(
      context: context,

      builder: (context) {
        return AddBookDialog(
          authors: _authors,
          categories: _categories,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    // Assign a unique ID to the new book
    final newBook = BookModel(
      id: _generateBookId(),
      title: result.title,
      description: result.description,
      price: result.price,
      stockQuantity: result.stockQuantity,
      author: result.author,
      category: result.category,
      createdAt: DateTime.now(),
      images: result.images,
    );

    // Add book to shared data
    setState(() {
      _books.add(newBook);
    });

    // Update stock alerts immediately
    _synchronizeNotifications();

    _showMessage(
      _t(
        '"${newBook.title}" added successfully.',
        'تمت إضافة "${newBook.title}" بنجاح.',
      ),
    );
  }

  // Edit existing book
  Future<void> _showEditBookDialog(BookModel book) async {
    final result = await showDialog<BookModel>(
      context: context,

      builder: (context) {
        return EditBookDialog(
          book: book,
          authors: _authors,
          categories: _categories,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    final index = _books.indexWhere(
      (item) => item.id == book.id,
    );

    if (index == -1) {
      _showMessage(
        _t(
          'Book not found.',
          'الكتاب غير موجود.',
        ),
        isError: true,
      );

      return;
    }

    // Preserve original book identity
    final updatedBook = BookModel(
      id: book.id,
      title: result.title,
      description: result.description,
      price: result.price,
      stockQuantity: result.stockQuantity,
      author: result.author,
      category: result.category,
      createdAt: book.createdAt,
      images: book.images,
      updatedAt: DateTime.now(),
      deletedAt: book.deletedAt,
    );

    // Update shared book data
    setState(() {
      _books[index] = updatedBook;
    });

    // Update stock alerts immediately
    _synchronizeNotifications();

    _showMessage(
      _t(
        '"${updatedBook.title}" updated successfully.',
        'تم تعديل "${updatedBook.title}" بنجاح.',
      ),
    );
  }

  // Delete existing book
  Future<void> _showDeleteBookDialog(BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return DeleteBookDialog(book: book);
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    // Remove book from shared mock data
    setState(() {
      _books.removeWhere(
        (item) => item.id == book.id,
      );
    });

    // Remove related inventory alerts
    _synchronizeNotifications();

    _showMessage(
      _t(
        '"${book.title}" deleted successfully.',
        'تم حذف "${book.title}" بنجاح.',
      ),
    );
  }

  // Display book details
  Future<void> _showBookDetails(BookModel book) async {
    await showDialog<void>(
      context: context,

      builder: (context) {
        return BookDetailsDialog(book: book);
      },
    );
  }

  // Display feedback message
  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: isError
            ? AdminTheme.error
            : AdminTheme.primary,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Back to overview
          TextButton.icon(
            onPressed: widget.onBack,

            icon: const Icon(
              Icons.arrow_back_rounded,
            ),

            label: Text(
              _t(
                'Back to Overview',
                'العودة إلى النظرة العامة',
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Books page header
          _buildHeader(),

          const SizedBox(height: 32),

          // Book statistics
          _buildStatistics(),

          const SizedBox(height: 32),

          // Books table
          BooksTable(
            books: _filteredBooks,

            onViewDetails: _showBookDetails,
            onEdit: _showEditBookDialog,
            onDelete: _showDeleteBookDialog,

            // Search and filter controls
            toolbar: BooksToolbar(
              key: ValueKey(_toolbarVersion),

              categories: _categories,
              selectedCategoryId: _selectedCategoryId,
              stockFilter: _stockFilter,

              // Search books
              onSearchChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },

              // Filter by category
              onCategoryChanged: (value) {
                setState(() {
                  _selectedCategoryId = value;
                });
              },

              // Filter by stock status
              onStockFilterChanged: (value) {
                setState(() {
                  _stockFilter = value;
                });
              },

              // Reset filters
              onReset: _resetFilters,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Responsive page header
  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              _t(
                'Books Management',
                'إدارة الكتب',
              ),

              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AdminTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _t(
                'Manage your library books and available stock.',
                'إدارة كتب المكتبة والمخزون المتاح.',
              ),

              style: const TextStyle(
                fontSize: 14,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        );

        final addButton = ElevatedButton.icon(
          onPressed: _showAddBookDialog,

          icon: const Icon(
            Icons.add_rounded,
            size: 20,
          ),

          label: Text(
            _t('Add Book', 'إضافة كتاب'),
          ),

          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.primary,
            foregroundColor: Colors.white,

            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        if (constraints.maxWidth >= 650) {
          return Row(
            children: [
              Expanded(child: title),

              const SizedBox(width: 16),

              addButton,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            title,

            const SizedBox(height: 20),

            addButton,
          ],
        );
      },
    );
  }

  // Responsive books statistics
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;

        final columns =
            constraints.maxWidth >= 750 ? 3 : 1;

        final cardWidth =
            (constraints.maxWidth -
                spacing * (columns - 1)) /
            columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            // Total titles
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Total Books',
                  'إجمالي الكتب',
                ),

                value: _totalTitles.toString(),

                subtitle: _t(
                  'Total book titles',
                  'إجمالي عناوين الكتب',
                ),

                icon: Icons.library_books_outlined,
                color: AdminTheme.primary,
              ),
            ),

            // Available copies
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Available Copies',
                  'النسخ المتاحة',
                ),

                value: _availableCopies.toString(),

                subtitle: _t(
                  'Total copies in stock',
                  'إجمالي النسخ في المخزون',
                ),

                icon: Icons.inventory_2_outlined,
                color: AdminTheme.success,
              ),
            ),

            // Out-of-stock titles
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Out of Stock',
                  'نافد المخزون',
                ),

                value: _outOfStock.toString(),

                subtitle: _t(
                  'Books with no available copies',
                  'الكتب التي لا تتوفر منها نسخ',
                ),

                icon: Icons.warning_amber_rounded,
                color: AdminTheme.warning,
              ),
            ),
          ],
        );
      },
    );
  }
}
