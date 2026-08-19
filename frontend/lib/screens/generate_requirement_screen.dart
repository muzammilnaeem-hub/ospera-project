import 'package:flutter/material.dart';

class GenerateRequirementScreen extends StatelessWidget {
  final List<Map<String, dynamic>> requirements;

  GenerateRequirementScreen({required this.requirements});

  void _submitRequirements(BuildContext context) {
    // TODO: Implement API call to submit requirements
    // Simulate success response
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Success'),
        content: Text('Requirement Shared Successfully'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Generate Requirement'),
        backgroundColor: Color(0xFF1A2536),
      ),
      body: ListView.builder(
        itemCount: requirements.length,
        itemBuilder: (context, index) {
          final requirement = requirements[index];
          return Card(
            child: ListTile(
              title: Text(requirement['productName']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quantity: ${requirement['quantity']}'),
                  Text('Delivery: ${requirement['deliveryType']}'),
                  if (requirement['deliveryType'] == 'date')
                    Text('Date: ${requirement['deliveryDate']}'),
                  Text('Payment: ${requirement['paymentType']}'),
                  if (requirement['paymentType'] == 'credit')
                    Text('Credit Days: ${requirement['creditDays']}'),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _submitRequirements(context),
        child: Icon(Icons.send),
        backgroundColor: Color(0xFF1A2536),
      ),
    );
  }
}
