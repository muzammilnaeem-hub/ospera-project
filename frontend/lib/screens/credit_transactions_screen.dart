import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api_service.dart';

class CreditTransactionsScreen extends StatefulWidget {
  const CreditTransactionsScreen({Key? key}) : super(key: key);

  @override
  State<CreditTransactionsScreen> createState() =>
      _CreditTransactionsScreenState();
}

class _CreditTransactionsScreenState extends State<CreditTransactionsScreen> {
  List<dynamic> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final transactions = await ApiService.getCreditTransactions();
      setState(() => _transactions = transactions);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _repayTransaction(String transactionId) async {
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNeutralDivider,
        title: const Text(
          'Repay Credit',
          style: TextStyle(color: kTextPrimary),
        ),
        content: const Text(
          'Are you sure you want to repay this credit?',
          style: TextStyle(color: kTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: kTextSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Repay'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.repayCreditTransaction(transactionId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Credit repaid successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadTransactions(); // Refresh the list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to repay: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final amount = transaction['amount'] ?? 0;
    final status = transaction['status'] ?? 'unknown';
    final dueDate = transaction['dueDate'] != null
        ? DateTime.parse(transaction['dueDate'])
        : null;
    final createdAt = DateTime.parse(
      transaction['createdAt'] ?? DateTime.now().toIso8601String(),
    );

    Color statusColor;
    String statusText;
    IconData statusIcon;
    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Pending';
        statusIcon = Icons.hourglass_empty;
        break;
      case 'approved':
        statusColor = Colors.green;
        statusText = 'Approved';
        statusIcon = Icons.check_circle;
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = 'Rejected';
        statusIcon = Icons.cancel;
        break;
      case 'repaid':
        statusColor = Colors.blue;
        statusText = 'Repaid';
        statusIcon = Icons.payments;
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Unknown';
        statusIcon = Icons.help;
    }

    return Card(
      color: kNeutralDivider,
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 12),
      shadowColor: statusColor.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₨${amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Due date
            if (dueDate != null) ...[
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: kTextSecondary),
                  const SizedBox(width: 6),
                  Text(
                    'Due: ${dueDate.month}/${dueDate.day}/${dueDate.year}',
                    style: const TextStyle(color: kTextSecondary, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],

            // Created date
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: kTextSecondary),
                const SizedBox(width: 6),
                Text(
                  'Requested: ${createdAt.month}/${createdAt.day}/${createdAt.year}',
                  style: const TextStyle(color: kTextSecondary, fontSize: 12),
                ),
              ],
            ),

            // Repay button for approved transactions
            if (status == 'approved') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _repayTransaction(transaction['_id']),
                  icon: const Icon(Icons.payments, size: 18),
                  label: const Text('Repay Credit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: kTextPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: Colors.green.withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Credit Transactions',
          style: TextStyle(color: kTextPrimary),
        ),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactions,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Card(
                color: kNeutralDivider,
                elevation: 8,
                shadowColor: Colors.redAccent.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadTransactions,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kGradientStart,
                          foregroundColor: kTextPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : _transactions.isEmpty
          ? Center(
              child: Card(
                color: kNeutralDivider,
                elevation: 8,
                shadowColor: kGradientStart.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.credit_card_off,
                        size: 48,
                        color: kTextSecondary,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No Credit Transactions',
                        style: TextStyle(
                          color: kTextSecondary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Your credit transaction history will appear here',
                        style: TextStyle(
                          color: kTextSecondary.withOpacity(0.7),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadTransactions,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _transactions.length,
                itemBuilder: (context, index) {
                  return _buildTransactionCard(_transactions[index]);
                },
              ),
            ),
    );
  }
}
