import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/product_cubit.dart';
import '../widgets/product_form_modal.dart';
import '../widgets/product_table.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        if (state.status == ProductStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ProductStatus.failure) {
          return Center(child: Text('Error: ${state.errorMessage}'));
        }

        final cubit = context.read<ProductCubit>();
        final categories = <String>{'All', ...state.allProducts.map((e) => e.category)}.toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Products',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 260,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by name, ID, category...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: cubit.search,
                  ),
                ),
                DropdownButton<String>(
                  value: state.selectedCategory,
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (value) {
                    cubit.filter(category: value ?? 'All', inStockOnly: state.inStockOnly);
                  },
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: state.inStockOnly,
                      onChanged: (value) {
                        cubit.filter(category: state.selectedCategory, inStockOnly: value ?? false);
                      },
                    ),
                    const Text('In stock only'),
                  ],
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                  onPressed: () async {
                    final product = await showProductFormModal(context);
                    if (product != null) {
                      await cubit.addProduct(product);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: ProductTable(products: state.filteredProducts)),
          ],
        );
      },
    );
  }
}
