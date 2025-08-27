import 'package:flutter/material.dart';
import '../models/product_model.dart';
import 'product_item.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return Column(
  children: [
    Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: products.length,
        itemBuilder: (ctx, i) => ProductItem(product: products[i]),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3.5 / 5,
          crossAxisSpacing: 0,
          mainAxisSpacing: 5,
        ),
      ),
    ),
  ],
);

  }
}
