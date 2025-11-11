import 'package:flutter/material.dart';
import '../../model/product_model.dart';

Future<ProductModel?> showProductFormModal(
    BuildContext context, {
      ProductModel? existing,
    }) {
  return showDialog<ProductModel>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _ProductFormModal(existing: existing),
  );
}

class _ProductFormModal extends StatefulWidget {
  final ProductModel? existing;
  const _ProductFormModal({this.existing});

  @override
  State<_ProductFormModal> createState() => _ProductFormModalState();
}

class _ProductFormModalState extends State<_ProductFormModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _priceCtrl;
  bool _inStock = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _categoryCtrl = TextEditingController(text: widget.existing?.category ?? '');
    _priceCtrl = TextEditingController(
      text: widget.existing?.price != null ? widget.existing!.price.toString() : '',
    );
    _inStock = widget.existing?.inStock ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _handleCancel() {
    // ✅ Always pop the dialog only (don’t pop the page)
    Navigator.of(context, rootNavigator: true).pop(null);
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      final price = double.parse(_priceCtrl.text.trim());
      final base = widget.existing ??
          ProductModel(
            id: 0,
            name: '',
            category: '',
            price: 0,
            inStock: true,
          );

      final product = base.copyWith(
        name: _nameCtrl.text.trim(),
        category: _categoryCtrl.text.trim(),
        price: price,
        inStock: _inStock,
      );

      // ✅ Only close the dialog, return the updated product
      Navigator.of(context, rootNavigator: true).pop(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'Edit Product' : 'Add Product'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name *'),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category *'),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Price *'),
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final value = double.tryParse(v);
                  if (value == null || value <= 0) {
                    return 'Enter valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                title: const Text('In stock'),
                value: _inStock,
                onChanged: (v) => setState(() => _inStock = v),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _handleCancel,
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _handleSave,
          child: Text(isEdit ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
