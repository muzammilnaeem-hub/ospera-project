import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';
import '../services/auth_service.dart';

class AdminMessageThreadScreen extends StatefulWidget {
  final String messageId;
  final Map<String, dynamic> message;

  const AdminMessageThreadScreen({
    Key? key,
    required this.messageId,
    required this.message,
  }) : super(key: key);

  @override
  State<AdminMessageThreadScreen> createState() =>
      _AdminMessageThreadScreenState();
}

class _AdminMessageThreadScreenState extends State<AdminMessageThreadScreen> {
  late Map<String, dynamic> _message;
  final TextEditingController _replyController = TextEditingController();
  bool _isLoading = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _message = widget.message;
    _loadMessageThread();
  }

  Future<void> _loadMessageThread() async {
    try {
      setState(() => _isLoading = true);
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse(
          '${getBaseUrl()}/api/messages/admin/message/${widget.messageId}',
        ),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _message = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print('Error loading message thread: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendReply() async {
    final reply = _replyController.text.trim();

    if (reply.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a reply message'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse(
          '${getBaseUrl()}/api/messages/admin/reply/${widget.messageId}',
        ),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'replyMessage': reply}),
      );

      if (response.statusCode == 200) {
        final updatedMessage = jsonDecode(response.body);
        setState(() {
          _message = updatedMessage['message'];
        });
        _replyController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reply sent successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error['msg'] ?? 'Failed to send reply'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Message Thread',
          style: TextStyle(color: kTextPrimary),
        ),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
      ),
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Original Message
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
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: kGradientStart,
                                  child: Text(
                                    (_message['senderName'] ?? 'U')[0]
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
                                        _message['senderName'] ?? 'Unknown',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: kTextPrimary,
                                        ),
                                      ),
                                      Text(
                                        _message['senderRole']?.toUpperCase() ??
                                            'USER',
                                        style: const TextStyle(
                                          color: kGradientStart,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _message['senderEmail'] ?? 'N/A',
                              style: const TextStyle(
                                color: kGradientEnd,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Divider(color: kGradientStart.withOpacity(0.3)),
                            const SizedBox(height: 12),
                            if ((_message['subject'] ?? '').isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Subject',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: kGradientStart,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _message['subject'] ?? '',
                                    style: const TextStyle(
                                      color: kTextPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            Text(
                              'Message',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: kGradientStart,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _message['message'] ?? '',
                              style: const TextStyle(
                                color: kTextSecondary,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                _formatDate(_message['timestamp']),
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

                  // Replies
                  if ((_message['replies'] as List?)?.isNotEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(color: kGradientStart),
                          const SizedBox(height: 8),
                          Text(
                            'Replies',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kGradientStart,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...(((_message['replies'] as List?) ?? []).map((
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
                          }).toList()),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Reply Input
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kNeutralDivider,
                      border: Border(top: BorderSide(color: kGradientStart)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Send Reply',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: kGradientStart,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _replyController,
                          style: const TextStyle(color: kTextPrimary),
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Type your reply...',
                            hintStyle: const TextStyle(color: kTextSecondary),
                            filled: true,
                            fillColor: kBackground,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: kGradientStart,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: kGradientStart,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSending ? null : _sendReply,
                            icon: const Icon(Icons.send),
                            label: Text(
                              _isSending ? 'Sending...' : 'Send Reply',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kGradientStart,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              disabledBackgroundColor: kTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String _formatDate(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final dateTime = DateTime.parse(timestamp);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }
}
