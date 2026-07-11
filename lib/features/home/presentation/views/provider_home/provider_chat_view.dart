import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

import 'chat_appbar_input.dart';
import 'chat_bubbles.dart';
import 'chat_theme.dart';
import 'chat_widgets.dart';

class ProviderChatView extends StatefulWidget {
  final String requestId;
  final String customerName;
  final String status;

  const ProviderChatView({
    super.key,
    required this.requestId,
    required this.customerName,
    required this.status,
  });

  @override
  State<ProviderChatView> createState() => _ProviderChatViewState();
}

class _ProviderChatViewState extends State<ProviderChatView> {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _messageCtrl = TextEditingController();
  final _scrollCtrl  = ScrollController();

  // ── State ──────────────────────────────────────────────────────────────────
  List<dynamic> _messages      = [];
  late String   _currentStatus;
  bool          _isSending     = false;
  bool          _isLoading     = true;
  bool          _isUploading   = false;
  String?       _providerId;
  String?       _providerName;
  Timer?        _refreshTimer;

  // ── Helpers ────────────────────────────────────────────────────────────────
  bool get _canChat   => _currentStatus == 'ChatOpen';
  bool get _isClosed  => _currentStatus == 'ChatClosed';
  bool get _isPending => _currentStatus == 'PaymentSubmitted';

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
    _init();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Init ───────────────────────────────────────────────────────────────────
  Future<void> _init() async {
    _providerId   = await TokenStorage.getUserId();
    _providerName = await TokenStorage.getName();
    await _fetchMessages();
    if (_canChat) _startPolling();
  }

  void _startPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _fetchMessages(),
    );
  }

  // ── Network ────────────────────────────────────────────────────────────────
  Future<void> _fetchMessages() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerChatMessages(widget.requestId),
      );
      if (mounted) {
        setState(() {
          _messages  = res.data as List<dynamic>? ?? [];
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendText() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    _messageCtrl.clear();
    try {
      final formData = FormData.fromMap({
        'RequestId':  widget.requestId,
        'SenderId':   _providerId ?? '',
        'SenderName': _providerName ?? 'Provider',
        'Message':    text,
      });
      await DioClient.dio.post(ApiConstants.providerChatSend, data: formData);
      await _fetchMessages();
    } catch (_) {
      _snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _sendFile(File file, String fileName, String mime) async {
    setState(() => _isUploading = true);
    try {
      final formData = FormData.fromMap({
        'RequestId':  widget.requestId,
        'SenderId':   _providerId ?? '',
        'SenderName': _providerName ?? 'Provider',
        'File': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          contentType: DioMediaType.parse(mime),
        ),
      });
      await DioClient.dio.post(ApiConstants.providerChatSend, data: formData);
      await _fetchMessages();
    } catch (_) {
      _snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _requestAdditionalPayment(double amount) async {
    try {
      await DioClient.dio.post(
        ApiConstants.providerRequestPayment,
        data: {
          'requestId':  widget.requestId,
          'providerId': _providerId,
          'amount':     amount,
        },
      );
      setState(() => _currentStatus = 'PaymentSubmitted');
      _refreshTimer?.cancel();
      _snack(S.of(context).paymentRequestSent, Colors.orange);
      await _fetchMessages();
    } on DioException catch (e) {
      _snack(
        e.response?.data?['message'] ?? S.of(context).generalError,
        Colors.red,
      );
    }
  }

  Future<void> _downloadAndOpen(dynamic msg) async {
    final fileUrl  = msg['fileUrl']  as String?;
    final fileName = msg['fileName'] as String? ?? 'file';
    if (fileUrl == null) return;
    _snack(S.of(context).downloading_file, ChatTheme.primary);
    try {
      final dir      = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/$fileName';
      await DioClient.dio.download(
          '${ApiConstants.baseUrl}$fileUrl', savePath);
      await OpenFile.open(savePath);
    } catch (_) {
      _snack(S.of(context).download_failed, Colors.red);
    }
  }

  // ── Pickers ────────────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    Navigator.pop(context);
    final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    final ext  = picked.name.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    await _sendFile(File(picked.path), picked.name, mime);
  }

  Future<void> _pickFile() async {
    Navigator.pop(context);
    final result = await FilePicker.pickFiles(allowMultiple: false);
    if (result == null || result.files.single.path == null) return;
    final pf   = result.files.single;
    final mime = _mimeFromExt(pf.extension ?? '');
    await _sendFile(File(pf.path!), pf.name, mime);
  }

  String _mimeFromExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':  return 'application/pdf';
      case 'doc':  return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument'
            '.wordprocessingml.document';
      case 'png':  return 'image/png';
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      default:     return 'application/octet-stream';
    }
  }

  // ── Bottom sheets ──────────────────────────────────────────────────────────
  void _showAttachSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: ChatTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              const SizedBox(height: 20),
              Text(
                S.of(context).attach_file,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AttachOption(
                    icon:  Icons.image_rounded,
                    label: S.of(context).gallery,
                    color: Colors.green,
                    onTap: _pickImage,
                  ),
                  AttachOption(
                    icon:  Icons.insert_drive_file_rounded,
                    label: S.of(context).document,
                    color: Colors.blue,
                    onTap: _pickFile,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRequestMoneyDialog() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ChatTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _sheetHandle()),
            const SizedBox(height: 20),

            // ── Header ──────────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.attach_money_rounded,
                      color: Colors.orange, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    S.of(context).requestAdditionalPayment,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              S.of(context).requestAdditionalPaymentDesc,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 20),

            // ── Amount field ─────────────────────────────────────────────
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: S.of(context).enterAmount,
                prefixIcon: const Icon(Icons.attach_money_rounded,
                    color: ChatTheme.primary),
                filled: true,
                fillColor: const Color(0xFFF7F8F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFFE8ECF4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: ChatTheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Send button ──────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(ctrl.text.trim());
                  if (amount == null || amount <= 0) return;
                  Navigator.pop(context);
                  await _requestAdditionalPayment(amount);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  S.of(context).sendPaymentRequest,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Utility ────────────────────────────────────────────────────────────────
  Widget _sheetHandle() => Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      );

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatTheme.bg,
      appBar: ProviderChatAppBar(
        customerName:   widget.customerName,
        currentStatus:  _currentStatus,
        onRequestMoney: _showRequestMoneyDialog,
      ),
      body: Column(
        children: [
          // ── Status banners ───────────────────────────────────────────────
          if (_isPending)
            ChatBanner(
              icon:  Icons.hourglass_top_rounded,
              text:  S.of(context).awaitingPaymentFromCustomer,
              color: Colors.orange,
            ),
          if (_isClosed)
            ChatBanner(
              icon:  Icons.lock_rounded,
              text:  S.of(context).chat_closed_by_admin,
              color: Colors.red.shade600,
            ),

          // ── Messages list ────────────────────────────────────────────────
          Expanded(child: _buildBody()),

          // ── Input bar (includes upload progress) ─────────────────────────
          ChatInputBar(
            controller:  _messageCtrl,
            canChat:     _canChat,
            isClosed:    _isClosed,
            isSending:   _isSending,
            isUploading: _isUploading,
            onSend:      _sendText,
            onAttach:    _showAttachSheet,
          ),
        ],
      ),
    );
  }

  // ── Body / message list ────────────────────────────────────────────────────
  Widget _buildBody() {
    if (!_canChat && _messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isClosed
                  ? Icons.lock_rounded
                  : Icons.hourglass_top_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _isClosed
                    ? S.of(context).chat_closed_by_admin
                    : S.of(context).awaitingPaymentFromCustomer,
                style:
                    TextStyle(color: Colors.grey.shade500, fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: ChatTheme.primary));
    }

    if (_messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              S.of(context).no_messages_yet,
              style:
                  TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      itemCount: _messages.length,
      itemBuilder: (_, i) => _buildMessageItem(_messages[i]),
    );
  }

  // ── Message item ───────────────────────────────────────────────────────────
  Widget _buildMessageItem(dynamic msg) {
    final bool   isMe = msg['senderId'].toString() == _providerId;
    final String type = msg['messageType'] as String? ?? 'text';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.74,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Sender name (other person only)
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  msg['senderName'] ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: ChatTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            // Bubble
            if (type == 'payment_request')
              PaymentRequestBubble(message: msg['message'] ?? '')
            else if (type == 'file')
              FileBubble(
                msg:   msg,
                isMe:  isMe,
                onTap: () => _downloadAndOpen(msg),
              )
            else
              TextBubble(
                message: msg['message'] ?? '',
                isMe:    isMe,
              ),

            // Timestamp
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                _formatTime(msg['sentAt']?.toString()),
                style: TextStyle(
                    fontSize: 10, color: Colors.grey.shade400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}