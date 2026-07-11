import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/generated/l10n.dart';

// ── Chat Bubble ────────────────────────────────────────────────────────────

class ChatBubble extends StatelessWidget {
  final dynamic message;
  final bool isMe;
  final String? currentUserId;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.currentUserId,
  });

  static const _primary   = Color(0xFF007052);


  @override
  Widget build(BuildContext context) {
    final String type = message['messageType'] as String? ?? 'text';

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
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  message['senderName'] ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            type == 'file'
                ? ChatFileMessage(message: message, isMe: isMe)
                : _TextBubble(message: message, isMe: isMe),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                _formatTime(message['sentAt']?.toString()),
                style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
              ),
            ),
          ],
        ),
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

class _TextBubble extends StatelessWidget {
  final dynamic message;
  final bool isMe;
  const _TextBubble({required this.message, required this.isMe});

  static const _myBubble = Color(0xFF007052);
  static const _surface  = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? _myBubble : _surface,
        borderRadius: BorderRadius.only(
          topLeft:     const Radius.circular(18),
          topRight:    const Radius.circular(18),
          bottomLeft:  Radius.circular(isMe ? 18 : 4),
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
        message['message'] ?? '',
        style: TextStyle(
          color: isMe ? Colors.white : const Color(0xFF1E293B),
          fontSize: 14,
          height: 1.45,
        ),
      ),
    );
  }
}

// ── Chat File Message ──────────────────────────────────────────────────────

class ChatFileMessage extends StatelessWidget {
  final dynamic message;
  final bool isMe;
  final VoidCallback? onTap;

  const ChatFileMessage({
    super.key,
    required this.message,
    required this.isMe,
    this.onTap,
  });


  static const _myBubble = Color(0xFF007052);
  static const _surface  = Colors.white;

  @override
  Widget build(BuildContext context) {
    final fileName  = message['fileName'] as String? ?? S.of(context).file;
    final mimeType  = message['fileMimeType'] as String? ?? '';
    final isImage   = mimeType.startsWith('image/');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isMe ? _myBubble : _surface,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(18),
            topRight:    const Radius.circular(18),
            bottomLeft:  Radius.circular(isMe ? 18 : 4),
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
            ? _ImagePreview(message: message, isMe: isMe)
            : _DocPreview(fileName: fileName, isMe: isMe),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final dynamic message;
  final bool isMe;
  const _ImagePreview({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final fileUrl = message['fileUrl'] as String?;
    final fullUrl = fileUrl != null
        ? '${ApiConstants.baseUrl}$fileUrl'
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft:     const Radius.circular(18),
        topRight:    const Radius.circular(18),
        bottomLeft:  Radius.circular(isMe ? 18 : 4),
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
                  errorBuilder: (_, __, ___) => _DocFallback(isMe: isMe),
                )
              : _DocFallback(isMe: isMe),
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
}

class _DocPreview extends StatelessWidget {
  final String fileName;
  final bool isMe;
  const _DocPreview({required this.fileName, required this.isMe});

  static const _primary = Color(0xFF007052);

  @override
  Widget build(BuildContext context) {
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
}

class _DocFallback extends StatelessWidget {
  final bool isMe;
  const _DocFallback({required this.isMe});

  static const _myBubble = Color(0xFF007052);

  @override
  Widget build(BuildContext context) => Container(
        width: 220,
        height: 100,
        color: isMe ? _myBubble : Colors.grey.shade100,
        child: Icon(
          Icons.broken_image_rounded,
          color: isMe ? Colors.white54 : Colors.grey.shade400,
        ),
      );
}

// ── Chat Input Bar ─────────────────────────────────────────────────────────

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool canChat;
  final bool isClosed;
  final bool isSending;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.canChat,
    required this.isClosed,
    required this.isSending,
    required this.onSend,
    required this.onAttach,
  });

  static const _primary  = Color(0xFF007052);
  static const _surface  = Colors.white;

  @override
  Widget build(BuildContext context) {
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
          if (canChat)
            _InputIconBtn(
              icon: Icons.attach_file_rounded,
              color: Colors.grey.shade600,
              onTap: onAttach,
            ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: canChat,
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: canChat
                    ? S.of(context).type_message
                    : isClosed
                        ? S.of(context).chat_closed_by_admin
                        : S.of(context).chat_locked,
                hintStyle:
                    TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled: true,
                fillColor:
                    canChat ? Colors.grey.shade100 : Colors.grey.shade200,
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: canChat ? _primary : Colors.grey.shade300,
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
                    onPressed: canChat ? onSend : null,
                  ),
          ),
        ],
      ),
    );
  }
}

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
