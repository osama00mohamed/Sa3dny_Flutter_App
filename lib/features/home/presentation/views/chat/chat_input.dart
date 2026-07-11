// lib/features/home/presentation/views/chat/chat_input.dart

import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart';

const _primary = Color(0xFF007052);
const _surface = Colors.white;

// ── Input Bar ──────────────────────────────────────────────────────────────
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool         canChat;
  final bool         isClosed;
  final bool         paymentPending;
  final bool         isSending;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.canChat,
    required this.isClosed,
    required this.paymentPending,
    required this.isSending,
    required this.onSend,
    required this.onAttach,
  });

  String _hint(BuildContext context) {
    if (canChat)        return S.of(context).type_message;
    if (paymentPending) return 'ادفع أولاً لمتابعة المحادثة';
    if (isClosed)       return S.of(context).chat_closed_by_admin;
    return S.of(context).chat_locked;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 10,
        left: 12, right: 12, top: 10,
      ),
      decoration: BoxDecoration(
        color: _surface,
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset:     const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (canChat)
            _IconBtn(
              icon:  Icons.attach_file_rounded,
              color: Colors.grey.shade600,
              onTap: onAttach,
            ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller:      controller,
              enabled:         canChat,
              maxLines:        null,
              textInputAction: TextInputAction.send,
              onSubmitted:     (_) => onSend(),
              decoration: InputDecoration(
                hintText:  _hint(context),
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled:    true,
                fillColor: canChat
                    ? Colors.grey.shade100
                    : Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide:   BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: canChat ? _primary : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: isSending
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
                    onPressed: canChat ? onSend : null,
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Attach Sheet ───────────────────────────────────────────────────────────
class AttachSheet extends StatelessWidget {
  final VoidCallback onImage;
  final VoidCallback onFile;

  const AttachSheet({
    super.key,
    required this.onImage,
    required this.onFile,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color:        Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              S.of(context).attach_file,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize:   16,
                color:      Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _AttachOption(
                  icon:  Icons.image_rounded,
                  label: S.of(context).gallery,
                  color: Colors.green,
                  onTap: onImage,
                ),
                _AttachOption(
                  icon:  Icons.insert_drive_file_rounded,
                  label: S.of(context).document,
                  color: Colors.blue,
                  onTap: onFile,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AttachOption extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final Color        color;
  final VoidCallback onTap;
  const _AttachOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color:        color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Upload Progress Bar ────────────────────────────────────────────────────
class UploadProgressBar extends StatelessWidget {
  const UploadProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   _surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const SizedBox(
            width: 18, height: 18,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: _primary),
          ),
          const SizedBox(width: 12),
          Text(S.of(context).uploading_file,
              style: const TextStyle(color: _primary, fontSize: 13)),
        ],
      ),
    );
  }
}

// ── Status Banner ──────────────────────────────────────────────────────────
class StatusBanner extends StatelessWidget {
  final IconData icon;
  final String   text;
  final Color    color;
  const StatusBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      margin:  const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.07),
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
                color:      color,
                fontSize:   12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Icon Button ────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData     icon;
  final Color        color;
  final VoidCallback onTap;
  const _IconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      );
}