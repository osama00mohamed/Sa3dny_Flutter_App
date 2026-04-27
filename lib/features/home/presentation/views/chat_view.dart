import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

class ChatView extends StatefulWidget {
  final String requestId;
  final String status;
  final String price;

  const ChatView({super.key, required this.requestId, required this.status, required this.price});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<dynamic> messages = [];
  late String currentStatus;
  bool isProcessing = false;
  bool isSending = false;
  bool isLoadingMessages = true;
  String? currentUserId;
  String? currentUserName;
  Timer? _refreshTimer;

  bool get isPaid => currentStatus == "Paid";

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status;
    _loadUserData();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    currentUserId = await TokenStorage.getUserId();
    currentUserName = await TokenStorage.getName();
    await _fetchMessages();
    if (isPaid) _startPolling();
  }

  void _startPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchMessages());
  }

  Future<void> _fetchMessages() async {
    try {
      final response = await DioClient.dio.get('/api/Customer/chat/${widget.requestId}');
      if (mounted) {
        setState(() {
          messages = response.data;
          isLoadingMessages = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) setState(() => isLoadingMessages = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || isSending) return;

    setState(() => isSending = true);
    _messageController.clear();

    try {
      await DioClient.dio.post('/api/Customer/chat/send', data: {
        "requestId": widget.requestId,
        "senderId": currentUserId ?? "",
        "senderName": currentUserName ?? "Customer",
        "message": text,
      });
      await _fetchMessages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).send_message_fail), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  Future<void> _processPayment() async {
    setState(() => isProcessing = true);
    try {
      final response = await DioClient.dio.post('/api/Customer/customer-pay', data: {"requestId": widget.requestId});
      if (response.statusCode == 200) {
        setState(() { currentStatus = "Paid"; isProcessing = false; });
        _startPolling();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).payment_success), backgroundColor: const Color(0xFF007052)));
        }
      }
    } catch (e) {
      setState(() => isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).payment_failed), backgroundColor: Colors.red));
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F3),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.of(context).chat_with_provider, style: const TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold)),
            Text(isPaid ? S.of(context).connected : S.of(context).awaiting_payment, style: TextStyle(fontSize: 12, color: isPaid ? Colors.green : Colors.orange)),
          ],
        ),
        backgroundColor: Colors.white, elevation: 0.5, iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          if (!isPaid) _buildPaymentBanner(),
          Expanded(
            child: isPaid 
              ? (isLoadingMessages ? const Center(child: CircularProgressIndicator(color: Color(0xFF007052))) : 
                (messages.isEmpty ? Center(child: Text(S.of(context).no_messages_yet, style: TextStyle(color: Colors.grey.shade500, fontSize: 15))) :
                ListView.builder(controller: _scrollController, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), itemCount: messages.length, itemBuilder: (context, index) => _buildMessageBubble(messages[index]))))
              : Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.lock_outline, size: 60, color: Colors.grey.shade400), const SizedBox(height: 12), Text(S.of(context).chat_locked_payment, style: TextStyle(color: Colors.grey.shade500, fontSize: 15))])),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(dynamic msg) {
    final bool isMe = msg['senderId'] == currentUserId;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe) Padding(padding: const EdgeInsets.only(bottom: 4, left: 4), child: Text(msg['senderName'] ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF007052), fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF007052) : Colors.white,
                borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(isMe ? 18 : 4), bottomRight: Radius.circular(isMe ? 4 : 18)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Text(msg['message'] ?? '', style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 14, height: 1.4)),
            ),
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(_formatTime(msg['sentAt']), style: TextStyle(fontSize: 11, color: Colors.grey.shade500))),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentBanner() {
    return Container(
      width: double.infinity, margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orange.shade200)),
      child: Column(children: [
        Row(children: [
          const Icon(Icons.lock_clock_rounded, color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Text("${S.of(context).price_offer}: ${widget.price} ${S.of(context).egp}\n${S.of(context).must_pay_to_chat}", style: const TextStyle(fontSize: 13, height: 1.5))),
        ]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: isProcessing ? null : _processPayment, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 13)), child: isProcessing ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(S.of(context).pay_now, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)))),
      ]),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 10, left: 16, right: 16, top: 10),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -3))]),
      child: Row(children: [
        Expanded(child: TextField(controller: _messageController, enabled: isPaid, maxLines: null, decoration: InputDecoration(hintText: isPaid ? S.of(context).type_message : S.of(context).chat_locked, filled: true, fillColor: isPaid ? Colors.grey.shade100 : Colors.grey.shade200, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12)))),
        const SizedBox(width: 10),
        CircleAvatar(radius: 24, backgroundColor: isPaid ? const Color(0xFF007052) : Colors.grey.shade400, child: isSending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : IconButton(icon: const Icon(Icons.send, color: Colors.white, size: 20), onPressed: isPaid ? _sendMessage : null)),
      ]),
    );
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) { return ''; }
  }
}