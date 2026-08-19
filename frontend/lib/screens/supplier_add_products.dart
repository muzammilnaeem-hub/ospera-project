import 'package:flutter/material.dart';
import '../constants.dart';

class SupplierAddProducts extends StatefulWidget {
  final Function(Map<String, dynamic>) onProductAdded;
  final List<Map<String, dynamic>> products;

  const SupplierAddProducts({
    Key? key,
    required this.onProductAdded,
    required this.products,
  }) : super(key: key);

  @override
  State<SupplierAddProducts> createState() => _SupplierAddProductsState();
}

class _SupplierAddProductsState extends State<SupplierAddProducts> {
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  String? _selectedImage;
  bool _isLoading = false;

  void _selectImage() {
    // This is a placeholder for image selection
    // In a real app, you would use image_picker package
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        backgroundColor: kNeutralDivider,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera, color: kGradientStart),
              title: const Text(
                'Camera',
                style: TextStyle(color: kTextPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _selectedImage = 'camera_image.jpg';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: kGradientStart),
              title: const Text(
                'Gallery',
                style: TextStyle(color: kTextPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _selectedImage = 'gallery_image.jpg';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _uploadProduct() async {
    final productName = _productNameController.text.trim();
    final origin = _originController.text.trim();
    final quantity = _quantityController.text.trim();

    if (productName.isEmpty || origin.isEmpty || quantity.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => _isLoading = true);

    // Simulate upload delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isLoading = false);

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          backgroundColor: kNeutralDivider,
          content: const Text(
            'Your product has been added successfully!',
            style: TextStyle(color: kTextPrimary),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                // Add product to the shared list
                final newProduct = {
                  'name': productName,
                  'origin': origin,
                  'quantity': quantity,
                  'image': _selectedImage,
                };
                widget.onProductAdded(newProduct);

                Navigator.pop(context);
                _clearForm();

                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Product added to your inventory'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: kGradientStart),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _clearForm() {
    _productNameController.clear();
    _originController.clear();
    _quantityController.clear();
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Product',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // Product Image Upload Section
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: kGradientStart, width: 2),
                borderRadius: BorderRadius.circular(12),
                color: kNeutralDivider,
              ),
              child: _selectedImage == null
                  ? GestureDetector(
                      onTap: _selectImage,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported,
                            size: 60,
                            color: kTextSecondary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tap to select product image',
                            style: TextStyle(color: kTextSecondary),
                          ),
                        ],
                      ),
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          color: kNeutralDivider,
                          child: Center(
                            child: Text(
                              _selectedImage!,
                              style: const TextStyle(color: kTextSecondary),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _selectImage,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: kTextPrimary,
                              size: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),

            // Product Details Section
            const Text(
              'Product Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Product Name
            _buildInputField(
              controller: _productNameController,
              label: 'Product Name',
              hint: 'e.g., Coconut Oil',
            ),
            const SizedBox(height: 16),

            // Origin
            _buildInputField(
              controller: _originController,
              label: 'Origin',
              hint: 'e.g., Sri Lanka',
            ),
            const SizedBox(height: 16),

            // Quantity
            _buildInputField(
              controller: _quantityController,
              label: 'Quantity',
              hint: 'e.g., 190 kg drum',
            ),
            const SizedBox(height: 32),

            // Upload Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _uploadProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGradientStart,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Upload Product',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Clear Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: _clearForm,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kTextSecondary),
                ),
                child: const Text(
                  'Clear Form',
                  style: TextStyle(color: kTextSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: kTextPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: kTextSecondary),
        labelStyle: const TextStyle(color: kTextSecondary),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kNeutralDivider),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kGradientStart),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _originController.dispose();
    _quantityController.dispose();
    super.dispose();
  }
}
