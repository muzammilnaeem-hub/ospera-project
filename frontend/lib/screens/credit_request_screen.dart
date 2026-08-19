import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_input.dart';
import '../services/api_service.dart';

class CreditRequestScreen extends StatefulWidget {
  const CreditRequestScreen({Key? key}) : super(key: key);

  @override
  State<CreditRequestScreen> createState() => _CreditRequestScreenState();
}

class _CreditRequestScreenState extends State<CreditRequestScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Map<String, dynamic>? _creditStatus;
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCreditStatus();
  }

  Future<void> _loadCreditStatus() async {
    setState(() => _isLoading = true);
    try {
      final status = await ApiService.getCreditStatus();
      setState(() => _creditStatus = status);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load credit status: $e'),
            backgroundColor: kErrorText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            ),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _requestCredit() async {
    final amountText = _amountController.text.trim();
    final description = _descriptionController.text.trim();

    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter an amount'),
          backgroundColor: kErrorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
          ),
        ),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid amount greater than 0'),
          backgroundColor: kErrorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
          ),
        ),
      );
      return;
    }

    if (_creditStatus != null &&
        amount > (_creditStatus!['availableCredit'] ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Amount exceeds available credit limit of ₨${_creditStatus!['availableCredit']}',
          ),
          backgroundColor: kErrorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await ApiService.requestCredit(
        amount,
        description: description.isNotEmpty ? description : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Credit request submitted successfully!'),
            backgroundColor: kSuccess,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            ),
          ),
        );
        _amountController.clear();
        _descriptionController.clear();
        await _loadCreditStatus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to request credit: $e'),
            backgroundColor: kErrorText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            ),
          ),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Widget _buildCreditInfoCard() {
    if (_isLoading) {
      return ModernCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: kSpacingXL),
            const CircularProgressIndicator(strokeWidth: 3, color: kPrimary),
            const SizedBox(height: kSpacingL),
            const Text(
              'Loading credit information...',
              style: TextStyle(color: kTextSecondary, fontSize: 14),
            ),
            const SizedBox(height: kSpacingXL),
          ],
        ),
      );
    }

    if (_creditStatus == null) {
      return ModernCard(
        backgroundColor: kError,
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: kErrorText, size: 32),
            const SizedBox(height: kSpacingM),
            const Text(
              'Failed to load credit information',
              style: TextStyle(
                color: kErrorText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: kSpacingL),
            ModernButton(
              label: 'Retry',
              onPressed: _loadCreditStatus,
              variant: ButtonVariant.outline,
            ),
          ],
        ),
      );
    }

    final tier = _creditStatus!['tier'] ?? 'Bronze';
    final creditLimit = _creditStatus!['creditLimit'] ?? 0;
    final usedCredit = _creditStatus!['usedCredit'] ?? 0;
    final availableCredit = _creditStatus!['availableCredit'] ?? 0;
    final pendingRequests = _creditStatus!['pendingRequests'] ?? 0;
    final usagePercentage = creditLimit > 0 ? (usedCredit / creditLimit) : 0.0;

    Color tierColor = kPrimary;
    IconData tierIcon = Icons.star_outline;

    switch (tier.toLowerCase()) {
      case 'silver':
        tierColor = const Color(0xFFA0AFC0);
        tierIcon = Icons.diamond_outlined;
        break;
      case 'gold':
        tierColor = const Color(0xFFD4A52A);
        tierIcon = Icons.diamond_outlined;
        break;
      case 'platinum':
        tierColor = const Color(0xFF9EC4DD);
        tierIcon = Icons.diamond_outlined;
        break;
    }

    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Credit Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kTextSecondary,
                    ),
                  ),
                  const SizedBox(height: kSpacingXS),
                  Text(
                    '₨${availableCredit.toStringAsFixed(0)} Available',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: kSpacingM,
                  vertical: kSpacingS,
                ),
                decoration: BoxDecoration(
                  color: tierColor.withOpacity(0.1),
                  border: Border.all(color: tierColor, width: 1.5),
                  borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tierIcon, color: tierColor, size: 16),
                    const SizedBox(width: kSpacingXS),
                    Text(
                      tier,
                      style: TextStyle(
                        color: tierColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: kSpacingXL),
          // Progress
          const Text(
            'Credit Usage',
            style: TextStyle(
              color: kTextSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: kSpacingM),
          ClipRRect(
            borderRadius: BorderRadius.circular(kBorderRadiusSmall),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: usagePercentage.clamp(0.0, 1.0),
              backgroundColor: kSurfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                usagePercentage > 0.8
                    ? kErrorText
                    : usagePercentage > 0.6
                    ? kWarning
                    : kSuccess,
              ),
            ),
          ),
          const SizedBox(height: kSpacingM),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₨${usedCredit.toStringAsFixed(0)} used',
                style: const TextStyle(
                  color: kTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '₨${creditLimit.toStringAsFixed(0)} limit',
                style: const TextStyle(
                  color: kTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: kSpacingXL),
          // Stats Grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(kSpacingM),
                  decoration: BoxDecoration(
                    color: kSurfaceVariant,
                    borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Used Credit',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: kTextSecondary,
                        ),
                      ),
                      const SizedBox(height: kSpacingXS),
                      Text(
                        '₨${usedCredit.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: kSpacingM),
              if (pendingRequests > 0)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(kSpacingM),
                    decoration: BoxDecoration(
                      color: kWarning.withOpacity(0.1),
                      border: Border.all(
                        color: kWarning.withOpacity(0.3),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pending',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: kTextSecondary,
                          ),
                        ),
                        const SizedBox(height: kSpacingXS),
                        Text(
                          '$pendingRequests Request${pendingRequests > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: kWarning,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: ModernAppBar(
        title: 'Request Credit',
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: kSpacingM),
            child: GestureDetector(
              onTap: _loadCreditStatus,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kSurfaceVariant,
                  borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                ),
                child: const Icon(
                  Icons.refresh_outlined,
                  color: kTextPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Credit Info
              _buildCreditInfoCard(),
              const SizedBox(height: kSpacingXXL),
              // Request Form
              const Text(
                'Request New Credit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: kSpacingL),
              ModernCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ModernTextInput(
                      label: 'Amount (₨)',
                      hint: 'Enter amount to request',
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.attach_money,
                      isRequired: true,
                      helperText: 'Must not exceed available limit',
                    ),
                    const SizedBox(height: kSpacingXL),
                    ModernTextInput(
                      label: 'Description',
                      hint: 'Purpose of credit request (optional)',
                      controller: _descriptionController,
                      maxLines: 4,
                      minLines: 3,
                      prefixIcon: Icons.description_outlined,
                    ),
                    const SizedBox(height: kSpacingXL),
                    ModernButton(
                      label: 'Submit Request',
                      onPressed: _requestCredit,
                      isLoading: _isSubmitting,
                      isFullWidth: true,
                      height: 56,
                      icon: Icons.send_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: kSpacingXL),
              // Info Card
              ModernCard(
                backgroundColor: kPrimaryLight,
                border: Border.all(color: kPrimary.withOpacity(0.2), width: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: kPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              kBorderRadiusMedium,
                            ),
                          ),
                          child: const Icon(
                            Icons.info_outline,
                            color: kPrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: kSpacingM),
                        const Text(
                          'How Credit Works',
                          style: TextStyle(
                            color: kTextPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: kSpacingL),
                    const Text(
                      '• Requests are reviewed and approved by our admin team\n'
                      '• Approved credit is added to your account immediately\n'
                      '• You must repay credit by the specified due date\n'
                      '• Late payments may impact your credit tier and future limits\n'
                      '• Your credit tier determines your maximum credit limit',
                      style: TextStyle(
                        color: kTextSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: kSpacingXXL),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
