import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'chat_theme.dart';
import 'chat_widgets.dart';

// ── AppBar ─────────────────────────────────────────────────────────────────────
class ProviderChatAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String       customerName;
  final String       currentStatus;
  final VoidCallback onRequestMoney;

  bool get _canChat   => currentStatus == 'ChatOpen';
  bool get _isPending => currentStatus == 'PaymentSubmitted';
  bool get _isClosed  => currentStatus == 'ChatClosed';

  const ProviderChatAppBar({
    super.key,
    required this.customerName,
    required this.currentStatus,
    required this.onRequestMoney,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final String subtitle;
    final Color  subtitleColor;

    if (_canChat) {
      subtitle      = S.of(context).connected;
      subtitleColor = Colors.green;
    } else if (_isPending) {
      subtitle      = S.of(context).awaitingPaymentFromCustomer;
      subtitleColor = Colors.orange;
    } else if (_isClosed) {
      subtitle      = S.of(context).chat_closed_by_admin;
      subtitleColor = Colors.red;
    } else {
      subtitle      = currentStatus;
      subtitleColor = Colors.grey;
    }

    return AppBar(
      backgroundColor: ChatTheme.surface,
      elevation: 0.5,
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      titleSpacing: 0,
      title: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: ChatTheme.primary.withOpacity(0.1),
            child: Text(
              customerName.isNotEmpty
                  ? customerName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: ChatTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),

         
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  customerName,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (_canChat)
          IconButton(
            onPressed: onRequestMoney,
            icon: const Icon(Icons.attach_money_rounded,
                color: Colors.orange, size: 26),
            tooltip: S.of(context).requestAdditionalPayment,
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ── Input bar ──────────────────────────────────────────────────────────────────
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool                  canChat;
  final bool                  isClosed;
  final bool                  isSending;
  final bool                  isUploading;
  final VoidCallback          onSend;
  final VoidCallback          onAttach;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.canChat,
    required this.isClosed,
    required this.isSending,
    required this.isUploading,
    required this.onSend,
    required this.onAttach,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Upload progress ────────────────────────────────────────────────
        if (isUploading)
          Container(
            color: ChatTheme.surface,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: ChatTheme.primary),
                ),
                const SizedBox(width: 12),
                Text(
                  S.of(context).uploading_file,
                  style: const TextStyle(
                      color: ChatTheme.primary, fontSize: 13),
                ),
              ],
            ),
          ),

        // ── Input row ──────────────────────────────────────────────────────
        Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 10,
            left: 12,
            right: 12,
            top: 10,
          ),
          decoration: BoxDecoration(
            color: ChatTheme.surface,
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
                ChatIconBtn(
                  icon: Icons.attach_file_rounded,
                  color: Colors.grey.shade600,
                  onTap: onAttach,
                ),
              const SizedBox(width: 6),

              // ── Text field ──────────────────────────────────────────────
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
                            : S.of(context).awaitingPaymentFromCustomer,
                    hintStyle: TextStyle(
                        color: Colors.grey.shade400, fontSize: 13),
                    filled: true,
                    fillColor: canChat
                        ? Colors.grey.shade100
                        : Colors.grey.shade200,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // ── Send button ─────────────────────────────────────────────
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: canChat
                      ? ChatTheme.primary
                      : Colors.grey.shade300,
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
        ),
      ],
    );
  }
}