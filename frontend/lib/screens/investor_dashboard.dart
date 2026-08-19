import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_input.dart';
import 'my_messages_screen.dart';
import 'send_message_to_admin_screen.dart';

class InvestorDashboard extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const InvestorDashboard({Key? key, this.userData}) : super(key: key);

  @override
  State<InvestorDashboard> createState() => _InvestorDashboardState();
}

class _InvestorDashboardState extends State<InvestorDashboard> {
  int _unreadReplyCount = 0;
  late Timer _replyCheckTimer;

  bool _isLoading = true;
  bool _isSavingAgreement = false;
  IO.Socket? _socket;
  bool _isSavingProfile = false;
  bool _isSubmittingAction = false;
  bool _hasConfirmedTerms = false;
  String? _errorMessage;

  List<dynamic> _opportunities = [];
  List<dynamic> _records = [];
  Map<String, dynamic> _profile = {};

  late TextEditingController _businessNameController;
  late TextEditingController _authorizedPersonController;
  late TextEditingController _phoneController;
  late TextEditingController _contactController;
  late TextEditingController _locationController;
  late TextEditingController _websiteController;
  late TextEditingController _descriptionController;
  late TextEditingController _investmentCapacityController;
  late TextEditingController _monthlyBusinessController;

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController();
    _authorizedPersonController = TextEditingController();
    _phoneController = TextEditingController();
    _contactController = TextEditingController();
    _locationController = TextEditingController();
    _websiteController = TextEditingController();
    _descriptionController = TextEditingController();
    _investmentCapacityController = TextEditingController();
    _monthlyBusinessController = TextEditingController();

    _connectSocket();
    _loadInvestorData();
    _checkUnreadReplies();
    _replyCheckTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkUnreadReplies();
    });
  }

  Future<void> _connectSocket() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    _socket = IO.io('${getBaseUrl()}', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    _socket!.connect();
    _socket!.emit('join_room', {'role': 'investor', 'userId': userId});
    _socket!.on('investment_assigned', (_) => _loadInvestorData());
    _socket!.on('investment_updated', (_) => _loadInvestorData());
  }

  Future<void> _checkUnreadReplies() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/messages/my-messages'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final messages = List<Map<String, dynamic>>.from(
          data['messages'] ?? [],
        );

        int unreadCount = 0;
        for (var msg in messages) {
          final replies = msg['replies'] as List?;
          if (replies != null && replies.isNotEmpty) {
            final readAt = msg['readAt'];
            if (readAt == null) {
              unreadCount += replies.length;
            }
          }
        }

        if (mounted) {
          setState(() {
            _unreadReplyCount = unreadCount;
          });
        }
      }
    } catch (e) {
      debugPrint('Error checking unread replies: $e');
    }
  }

  Future<void> _loadInvestorData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await ApiService.getInvestorProfile();
      final opportunities = await ApiService.getInvestorOpportunities();
      final records = await ApiService.getInvestorRecords();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _opportunities = opportunities;
        _records = records;
        _hasConfirmedTerms = profile['investmentAgreementAccepted'] ?? false;
        _populateProfileFields();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _populateProfileFields() {
    _businessNameController.text = (_profile['businessName'] ?? '').toString();
    _authorizedPersonController.text = (_profile['authorizedPerson'] ?? '')
        .toString();
    _phoneController.text = (_profile['phoneNumber'] ?? '').toString();
    _contactController.text = (_profile['contact'] ?? '').toString();
    _locationController.text = (_profile['location'] ?? '').toString();
    _websiteController.text = (_profile['website'] ?? '').toString();
    _descriptionController.text = (_profile['description'] ?? '').toString();
    _investmentCapacityController.text = (_profile['investmentCapacity'] ?? '')
        .toString();
    _monthlyBusinessController.text = (_profile['monthlyBusiness'] ?? '')
        .toString();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  void _openMessageScreen() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SendMessageToAdminScreen()));
  }

  void _openMyMessages() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MyMessagesScreen()));
  }

  Future<void> _acceptAgreement() async {
    if (!_hasConfirmedTerms) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm that you accept the investor terms.'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _isSavingAgreement = true);
    try {
      await ApiService.acceptInvestorAgreement();
      await _loadInvestorData();
      messenger?.showSnackBar(
        const SnackBar(content: Text('Agreement accepted successfully.')),
      );
    } catch (e) {
      if (mounted) {
        messenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingAgreement = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _isSavingProfile = true);
    try {
      final payload = {
        'businessName': _businessNameController.text.trim(),
        'authorizedPerson': _authorizedPersonController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'contact': _contactController.text.trim(),
        'location': _locationController.text.trim(),
        'website': _websiteController.text.trim(),
        'description': _descriptionController.text.trim(),
        'investmentCapacity': _investmentCapacityController.text.trim(),
        'monthlyBusiness': _monthlyBusinessController.text.trim(),
      };

      final updated = await ApiService.updateInvestorProfile(payload);
      if (mounted) {
        setState(() {
          _profile = updated['user'] ?? updated;
          _populateProfileFields();
        });
        messenger?.showSnackBar(
          const SnackBar(content: Text('Profile updated successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingProfile = false);
      }
    }
  }

  Future<void> _confirmOpportunityAction({
    required String title,
    required String message,
    required Future<Map<String, dynamic>> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ModernButton(
            label: title,
            onPressed: () => Navigator.of(context).pop(true),
            variant: title.contains('Reject')
                ? ButtonVariant.danger
                : ButtonVariant.success,
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _isSubmittingAction = true);
    try {
      await action();
      await _loadInvestorData();
      messenger?.showSnackBar(
        SnackBar(content: Text('$title completed successfully.')),
      );
    } catch (e) {
      if (mounted) {
        messenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingAction = false);
      }
    }
  }

  Future<void> _acceptOpportunity(dynamic opportunity) async {
    final id = (opportunity['_id'] ?? opportunity['id']).toString();
    await _confirmOpportunityAction(
      title: 'Accept Opportunity',
      message:
          'This action will confirm your interest in this investment opportunity.',
      action: () => ApiService.acceptInvestorOpportunity(id),
    );
  }

  Future<void> _rejectOpportunity(dynamic opportunity) async {
    final id = (opportunity['_id'] ?? opportunity['id']).toString();
    await _confirmOpportunityAction(
      title: 'Reject Opportunity',
      message:
          'This will record a rejection and may affect your monthly investor status.',
      action: () => ApiService.rejectInvestorOpportunity(id),
    );
  }

  @override
  void dispose() {
    _replyCheckTimer.cancel();
    _socket?.disconnect();
    _businessNameController.dispose();
    _authorizedPersonController.dispose();
    _phoneController.dispose();
    _contactController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    _investmentCapacityController.dispose();
    _monthlyBusinessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final investorName =
        _profile['businessName'] ??
        widget.userData?['businessName'] ??
        'Investor';
    final investorEmail = _profile['email'] ?? widget.userData?['email'] ?? '';

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'OSPERA - Investor Portal',
            style: TextStyle(color: kTextPrimary),
          ),
          backgroundColor: kBackground,
          elevation: 0,
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.inbox, color: kTextPrimary),
                  onPressed: _openMyMessages,
                  tooltip: 'View Messages',
                ),
                if (_unreadReplyCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _unreadReplyCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.mail_outline, color: kTextPrimary),
              onPressed: _openMessageScreen,
              tooltip: 'Message Admin',
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: kTextPrimary),
              onPressed: _logout,
            ),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(48),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: true,
                labelColor: kPrimary,
                unselectedLabelColor: kTextSecondary,
                indicatorColor: kPrimary,
                tabs: [
                  Tab(text: 'Rules & Agreement'),
                  Tab(text: 'OSPERA Investing Opportunities'),
                  Tab(text: 'Invested Records'),
                  Tab(text: 'Profile'),
                ],
              ),
            ),
          ),
        ),
        backgroundColor: kBackground,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildAgreementTab(investorName, investorEmail),
                  _buildOpportunitiesTab(),
                  _buildRecordsTab(),
                  _buildProfileTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildAgreementTab(String investorName, String investorEmail) {
    final agreementAccepted = _profile['investmentAgreementAccepted'] ?? false;
    final acceptedAt = _profile['investmentAgreementAcceptedAt'];

    return RefreshIndicator(
      onRefresh: _loadInvestorData,
      child: ListView(
        padding: const EdgeInsets.all(kSpacingL),
        children: [
          ModernCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, $investorName',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: kSpacingS),
                Text(
                  investorEmail,
                  style: const TextStyle(color: kTextSecondary, fontSize: 14),
                ),
                const SizedBox(height: kSpacingL),
                Container(
                  padding: const EdgeInsets.all(kSpacingL),
                  decoration: BoxDecoration(
                    color: agreementAccepted
                        ? kSuccess.withOpacity(0.08)
                        : kSurfaceVariant,
                    borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agreementAccepted
                            ? 'Agreement Accepted'
                            : 'Investor Agreement',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                      const SizedBox(height: kSpacingS),
                      const Text(
                        'Review the investor policy below before you start accepting opportunities. You can only act on opportunities after the agreement is accepted.',
                        style: TextStyle(color: kTextSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: kSpacingL),
                      const Text(
                        '• The amount you invest will be divided equally among three stakeholders: the Consumer, OSPERA, and the Investor.\n• By applying to OSPERA you agree to be our partner in both profits and losses; withdrawals are not permitted once a deal starts.\n• You can only reject three opportunity requests per month. Exceeding this limit will result in being blacklisted from the OSPERA investing community.\n\nAs you read till here, we will believe you are willing to be part of the OSPERA investing community and our mission: HELPING BUSINESSES GROW WITH OSPERA.',
                        style: TextStyle(color: kTextPrimary, height: 1.5),
                      ),
                      const SizedBox(height: kSpacingL),
                      CheckboxListTile(
                        value: _hasConfirmedTerms,
                        onChanged: agreementAccepted
                            ? null
                            : (value) => setState(
                                () => _hasConfirmedTerms = value ?? false,
                              ),
                        title: const Text(
                          'I have read the rules above and agree to join the OSPERA investing community.',
                        ),
                        contentPadding: EdgeInsets.zero,
                        activeColor: kPrimary,
                      ),
                      const SizedBox(height: kSpacingM),
                      if (agreementAccepted)
                        Text(
                          acceptedAt != null
                              ? 'Accepted on ${acceptedAt.toString()}'
                              : 'Accepted',
                          style: const TextStyle(
                            color: kSuccess,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        ModernButton(
                          label: 'Accept Agreement',
                          onPressed: _acceptAgreement,
                          isLoading: _isSavingAgreement,
                          isEnabled: _hasConfirmedTerms,
                          isFullWidth: true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: kSpacingL),
          if (_errorMessage != null)
            ModernCard(
              backgroundColor: kSurfaceVariant,
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: kErrorText),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOpportunitiesTab() {
    final isBlocked =
        (_profile['investmentBlacklisted'] ?? false) ||
        !(_profile['investmentAgreementAccepted'] ?? false);

    return RefreshIndicator(
      onRefresh: _loadInvestorData,
      child: ListView(
        padding: const EdgeInsets.all(kSpacingL),
        children: [
          if (isBlocked)
            ModernCard(
              backgroundColor: kSurfaceVariant,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Action is currently unavailable',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: kSpacingS),
                  Text(
                    (_profile['investmentBlacklisted'] ?? false)
                        ? 'Your investor account is temporarily restricted for this month.'
                        : 'Please accept the investor agreement first to unlock opportunities.',
                    style: const TextStyle(color: kTextSecondary),
                  ),
                ],
              ),
            )
          else
            ModernCard(
              child: Row(
                children: [
                  const Icon(Icons.insights, color: kPrimary),
                  const SizedBox(width: kSpacingM),
                  Expanded(
                    child: Text(
                      'You can review and respond to investment opportunities below. Accepted deals will appear in your invested records.',
                      style: const TextStyle(color: kTextSecondary),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: kSpacingL),
          if (_opportunities.isEmpty)
            ModernCard(
              child: const Text(
                'No opportunities are available right now. Admin-assigned or newly approved requests will appear here. Supplier rejected requests that admins re-route to investors will also show up here.',
                style: TextStyle(color: kTextSecondary),
              ),
            )
          else
            ..._opportunities.map((opportunity) {
              final opportunityId = (opportunity['_id'] ?? opportunity['id'])
                  .toString();
              final title = opportunity['title'] ?? 'Opportunity';
              final sector = opportunity['sector'] ?? 'N/A';
              final amount = opportunity['amount'] ?? 'N/A';
              final roi = opportunity['roi'] ?? 'N/A';
              final duration = opportunity['duration'] ?? 'Flexible';
              final description =
                  opportunity['description'] ?? 'No description provided.';
              final assignedAdmin =
                  opportunity['assignedAdmin'] ?? 'Admin Team';
              final status = opportunity['status'] ?? 'open';

              final isActionable =
                  (opportunity['investorCanAct'] ?? true) &&
                  !(opportunity['investmentBlacklisted'] ?? false);

              return Padding(
                padding: const EdgeInsets.only(bottom: kSpacingM),
                child: ModernCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: kSpacingM,
                              vertical: kSpacingXS,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'accepted'
                                  ? kSuccess.withValues(alpha: 0.12)
                                  : status == 'rejected'
                                  ? kSurfaceVariant
                                  : kSurfaceVariant,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              status.toString().toUpperCase(),
                              style: TextStyle(
                                color: status == 'accepted'
                                    ? kSuccess
                                    : status == 'rejected'
                                    ? kErrorText
                                    : kTextSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        '$sector • $amount',
                        style: const TextStyle(
                          color: kPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        'ROI: $roi • Duration: $duration',
                        style: const TextStyle(color: kTextSecondary),
                      ),
                      const SizedBox(height: kSpacingM),
                      Text(
                        description,
                        style: const TextStyle(
                          color: kTextPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: kSpacingM),
                      Text(
                        'Assigned admin: $assignedAdmin',
                        style: const TextStyle(color: kTextSecondary),
                      ),
                      const SizedBox(height: kSpacingL),
                      if (status == 'accepted')
                        Container(
                          padding: const EdgeInsets.all(kSpacingM),
                          decoration: BoxDecoration(
                            color: kSuccess.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              kBorderRadiusMedium,
                            ),
                          ),
                          child: const Text(
                            'This opportunity is accepted and will appear in your Invested Records. Admin will update status (Active/Cancelled/Completed).',
                            style: TextStyle(color: kSuccess),
                          ),
                        )
                      else if (status == 'rejected')
                        Container(
                          padding: const EdgeInsets.all(kSpacingM),
                          decoration: BoxDecoration(
                            color: kSurfaceVariant,
                            borderRadius: BorderRadius.circular(
                              kBorderRadiusMedium,
                            ),
                          ),
                          child: const Text(
                            'This opportunity was rejected and will not appear in your active queue.',
                            style: TextStyle(color: kErrorText),
                          ),
                        )
                      else if (isActionable)
                        Row(
                          children: [
                            Expanded(
                              child: ModernButton(
                                label: 'Accept',
                                onPressed: () =>
                                    _acceptOpportunity(opportunity),
                                variant: ButtonVariant.success,
                                isLoading: _isSubmittingAction,
                              ),
                            ),
                            const SizedBox(width: kSpacingM),
                            Expanded(
                              child: ModernButton(
                                label: 'Reject',
                                onPressed: () =>
                                    _rejectOpportunity(opportunity),
                                variant: ButtonVariant.danger,
                                isLoading: _isSubmittingAction,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'This opportunity cannot be processed right now.',
                          style: TextStyle(
                            color: status == 'accepted'
                                ? kSuccess
                                : kTextSecondary,
                          ),
                        ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        'Internal ID: $opportunityId',
                        style: const TextStyle(
                          fontSize: 12,
                          color: kTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRecordsTab() {
    return RefreshIndicator(
      onRefresh: _loadInvestorData,
      child: ListView(
        padding: const EdgeInsets.all(kSpacingL),
        children: [
          ModernCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Invested Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: kSpacingS),
                const Text(
                  'Accepted opportunities appear here. Admin can change each record status to Active, Cancelled or Completed; the status shown below reflects the admin decision.',
                  style: TextStyle(color: kTextSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: kSpacingL),
          if (_records.isEmpty)
            ModernCard(
              child: const Text(
                'No invested records yet.',
                style: TextStyle(color: kTextSecondary),
              ),
            )
          else
            ..._records.map((record) {
              final title = record['title'] ?? 'Investment';
              final amount = record['amount'] ?? 'N/A';
              final status = record['status'] ?? 'accepted';
              final updatedAt = record['updatedAt'] ?? '';
              return Padding(
                padding: const EdgeInsets.only(bottom: kSpacingM),
                child: ModernCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        amount,
                        style: const TextStyle(
                          color: kPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        'Status: $status',
                        style: const TextStyle(color: kTextSecondary),
                      ),
                      const SizedBox(height: kSpacingS),
                      Text(
                        'Updated: $updatedAt',
                        style: const TextStyle(
                          color: kTextTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return RefreshIndicator(
      onRefresh: _loadInvestorData,
      child: ListView(
        padding: const EdgeInsets.all(kSpacingL),
        children: [
          Row(
            children: [
              Expanded(
                child: ModernStatCard(
                  label: 'Agreement',
                  value: (_profile['investmentAgreementAccepted'] ?? false)
                      ? 'Accepted'
                      : 'Pending',
                  icon: Icons.fact_check,
                  iconColor: kSuccess,
                ),
              ),
              const SizedBox(width: kSpacingM),
              Expanded(
                child: ModernStatCard(
                  label: 'Rejections',
                  value: (_profile['monthlyRejectionCount'] ?? 0).toString(),
                  icon: Icons.report_problem,
                  iconColor: kWarning,
                ),
              ),
            ],
          ),
          const SizedBox(height: kSpacingM),
          ModernStatCard(
            label: 'Blacklist Status',
            value: (_profile['investmentBlacklisted'] ?? false)
                ? 'Restricted'
                : 'Active',
            icon: Icons.security,
            iconColor: (_profile['investmentBlacklisted'] ?? false)
                ? kErrorText
                : kPrimary,
          ),
          const SizedBox(height: kSpacingL),
          ModernCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Business Name',
                  controller: _businessNameController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Authorized Person',
                  controller: _authorizedPersonController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Contact',
                  controller: _contactController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Location',
                  controller: _locationController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Website',
                  controller: _websiteController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Investment Capacity',
                  controller: _investmentCapacityController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Monthly Business',
                  controller: _monthlyBusinessController,
                ),
                const SizedBox(height: kSpacingL),
                ModernTextInput(
                  label: 'Description',
                  controller: _descriptionController,
                  maxLines: 4,
                ),
                const SizedBox(height: kSpacingL),
                ModernButton(
                  label: 'Save Profile',
                  onPressed: _saveProfile,
                  isLoading: _isSavingProfile,
                  isFullWidth: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
