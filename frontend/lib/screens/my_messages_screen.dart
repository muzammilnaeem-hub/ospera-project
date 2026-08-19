import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../constants.dart';
import '../services/auth_service.dart';

class MyMessagesScreen extends StatefulWidget {
  const MyMessagesScreen({Key? key}) : super(key: key);

  @override
  State<MyMessagesScreen> createState() => _MyMessagesScreenState();
}

class _MyMessagesScreenState extends State<MyMessagesScreen> {
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  late Timer _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadMyMessages();
    // Auto-refresh every 5 seconds to check for new replies
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _loadMyMessages();
    });
  }

  Future<void> _loadMyMessages() async {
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
        setState(() {
          _messages = List<Map<String, dynamic>>.from(data['messages'] ?? []);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading my messages: $e');
      setState(() => _isLoading = false);
    }
  }

  void _openMessageThread(Map<String, dynamic> message) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyMessageThreadScreen(message: message),
      ),
    );
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Messages', style: TextStyle(color: kTextPrimary)),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: kTextPrimary),
            onPressed: _loadMyMessages,
          ),
        ],
      ),
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: kGradientStart),
            )
          : _messages.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.mail_outline,
                    size: 80,
                    color: kGradientStart.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No messages yet',
                    style: TextStyle(fontSize: 18, color: kTextSecondary),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final hasReplies =
                    (message['replies'] as List?)?.isNotEmpty ?? false;

                return GestureDetector(
                  onTap: () => _openMessageThread(message),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: kNeutralDivider,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message['subject'] ?? 'No subject',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: kTextPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(message['createdAt']),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (hasReplies)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kGradientEnd,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Replied',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            message['message'] ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              color: kTextSecondary,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (hasReplies) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: kGradientStart.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Latest Reply:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: kGradientStart,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    (message['replies'] as List)
                                            .last['replyMessage'] ??
                                        'No reply text',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: kTextPrimary,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// Message Thread View for Stakeholders
class MyMessageThreadScreen extends StatefulWidget {
  final Map<String, dynamic> message;

  const MyMessageThreadScreen({Key? key, required this.message})
    : super(key: key);

  @override
  State<MyMessageThreadScreen> createState() => _MyMessageThreadScreenState();
}

class _MyMessageThreadScreenState extends State<MyMessageThreadScreen> {
  late Map<String, dynamic> _message;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _message = widget.message;
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Message Details',
          style: TextStyle(color: kTextPrimary),
        ),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
      ),
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: kGradientStart),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Your Original Message
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: kNeutralDivider,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Message',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: kGradientStart,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _message['subject'] ?? 'No subject',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: kTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _message['message'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: kTextSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                _formatDate(_message['createdAt']),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: kTextSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Admin Replies
                  if ((_message['replies'] as List?)?.isNotEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(color: kGradientStart),
                          const SizedBox(height: 8),
                          Text(
                            'Admin Replies (${((_message['replies'] as List?)?.length ?? 0)})',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: kGradientStart,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...((_message['replies'] as List?) ?? []).map((
                            reply,
                          ) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                color: kGradientStart.withOpacity(0.1),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor: kGradientStart,
                                            child: Text(
                                              (reply['adminName'] ?? 'A')[0]
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                color: kTextPrimary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  reply['adminName'] ?? 'Admin',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: kTextPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  reply['adminEmail'] ?? 'N/A',
                                                  style: const TextStyle(
                                                    color: kGradientEnd,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        reply['replyMessage'] ?? '',
                                        style: const TextStyle(
                                          color: kTextPrimary,
                                          height: 1.5,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Text(
                                          _formatDate(reply['replyDate']),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: kTextSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No replies yet. Admin will respond soon.',
                          style: TextStyle(color: kTextSecondary, fontSize: 13),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
