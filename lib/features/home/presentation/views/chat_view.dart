// FILE: lib/features/home/presentation/views/chat_view.dart

import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

class ChatView extends StatefulWidget {
  final String requestId;
  final String status;
  final String price;

  const ChatView({
    super.key,
    required this.requestId,
    required this.status,
    required this.price,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _messageCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<dynamic> messages = [];
  late String currentStatus;
  bool isSending = false;
  bool isLoadingMessages = true;
  bool isUploadingFile = false;
  String? currentUserId;
  String? currentUserName;
  Timer? _refreshTimer;

  // ── Status helpers ─────────────────────────────────────────────────────────
  bool get _canChat => currentStatus == "ChatOpen";
  bool get _isPending => currentStatus == "PaymentSubmitted";
  bool get _isClosed => currentStatus == "ChatClosed";
  bool get _needsPay => currentStatus == "Approved From Customer";

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg = Color(0xFFF0F4F3);
  static const _primary = Color(0xFF007052);
  static const _myBubble = Color(0xFF007052);
  static const _surface = Colors.white;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status;
    _init();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    currentUserId = await TokenStorage.getUserId();
    currentUserName = await TokenStorage.getName();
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

  Future<void> _fetchMessages() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.getMessages(widget.requestId),
      );
      if (mounted) {
        setState(() {
          messages = res.data as List<dynamic>;
          isLoadingMessages = false;
        });
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) setState(() => isLoadingMessages = false);
    }
  }

  // ── Send text ───────────────────────────────────────────────────────────────
  Future<void> _sendText() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty || isSending) return;
    setState(() => isSending = true);
    _messageCtrl.clear();
    try {
      final formData = FormData.fromMap({
        "RequestId": widget.requestId,
        "SenderId": currentUserId ?? "",
        "SenderName": currentUserName ?? "Customer",
        "Message": text,
      });
      await DioClient.dio.post(ApiConstants.sendMessage, data: formData);
      await _fetchMessages();
    } catch (_) {
      _snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  // ── Send file (image from camera/gallery or any file) ──────────────────────
  Future<void> _sendFile(File file, String fileName, String mimeType) async {
    setState(() => isUploadingFile = true);
    try {
      final formData = FormData.fromMap({
        "RequestId": widget.requestId,
        "SenderId": currentUserId ?? "",
        "SenderName": currentUserName ?? "Customer",
        "File": await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          contentType: DioMediaType.parse(mimeType),
        ),
      });
      await DioClient.dio.post(ApiConstants.sendMessage, data: formData);
      await _fetchMessages();
    } catch (_) {
      _snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => isUploadingFile = false);
    }
  }

  // ── Pick image ──────────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    Navigator.pop(context); // close bottom sheet
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;
    final file = File(picked.path);
    final fileName = picked.name;
    final ext = fileName.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    await _sendFile(file, fileName, mime);
  }

  // ── Pick any file ───────────────────────────────────────────────────────────
  Future<void> _pickAnyFile() async {
    Navigator.pop(context);
    final result = await FilePicker.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    final pf = result.files.single;
    final file = File(pf.path!);
    final fileName = pf.name;
    final mime = pf.extension != null
        ? _mimeFromExt(pf.extension!)
        : 'application/octet-stream';
    await _sendFile(file, fileName, mime);
  }

  String _mimeFromExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  // ── Download & open file ────────────────────────────────────────────────────
  Future<void> _downloadAndOpen(dynamic msg) async {
    final fileUrl = msg['fileUrl'] as String?;
    final fileName = msg['fileName'] as String? ?? 'file';
    if (fileUrl == null) return;

    _snack(S.of(context).downloading_file, _primary);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/$fileName';
      await DioClient.dio.download('${ApiConstants.baseUrl}$fileUrl', savePath);
      await OpenFile.open(savePath);
    } catch (_) {
      _snack(S.of(context).download_failed, Colors.red);
    }
  }

  // ── Attachment bottom sheet ─────────────────────────────────────────────────
  void _showAttachSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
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
                  _attachOption(
                    icon: Icons.image_rounded,
                    label: S.of(context).gallery,
                    color: Colors.green,
                    onTap: _pickImage,
                  ),
                  _attachOption(
                    icon: Icons.insert_drive_file_rounded,
                    label: S.of(context).document,
                    color: Colors.blue,
                    onTap: _pickAnyFile,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  // ── BUILD ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (_isPending)
            _buildBanner(
              icon: Icons.hourglass_top_rounded,
              text: S.of(context).awaiting_admin_approval,
              color: const Color(0xFF2563EB),
            ),
          if (_isClosed)
            _buildBanner(
              icon: Icons.lock_rounded,
              text: S.of(context).chat_closed_by_admin,
              color: Colors.red.shade600,
            ),
          if (_needsPay)
            _buildBanner(
              icon: Icons.payment_rounded,
              text: S.of(context).must_pay_to_chat,
              color: Colors.orange,
            ),
          Expanded(child: _buildBody()),
          if (isUploadingFile) _buildUploadProgress(),
          _buildInput(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    String subtitle;
    Color subtitleColor;

    if (_canChat) {
      subtitle = S.of(context).connected;
      subtitleColor = Colors.green;
    } else if (_isPending) {
      subtitle = S.of(context).awaiting_admin_approval;
      subtitleColor = Colors.blue;
    } else if (_isClosed) {
      subtitle = S.of(context).chat_closed_by_admin;
      subtitleColor = Colors.red;
    } else {
      subtitle = S.of(context).awaiting_payment;
      subtitleColor = Colors.orange;
    }

    return AppBar(
      backgroundColor: _surface,
      elevation: 0.5,
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: _primary.withOpacity(0.1),
            child: const Icon(
              Icons.support_agent_rounded,
              color: _primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).chat_with_provider,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: subtitleColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (!_canChat) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isClosed ? Icons.lock_rounded : Icons.lock_outline_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 14),
            Text(
              _isClosed
                  ? S.of(context).chat_closed_by_admin
                  : S.of(context).chat_locked_payment,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (isLoadingMessages) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              S.of(context).no_messages_yet,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      itemCount: messages.length,
      itemBuilder: (_, i) => _buildMessageItem(messages[i]),
    );
  }

  // ── Message item router ─────────────────────────────────────────────────────
  Widget _buildMessageItem(dynamic msg) {
    final bool isMe = msg['senderId'].toString() == currentUserId;
    final String type = msg['messageType'] as String? ?? 'text';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.74,
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  msg['senderName'] ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            type == 'file'
                ? _buildFileBubble(msg, isMe)
                : _buildTextBubble(msg, isMe),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                _formatTime(msg['sentAt']?.toString()),
                style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Text bubble ────────────────────────────────────────────────────────────
  Widget _buildTextBubble(dynamic msg, bool isMe) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? _myBubble : _surface,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMe ? 18 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        msg['message'] ?? '',
        style: TextStyle(
          color: isMe ? Colors.white : const Color(0xFF1E293B),
          fontSize: 14,
          height: 1.45,
        ),
      ),
    );
  }

  // ── File bubble ─────────────────────────────────────────────────────────────
  Widget _buildFileBubble(dynamic msg, bool isMe) {
    final fileName = msg['fileName'] as String? ?? S.of(context).file;
    final mimeType = msg['fileMimeType'] as String? ?? '';
    final isImage = mimeType.startsWith('image/');

    return GestureDetector(
      onTap: () => _downloadAndOpen(msg),
      child: Container(
        decoration: BoxDecoration(
          color: isMe ? _myBubble : _surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isImage
            ? _buildImagePreview(msg, isMe)
            : _buildDocPreview(fileName, isMe),
      ),
    );
  }

  // ── Image preview ───────────────────────────────────────────────────────────
  Widget _buildImagePreview(dynamic msg, bool isMe) {
    final fileUrl = msg['fileUrl'] as String?;
    final fullUrl = fileUrl != null ? '${ApiConstants.baseUrl}$fileUrl' : null;

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(18),
        topRight: const Radius.circular(18),
        bottomLeft: Radius.circular(isMe ? 18 : 4),
        bottomRight: Radius.circular(isMe ? 4 : 18),
      ),
      child: Stack(
        children: [
          fullUrl != null
              ? Image.network(
                  fullUrl,
                  width: 220,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _docFallback(isMe),
                )
              : _docFallback(isMe),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.download_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Document preview ────────────────────────────────────────────────────────
  Widget _buildDocPreview(String fileName, bool isMe) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isMe
                  ? Colors.white.withOpacity(0.2)
                  : _primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.insert_drive_file_rounded,
              color: isMe ? Colors.white : _primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: TextStyle(
                    color: isMe ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.download_rounded,
                      size: 13,
                      color: isMe ? Colors.white70 : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      S.of(context).tap_to_download,
                      style: TextStyle(
                        fontSize: 11,
                        color: isMe ? Colors.white70 : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _docFallback(bool isMe) => Container(
    width: 220,
    height: 100,
    color: isMe ? _myBubble : Colors.grey.shade100,
    child: Icon(
      Icons.broken_image_rounded,
      color: isMe ? Colors.white54 : Colors.grey.shade400,
    ),
  );

  // ── Upload progress ─────────────────────────────────────────────────────────
  Widget _buildUploadProgress() {
    return Container(
      color: _surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: _primary),
          ),
          const SizedBox(width: 12),
          Text(
            S.of(context).uploading_file,
            style: const TextStyle(color: _primary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ── Banner ──────────────────────────────────────────────────────────────────
  Widget _buildBanner({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Input bar ───────────────────────────────────────────────────────────────
  Widget _buildInput() {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 10,
        left: 12,
        right: 12,
        top: 10,
      ),
      decoration: BoxDecoration(
        color: _surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Attach button
          if (_canChat)
            _InputIconBtn(
              icon: Icons.attach_file_rounded,
              color: Colors.grey.shade600,
              onTap: _showAttachSheet,
            ),
          const SizedBox(width: 6),

          // Text field
          Expanded(
            child: TextField(
              controller: _messageCtrl,
              enabled: _canChat,
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendText(),
              decoration: InputDecoration(
                hintText: _canChat
                    ? S.of(context).type_message
                    : _isClosed
                    ? S.of(context).chat_closed_by_admin
                    : S.of(context).chat_locked,
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled: true,
                fillColor: _canChat
                    ? Colors.grey.shade100
                    : Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _canChat ? _primary : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: isSending
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : IconButton(
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _canChat ? _sendText : null,
                  ),
          ),
        ],
      ),
    );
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
}

// ── Small helper widget ────────────────────────────────────────────────────
class _InputIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _InputIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    ),
  );
}
