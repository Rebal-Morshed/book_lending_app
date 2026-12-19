import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/book_model.dart';
import '../../models/author_model.dart';
import '../../models/category_model.dart';
import '../../data/admin_settings_data.dart';

class BookForm extends StatefulWidget {
  final List<AuthorModel> authors;
  final List<CategoryModel> categories;
  final BookModel? initialBook;
  final ValueChanged<BookModel> onSave;
  final VoidCallback onCancel;

  const BookForm({
    super.key,
    required this.authors,
    required this.categories,
    required this.onSave,
    required this.onCancel,
    this.initialBook,
  });

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  // Translate form interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Form validation key
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Selected author and category
  int? _selectedAuthorId;
  int? _selectedCategoryId;

  // Determine form mode
  bool get _isEditing => widget.initialBook != null;

  @override
  void initState() {
    super.initState();

    // Load existing book information in edit mode
    final book = widget.initialBook;

    if (book != null) {
      _titleController.text = book.title;
      _priceController.text = book.price.toStringAsFixed(2);
      _stockController.text = book.stockQuantity.toString();
      _descriptionController.text = book.description ?? '';

      if (widget.authors.any(
        (author) => author.id == book.authorId,
      )) {
        _selectedAuthorId = book.authorId;
      }

      if (widget.categories.any(
        (category) => category.id == book.categoryId,
      )) {
        _selectedCategoryId = book.categoryId;
      }
    }
  }

  // Release input controllers
  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  // Validate and submit book information
  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final author = widget.authors.firstWhere(
      (author) => author.id == _selectedAuthorId,
    );

    final category = widget.categories.firstWhere(
      (category) => category.id == _selectedCategoryId,
    );

    final description = _descriptionController.text.trim();

    final book = BookModel(
      id: widget.initialBook?.id ?? 0,
      title: _titleController.text.trim(),
      author: author,
      category: category,
      price: double.parse(_priceController.text.trim()),
      stockQuantity: int.parse(_stockController.text.trim()),
      description: description.isEmpty ? null : description,
      createdAt: widget.initialBook?.createdAt ?? DateTime.now(),
    );

    widget.onSave(book);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Book title
          _buildLabel(
            _t('Book Title *', 'عنوان الكتاب *'),
          ),

          TextFormField(
            controller: _titleController,
            maxLength: 255,

            decoration: _inputDecoration(
              hint: _t(
                'Enter book title',
                'أدخل عنوان الكتاب',
              ),

              icon: Icons.menu_book_outlined,
            ),

            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return _t(
                  'Book title is required',
                  'عنوان الكتاب مطلوب',
                );
              }

              if (value.trim().length > 255) {
                return _t(
                  'Maximum 255 characters',
                  'الحد الأقصى 255 حرفاً',
                );
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // Author selection
          _buildLabel(
            _t('Author *', 'المؤلف *'),
          ),

          DropdownButtonFormField<int>(
            initialValue: _selectedAuthorId,
            isExpanded: true,

            decoration: _inputDecoration(
              hint: _t(
                'Select an author',
                'اختر المؤلف',
              ),

              icon: Icons.person_outline,
            ),

            items: widget.authors.map((author) {
              return DropdownMenuItem<int>(
                value: author.id,

                child: Text(
                  author.name,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedAuthorId = value;
              });
            },

            validator: (value) {
              if (value == null) {
                return _t(
                  'Please select an author',
                  'يرجى اختيار المؤلف',
                );
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // Category selection
          _buildLabel(
            _t('Category *', 'التصنيف *'),
          ),

          DropdownButtonFormField<int>(
            initialValue: _selectedCategoryId,
            isExpanded: true,

            decoration: _inputDecoration(
              hint: _t(
                'Select a category',
                'اختر التصنيف',
              ),

              icon: Icons.category_outlined,
            ),

            items: widget.categories.map((category) {
              return DropdownMenuItem<int>(
                value: category.id,

                child: Text(
                  category.name,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },

            validator: (value) {
              if (value == null) {
                return _t(
                  'Please select a category',
                  'يرجى اختيار التصنيف',
                );
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // Stock and price fields
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 400) {
                return Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: _buildStockField(),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: _buildPriceField(),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _buildStockField(),

                  const SizedBox(height: 20),

                  _buildPriceField(),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Book description
          _buildLabel(
            _t('Description', 'الوصف'),
          ),

          TextFormField(
            controller: _descriptionController,
            minLines: 3,
            maxLines: 5,

            decoration: _inputDecoration(
              hint: _t(
                'Write a short book description...',
                'اكتب وصفاً مختصراً للكتاب...',
              ),

              icon: Icons.description_outlined,
            ),
          ),

          const SizedBox(height: 24),
          const Divider(color: AdminTheme.border),
          const SizedBox(height: 16),

          // Form actions
          Align(
            alignment: AlignmentDirectional.centerEnd,

            child: Wrap(
              spacing: 12,
              runSpacing: 12,

              children: [
                OutlinedButton(
                  onPressed: widget.onCancel,

                  child: Text(
                    _t('Cancel', 'إلغاء'),
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.check),

                  label: Text(
                    _isEditing
                        ? _t(
                            'Save Changes',
                            'حفظ التعديلات',
                          )
                        : _t(
                            'Save Book',
                            'حفظ الكتاب',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Stock quantity input
  Widget _buildStockField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _buildLabel(
          _t(
            'Stock Quantity *',
            'عدد النسخ *',
          ),
        ),

        TextFormField(
          controller: _stockController,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,

          decoration: _inputDecoration(
            hint: '0',
            icon: Icons.inventory_2_outlined,
          ),

          validator: (value) {
            final text = value?.trim() ?? '';

            if (text.isEmpty) {
              return _t(
                'Quantity is required',
                'عدد النسخ مطلوب',
              );
            }

            final quantity = int.tryParse(text);

            if (!RegExp(r'^\d+$').hasMatch(text) ||
                quantity == null ||
                quantity < 0) {
              return _t(
                'Enter a valid quantity',
                'أدخل عدداً صحيحاً من النسخ',
              );
            }

            if (quantity > 2147483647) {
              return _t(
                'Quantity is too large',
                'عدد النسخ يتجاوز الحد المسموح',
              );
            }

            return null;
          },
        ),
      ],
    );
  }

  // Book price input
  Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _buildLabel(
          _t('Price *', 'السعر *'),
        ),

        TextFormField(
          controller: _priceController,

          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),

          textDirection: TextDirection.ltr,

          decoration: _inputDecoration(
            hint: '0.00',
            icon: Icons.payments_outlined,
          ),

          validator: (value) {
            final text = value?.trim() ?? '';

            if (text.isEmpty) {
              return _t(
                'Price is required',
                'السعر مطلوب',
              );
            }

            final price = double.tryParse(text);

            if (price == null ||
                !price.isFinite ||
                price < 0) {
              return _t(
                'Enter a valid price',
                'أدخل سعراً صالحاً',
              );
            }

            if (price > 999999.99) {
              return _t(
                'Price is too large',
                'السعر يتجاوز الحد المسموح',
              );
            }

            if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
              return _t(
                'Maximum 2 decimal places',
                'يسمح بمنزلتين عشريتين كحد أقصى',
              );
            }

            return null;
          },
        ),
      ],
    );
  }

  // Reusable field label
  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Text(
        label,

        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AdminTheme.textPrimary,
        ),
      ),
    );
  }

  // Shared input decoration
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(
        fontSize: 13,
        color: AdminTheme.textSecondary,
      ),

      prefixIcon: Icon(
        icon,
        size: 20,
        color: AdminTheme.primary,
      ),

      filled: true,
      fillColor: AdminTheme.background,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.border,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.primary,
          width: 1.5,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.error,
        ),
      ),
    );
  }
}