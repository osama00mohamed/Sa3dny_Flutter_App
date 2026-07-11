import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/generated/l10n.dart';

// ── Constants ──────────────────────────────────────────────────────────────
const _primary  = Color(0xFF007052);
const _myBubble = Color(0xFF007052);
const _surface  = Colors.white;

// ── Text Bubble ────────────────────────────────────────────────────────────
class TextBubble extends StatelessWidget {
  final dynamic msg;
  final bool    isMe;
  const TextBubble({super.key, required this.msg, required this.isMe});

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
            color:      Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        msg['message'] ?? '',
        style: TextStyle(
          color:    isMe ? Colors.white : const Color(0xFF1E293B),
          fontSize: 14,
          height:   1.45,
        ),
      ),
    );
  }
}

// ── Payment Request Bubble ─────────────────────────────────────────────────
class PaymentRequestBubble extends StatelessWidget {
  final dynamic      msg;
  final VoidCallback onTap;
  final bool         isPaid; 

  const PaymentRequestBubble({
    super.key,
    required this.msg,
    required this.onTap,
    this.isPaid = false,
  });

  @override
  Widget build(BuildContext context) {
    final rawMessage = msg['message']?.toString() ?? '';

 
    final amountStr = rawMessage.replaceAll(RegExp(r'[^0-9.]'), '');
    final amount    = amountStr.isNotEmpty ? amountStr : '0';


    final cleanNote = rawMessage
        .replaceAll(RegExp(r'[0-9.]'), '')
        .replaceAll('طلب دفع إضافي:', '')
        .replaceAll('طلب دفع إضافي', '')
        .replaceAll('جنيه', '')
        .replaceAll('EGP', '')
        .trim();

    return GestureDetector(
      onTap: isPaid ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        isPaid
              ? Colors.green.shade50
              : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPaid
                ? Colors.green.shade300
                : Colors.orange.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPaid
                  ? Icons.check_circle_rounded
                  : Icons.attach_money_rounded,
              color: isPaid ? Colors.green : Colors.orange,
              size:  26,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                
                  Text(
                    isPaid
                        ? S.of(context).additional_payment_done
                        : S.of(context).paymentRequestedTitle,
                    style: TextStyle(
                      color:      isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize:   13,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // ✅ المبلغ
                  Text(
                    '$amount ${S.of(context).egp}',
                    style: TextStyle(
                      color:      isPaid
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      fontSize:   18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  
                  if (cleanNote.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      cleanNote,
                      style: TextStyle(
                        color:    isPaid
                            ? Colors.green.shade600
                            : Colors.orange.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],

                  
                  if (!isPaid) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:        Colors.orange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        S.of(context).tap_to_pay_now,
                        style: const TextStyle(
                          color:      Colors.white,
                          fontSize:   12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── File Bubble ────────────────────────────────────────────────────────────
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
          color: isMe ? _myBubble : _surface,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(18),
            topRight:    const Radius.circular(18),
            bottomLeft:  Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset:     const Offset(0, 2),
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
                  width: 220, height: 180, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _DocFallback(isMe: isMe),
                )
              : _DocFallback(isMe: isMe),
          Positioned(
            bottom: 8, right: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color:        Colors.black54,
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
                  : _primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.insert_drive_file_rounded,
              color: isMe ? Colors.white : _primary,
              size:  24,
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
                    color:      isMe ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                    fontSize:   13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(children: [
                  Icon(Icons.download_rounded,
                      size:  13,
                      color: isMe ? Colors.white70 : Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    S.of(context).tap_to_download,
                    style: TextStyle(
                      fontSize: 11,
                      color:    isMe ? Colors.white70 : Colors.grey.shade500,
                    ),
                  ),
                ]),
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

  @override
  Widget build(BuildContext context) => Container(
        width: 220, height: 100,
        color: isMe ? _myBubble : Colors.grey.shade100,
        child: Icon(
          Icons.broken_image_rounded,
          color: isMe ? Colors.white54 : Colors.grey.shade400,
        ),
      );
}

// ── Message Wrapper (timestamp + sender name) ──────────────────────────────
class MessageItem extends StatelessWidget {
  final dynamic      msg;
  final bool         isMe;
  final VoidCallback onFileTap;
  final VoidCallback onPaymentTap;
  // 
  final bool         isAdditionalPaymentDone;

  const MessageItem({
    super.key,
    required this.msg,
    required this.isMe,
    required this.onFileTap,
    required this.onPaymentTap,
    this.isAdditionalPaymentDone = false,
  });

  static const _primary = Color(0xFF007052);

  @override
  Widget build(BuildContext context) {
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
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  
                  msg['senderName'] ?? '',
                  style: const TextStyle(
                    fontSize:   11,
                    color:      _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            // ── Bubble router ──────────────────────────────────────────────
            if (type == 'payment_request')
              PaymentRequestBubble(
                msg:    msg,
                onTap:  onPaymentTap,
                isPaid: isAdditionalPaymentDone, 
              )
            else if (type == 'file')
              FileBubble(msg: msg, isMe: isMe, onTap: onFileTap)
            else
              TextBubble(msg: msg, isMe: isMe),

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