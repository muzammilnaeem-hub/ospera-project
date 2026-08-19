import 'package:flutter/material.dart';

class ViewRequirementsScreen extends StatelessWidget {
  // Example data (replace with API data)
  final List<Map<String, dynamic>> requirements = [
    {
      'productName': 'Product A',
      'quantity': 10,
      'deliveryType': 'urgent',
      'paymentType': 'cash',
      'status': 'pending',
    },
    {
      'productName': 'Product B',
      'quantity': 5,
      'deliveryType': 'date',
      'deliveryDate': '2026-04-30',
      'paymentType': 'credit',
      'creditDays': 15,
      'status': 'accepted',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('View Requirements'),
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
                  Text('Status: ${requirement['status']}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
