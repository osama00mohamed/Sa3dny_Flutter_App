import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/views/payment_proof_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'chat_bubbles.dart';
import 'chat_input.dart';
import 'chat_state.dart';

class ChatView extends StatefulWidget {
  final String requestId;
  final String status;
  final String price;
  final String providerName;

  const ChatView({
    super.key,
    required this.requestId,
    required this.status,
    required this.price,
    this.providerName = '',
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ChatStateMixin {

  static const _bg      = Color(0xFFF0F4F3);
  static const _primary = Color(0xFF007052);
  static const _surface = Colors.white;

  void _showAttachSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AttachSheet(
        onImage: pickImage,
        onFile:  pickAnyFile,
      ),
    );
  }

  Future<void> _goToPayment(dynamic msg) async {
    String amount = currentPrice;

    if (msg != null) {
      final rawMessage = msg['message']?.toString() ?? '';
      final amountStr  = rawMessage.replaceAll(RegExp(r'[^0-9.]'), '');
      if (amountStr.isNotEmpty && amountStr != '0') {
        amount = amountStr;
      }
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentProofView(
          requestId: widget.requestId,
          amount:    amount,
        ),
      ),
    );
    await fetchMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar:          _buildAppBar(),
      body: Column(
        children: [
          // ══════════════════════════════════════════════════════════════
          // BANNERS
          // ══════════════════════════════════════════════════════════════

          // Scenario 1: First payment rejected
          if (isRejected)
            _PaymentRejectedBanner(
              label:   S.of(context).payment_rejected_retry,
              onRetry: () => _goToPayment(null),
            )

          // Scenario 2 & 3: Additional payment required
          else if (paymentPending)
            _AdditionalPaymentBanner(
              amount:  currentPrice,
              label:   S.of(context).additional_amount,
              egp:     S.of(context).egp,
              onPay:   () => _goToPayment(null),
            )

          // First payment: awaiting admin approval
          else if (isPending)
            StatusBanner(
              icon:  Icons.hourglass_top_rounded,
              text:  S.of(context).awaiting_admin_approval,
              color: const Color(0xFF2563EB),
            )

          // Chat closed by admin
          else if (isClosed)
            StatusBanner(
              icon:  Icons.lock_rounded,
              text:  S.of(context).chat_closed_by_admin,
              color: Colors.red.shade600,
            )

          // No payment made yet
          else if (needsPay)
            StatusBanner(
              icon:  Icons.payment_rounded,
              text:  S.of(context).must_pay_to_chat,
              color: Colors.orange,
            ),

          // ══════════════════════════════════════════════════════════════
          Expanded(child: _buildBody()),

          if (isUploadingFile) const UploadProgressBar(),

          ChatInputBar(
            controller:     messageCtrl,
            canChat:        canChat,
            isClosed:       isClosed,
            paymentPending: paymentPending,
            isSending:      isSending,
            onSend:         sendText,
            onAttach:       _showAttachSheet,
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    String subtitle;
    Color  subtitleColor;

    if (isRejected) {
      // Scenario 1: Rejected
      subtitle      = S.of(context).payment_rejected_retry;
      subtitleColor = Colors.red.shade600;
    } else if (paymentPending) {
      // Scenario 2 & 3: Additional payment required
      subtitle      = S.of(context).awaiting_additional_payment_approval;
      subtitleColor = Colors.orange;
    } else if (canChat) {
      subtitle      = S.of(context).connected;
      subtitleColor = Colors.green;
    } else if (isPending) {
      subtitle      = S.of(context).awaiting_admin_approval;
      subtitleColor = Colors.blue;
    } else if (isClosed) {
      subtitle      = S.of(context).chat_closed_by_admin;
      subtitleColor = Colors.red;
    } else {
      subtitle      = S.of(context).awaiting_payment;
      subtitleColor = Colors.orange;
    }

    final displayName = widget.providerName.isNotEmpty
        ? widget.providerName
        : S.of(context).chat_with_provider;

    return AppBar(
      backgroundColor: _surface,
      elevation:       0.5,
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius:          18,
            backgroundColor: _primary.withOpacity(0.1),
            child: widget.providerName.isNotEmpty
                ? Text(
                    widget.providerName[0].toUpperCase(),
                    style: const TextStyle(
                      color:      _primary,
                      fontWeight: FontWeight.bold,
                      fontSize:   16,
                    ),
                  )
                : const Icon(
                    Icons.support_agent_rounded,
                    color: _primary,
                    size:  20,
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize:   15,
                    color:      Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(subtitle,
                    style: TextStyle(fontSize: 11, color: subtitleColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoadingMessages) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(S.of(context).no_messages_yet,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
          ],
        ),
      );
    }

    // Last payment request in chat
    final lastPaymentIndex = messages.lastIndexWhere(
      (m) => m['messageType'] == 'payment_request',
    );

    return ListView.builder(
      controller:  scrollCtrl,
      padding:     const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      itemCount:   messages.length,
      itemBuilder: (_, i) {
        final msg  = messages[i];
        final isMe = msg['senderId'].toString() == currentUserId;

        final bool isPaymentMsg = msg['messageType'] == 'payment_request';

        // Bubble becomes "Paid" when:
        // - Not the latest payment request (a newer one exists after it)
        // - Or latest but no additionalAmount in DB
        final bool isPaid = isPaymentMsg && (
          i != lastPaymentIndex ||
          (i == lastPaymentIndex && !paymentPending)
        );

        return MessageItem(
          msg:                     msg,
          isMe:                    isMe,
          onFileTap:               () => downloadAndOpen(msg),
          onPaymentTap:            () => _goToPayment(msg),
          isAdditionalPaymentDone: isPaid,
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// PAYMENT REJECTED BANNER
// ══════════════════════════════════════════════════════════════════════════════
class _PaymentRejectedBanner extends StatelessWidget {
  final String       label;
  final VoidCallback onRetry;

  const _PaymentRejectedBanner({
    required this.label,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        Colors.red.shade50,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: Colors.red.shade200),
      ),
      child: Row(children: [
        Icon(Icons.cancel_rounded, color: Colors.red.shade600, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color:      Colors.red.shade700,
              fontWeight: FontWeight.bold,
              fontSize:   13,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            elevation:       0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text(
            'ادفع تاني',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// ADDITIONAL PAYMENT BANNER
// ══════════════════════════════════════════════════════════════════════════════
class _AdditionalPaymentBanner extends StatelessWidget {
  final String       amount;
  final String       label;
  final String       egp;
  final VoidCallback onPay;

  const _AdditionalPaymentBanner({
    required this.amount,
    required this.label,
    required this.egp,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: Colors.orange.shade200),
      ),
      child: Row(children: [
        Icon(Icons.add_circle_outline_rounded,
            color: Colors.orange.shade700, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color:      Colors.orange.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize:   13,
                ),
              ),
              Text(
                '$amount $egp',
                style: TextStyle(
                  color:      Colors.orange.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize:   18,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onPay,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade700,
            foregroundColor: Colors.white,
            elevation:       0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text(
            'ادفع',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ]),
    );
  }
}