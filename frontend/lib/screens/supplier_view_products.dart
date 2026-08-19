import 'package:flutter/material.dart';
import '../constants.dart';

class SupplierViewProducts extends StatefulWidget {
  final List<Map<String, dynamic>> products;

  const SupplierViewProducts({Key? key, required this.products})
    : super(key: key);

  @override
  State<SupplierViewProducts> createState() => _SupplierViewProductsState();
}

class _SupplierViewProductsState extends State<SupplierViewProducts> {
  late List<Map<String, dynamic>> products;

  @override
  void initState() {
    super.initState();
    products = widget.products;
  }

  void _editProduct(int index) {
    TextEditingController nameController = TextEditingController(
      text: products[index]['name'],
    );
    TextEditingController originController = TextEditingController(
      text: products[index]['origin'],
    );
    TextEditingController quantityController = TextEditingController(
      text: products[index]['quantity'],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Product'),
        backgroundColor: kNeutralDivider,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: const TextStyle(color: kTextPrimary),
                decoration: InputDecoration(
                  labelText: 'Product Name',
                  labelStyle: const TextStyle(color: kTextSecondary),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kNeutralDivider),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: originController,
                style: const TextStyle(color: kTextPrimary),
                decoration: InputDecoration(
                  labelText: 'Origin',
                  labelStyle: const TextStyle(color: kTextSecondary),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kNeutralDivider),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                style: const TextStyle(color: kTextPrimary),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  labelStyle: const TextStyle(color: kTextSecondary),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kNeutralDivider),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: kTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                products[index]['name'] = nameController.text;
                products[index]['origin'] = originController.text;
                products[index]['quantity'] = quantityController.text;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Product updated successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: kGradientStart),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        backgroundColor: kNeutralDivider,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: kTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                products.removeAt(index);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Product deleted')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag, size: 80, color: kTextSecondary),
                  const SizedBox(height: 16),
                  const Text(
                    'No Products Yet',
                    style: TextStyle(fontSize: 18, color: kTextPrimary),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your first product to get started',
                    style: TextStyle(color: kTextSecondary),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  color: kNeutralDivider,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['name'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildProductDetail('Origin:', product['origin']),
                        const SizedBox(height: 8),
                        _buildProductDetail('Quantity:', product['quantity']),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _editProduct(index),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kGradientStart,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _deleteProduct(index),
                              icon: const Icon(Icons.delete),
                              label: const Text('Delete'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildProductDetail(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: kTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontSize: 14, color: kTextPrimary)),
      ],
    );
  }
}
