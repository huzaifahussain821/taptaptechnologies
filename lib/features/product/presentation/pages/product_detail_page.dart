import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../model/product_model.dart';
import '../blocs/product_cubit.dart';
import '../widgets/product_form_modal.dart';

class ProductDetailPage extends StatelessWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        final cubit = context.read<ProductCubit>();
        final product = cubit.getById(productId);

        // ✅ if product deleted or not found → redirect to list
        if (product == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.go('/products');
          });
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(), // ✅ go_router safe
                ),
                Text(
                  'Product Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                  onPressed: () async {
                    final updated =
                    await showProductFormModal(context, existing: product);
                    if (updated != null) {
                      await cubit.updateProduct(updated);
                    }
                  },
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  label: const Text('Delete'),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Product'),
                        content: const Text(
                            'Are you sure you want to delete this product?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(
                                context, rootNavigator: true)
                                .pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(
                                context, rootNavigator: true)
                                .pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      // ✅ delete before navigating back
                      await cubit.deleteProduct(product.id);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) context.pop();
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'ID', value: product.id.toString()),
            _InfoRow(label: 'Name', value: product.name),
            _InfoRow(label: 'Category', value: product.category),
            _InfoRow(
                label: 'Price',
                value: '\$${product.price.toStringAsFixed(2)}'),
            _InfoRow(
              label: 'Stock status',
              value: product.inStock ? 'In stock' : 'Out of stock',
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
