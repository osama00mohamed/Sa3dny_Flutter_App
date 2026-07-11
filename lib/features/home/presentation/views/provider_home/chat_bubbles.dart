import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'chat_theme.dart';

// ── Text bubble ────────────────────────────────────────────────────────────────
class TextBubble extends StatelessWidget {
  final String message;
  final bool   isMe;

  const TextBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? ChatTheme.primary : ChatTheme.surface,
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
        message,
        style: TextStyle(
          color: isMe ? Colors.white : const Color(0xFF1E293B),
          fontSize: 14,
          height: 1.45,
        ),
      ),
    );
  }
}

// ── Payment-request bubble ─────────────────────────────────────────────────────
class PaymentRequestBubble extends StatelessWidget {
  final String message;

  const PaymentRequestBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade200, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.attach_money_rounded,
              color: Colors.orange, size: 24),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.of(context).paymentRequestedTitle,
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.orange.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── File bubble ────────────────────────────────────────────────────────────────
class FileBubble extends StatelessWidget {
  final dynamic      msg;
  final bool         isMe;
  final VoidCallback onTap;

  const FileBubble({
    super.key,
    required this.msg,
    required this.isMe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fileName = msg['fileName'] as String? ?? S.of(context).file;
    final mimeType = msg['fileMimeType'] as String? ?? '';
    final isImage  = mimeType.startsWith('image/');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isMe ? ChatTheme.primary : ChatTheme.surface,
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
            ? _ImagePreview(msg: msg, isMe: isMe)
            : _DocPreview(fileName: fileName, isMe: isMe),
      ),
    );
  }
}

// ── Image preview (inside file bubble) ────────────────────────────────────────
class _ImagePreview extends StatelessWidget {
  final dynamic msg;
  final bool    isMe;

  const _ImagePreview({required this.msg, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final fileUrl = msg['fileUrl'] as String?;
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
                  errorBuilder: (_, __, ___) => _ImgFallback(isMe: isMe),
                )
              : _ImgFallback(isMe: isMe),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.download_rounded,
                  color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Document preview (inside file bubble) ─────────────────────────────────────
class _DocPreview extends StatelessWidget {
  final String fileName;
  final bool   isMe;

  const _DocPreview({required this.fileName, required this.isMe});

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
                  : ChatTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.insert_drive_file_rounded,
              color: isMe ? Colors.white : ChatTheme.primary,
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
                Text(
                  S.of(context).tap_to_download,
                  style: TextStyle(
                    fontSize: 11,
                    color: isMe ? Colors.white70 : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Image fallback ─────────────────────────────────────────────────────────────
class _ImgFallback extends StatelessWidget {
  final bool isMe;
  const _ImgFallback({required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 100,
      color: isMe ? ChatTheme.primary : Colors.grey.shade100,
      child: Icon(
        Icons.broken_image_rounded,
        color: isMe ? Colors.white54 : Colors.grey.shade400,
      ),
    );
  }
}