import 'package:flutter/material.dart';

class RequirementFormScreen extends StatefulWidget {
  final List<Map<String, String>> selectedProducts;

  RequirementFormScreen({required this.selectedProducts});

  @override
  _RequirementFormScreenState createState() => _RequirementFormScreenState();
}

class _RequirementFormScreenState extends State<RequirementFormScreen> {
  final List<Map<String, dynamic>> requirements = [];

  @override
  void initState() {
    super.initState();
    for (var product in widget.selectedProducts) {
      requirements.add({
        'productName': product['name'],
        'quantity': 1,
        'deliveryType': 'urgent',
        'deliveryDate': null,
        'paymentType': 'cash',
        'creditDays': null,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Requirement Form'),
        backgroundColor: Color(0xFF1A2536),
      ),
      body: ListView.builder(
        itemCount: requirements.length,
        itemBuilder: (context, index) {
          final requirement = requirements[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Product: ${requirement['productName']}'),
                  TextField(
                    decoration: InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        requirement['quantity'] = int.tryParse(value) ?? 1;
                      });
                    },
                  ),
                  DropdownButton<String>(
                    value: requirement['deliveryType'],
                    items: ['urgent', 'date']
                        .map(
                          (type) =>
                              DropdownMenuItem(value: type, child: Text(type)),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        requirement['deliveryType'] = value;
                      });
                    },
                  ),
                  if (requirement['deliveryType'] == 'date')
                    TextButton(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        setState(() {
                          requirement['deliveryDate'] = date;
                        });
                      },
                      child: Text('Select Delivery Date'),
                    ),
                  DropdownButton<String>(
                    value: requirement['paymentType'],
                    items: ['cash', 'credit']
                        .map(
                          (type) =>
                              DropdownMenuItem(value: type, child: Text(type)),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        requirement['paymentType'] = value;
                        if (value == 'cash') {
                          requirement['creditDays'] = null;
                        }
                      });
                    },
                  ),
                  if (requirement['paymentType'] == 'credit')
                    DropdownButton<int>(
                      value: requirement['creditDays'],
                      items: [15, 30]
                          .map(
                            (days) => DropdownMenuItem(
                              value: days,
                              child: Text('$days Days'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          requirement['creditDays'] = value;
                        });
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to generate requirement screen
        },
        child: Icon(Icons.check),
        backgroundColor: Color(0xFF1A2536),
      ),
    );
  }
}
