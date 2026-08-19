import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';

class SendRFQScreen extends StatefulWidget {
  const SendRFQScreen({super.key});

  @override
  State<SendRFQScreen> createState() => _SendRFQScreenState();
}

class _SendRFQScreenState extends State<SendRFQScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productController = TextEditingController();
  final _categoryController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _budgetController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _deadlineController = TextEditingController();
  bool _isSubmitting = false;
  String _paymentType = 'cash';
  String _creditDays = '30';

  Future<void> _submitRFQ() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('${getBaseUrl()}/api/rfqs'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
        body: jsonEncode({
          'productName': _productController.text.trim(),
          'category': _categoryController.text.trim(),
          'quantity': _quantityController.text.trim(),
          'unit': _unitController.text.trim(),
          'budget': _budgetController.text.trim(),
          'description': _descriptionController.text.trim(),
          'deadline': _deadlineController.text.trim(),
          'paymentType': _paymentType,
          'creditDays': _paymentType == 'credit' ? _creditDays : '',
        }),
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'RFQ submitted successfully. Suppliers are notified instantly.',
            ),
          ),
        );
        Navigator.of(context).pop();
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['msg'] ?? 'Unable to submit RFQ');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _productController.dispose();
    _categoryController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send RFQ'),
        backgroundColor: kGradientStart,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create a quotation request and send it to suppliers in real time.',
                style: TextStyle(color: kTextSecondary),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _productController,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(labelText: 'Unit'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budgetController,
                decoration: const InputDecoration(
                  labelText: 'Budget / Target Price',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deadlineController,
                decoration: const InputDecoration(labelText: 'Deadline'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _paymentType,
                decoration: const InputDecoration(labelText: 'Payment Type'),
                items: const [
                  DropdownMenuItem(value: 'cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'credit', child: Text('Credit')),
                ],
                onChanged: (value) {
                  setState(() {
                    _paymentType = value ?? 'cash';
                    if (_paymentType == 'cash') {
                      _creditDays = '30';
                    }
                  });
                },
              ),
              if (_paymentType == 'credit') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _creditDays,
                  decoration: const InputDecoration(
                    labelText: 'Credit Duration',
                  ),
                  items: const [
                    DropdownMenuItem(value: '30', child: Text('30 Days')),
                    DropdownMenuItem(value: '60', child: Text('60 Days')),
                  ],
                  onChanged: (value) {
                    setState(() => _creditDays = value ?? '30');
                  },
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Details'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitRFQ,
                  icon: const Icon(Icons.send),
                  label: Text(_isSubmitting ? 'Submitting...' : 'Submit RFQ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
