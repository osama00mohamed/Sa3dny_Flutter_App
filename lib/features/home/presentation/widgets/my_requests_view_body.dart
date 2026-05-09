import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';
import '../views/chat_view.dart';
import '../views/payment_proof_view.dart';

class MyRequestsViewBody extends StatefulWidget {
  const MyRequestsViewBody({super.key});

  @override
  State<MyRequestsViewBody> createState() => _MyRequestsViewBodyState();
}

class _MyRequestsViewBodyState extends State<MyRequestsViewBody> {
  List<dynamic> requests    = [];
  bool isLoading            = true;
  Timer? _autoRefresh;

  // ✅ نتابع الـ statuses اللي كانت "PaymentSubmitted" عشان نعرف لما تتحول لـ "ChatOpen"
  final Map<String, String> _prevStatuses = {};

  final Map<String, String> _serviceImages = {
    'cleaning':     'cleaning.png',
    'plumbing':     'plumbing.png',
    'electricity':  'electricity.png',
    'carpentry':    'carpenter.png',
    'word / report':'word.png',
    'presentation': 'presentation.png',
    'excel':        'excel.png',
    'cv creation':  'cv.png',
  };

  @override
  void initState() {
    super.initState();
    _fetchRequests();
    _autoRefresh = Timer.periodic(
      const Duration(seconds: 6),
      (_) { if (mounted) _fetchRequests(silent: true); },
    );
  }

  @override
  void dispose() {
    _autoRefresh?.cancel();
    super.dispose();
  }

  Future<void> _fetchRequests({bool silent = false}) async {
    try {
      if (!silent) setState(() => isLoading = true);
      final customerId = await TokenStorage.getUserId();
      if (customerId == null || customerId.isEmpty) {
        if (!silent) setState(() => isLoading = false);
        return;
      }
      final response = await DioClient.dio.get(
        ApiConstants.customerRequests(customerId),
      );
      if (!mounted) return;

      final newRequests = response.data as List<dynamic>;

      // ✅ KEY FIX: لو أي request اتحول من "PaymentSubmitted" لـ "ChatOpen"
      // → الأدمن وافق → نجيب النقاط من السيرفر
      for (final req in newRequests) {
        final id     = req['request_Id']?.toString() ?? '';
        final status = req['status']?.toString() ?? '';
        final prev   = _prevStatuses[id];

        if (prev == "PaymentSubmitted" && status == "ChatOpen") {
          // ✅ الأدمن وافق دلوقتي — نجيب النقاط من الـ backend
          context.read<PointsProvider>().fetchPoints();
          break; // واحدة كفاية عشان نـ trigger الـ fetch
        }
      }

      // حفظ الـ statuses الحالية للمقارنة في الـ refresh الجاي
      for (final req in newRequests) {
        final id     = req['request_Id']?.toString() ?? '';
        final status = req['status']?.toString() ?? '';
        if (id.isNotEmpty) _prevStatuses[id] = status;
      }

      setState(() {
        requests  = newRequests;
        isLoading = false;
      });
    } catch (e) {
      if (mounted && !silent) setState(() => isLoading = false);
      debugPrint("❌ Fetch error: $e");
    }
  }

  // ── باقي الكود بدون تغيير ──────────────────────────────────────────────────

  Future<void> _acceptOffer(dynamic req) async {
    try {
      final offerId = req['offerId'];
      if (offerId == null) {
        _snack(S.of(context).no_offer_to_accept, Colors.red);
        return;
      }
      await DioClient.dio.post(
        ApiConstants.approveOffer,
        data: {"offerId": offerId},
      );
      await _fetchRequests();
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => PaymentProofView(
          requestId: req['request_Id'].toString(),
          amount:    req['price']?.toString() ?? '0',
        ),
      ));
      await _fetchRequests();
    } catch (e) {
      _snack(S.of(context).error_accepting_offer, Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  String _img(String? name) =>
      _serviceImages[name?.toLowerCase().trim() ?? ''] ?? '';

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF007052)));
    }
    if (requests.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.assignment_late_outlined, size: 90, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(S.of(context).no_requests_found,
              style: const TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(S.of(context).auto_refresh_hint,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchRequests(),
      color: const Color(0xFF007052),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        itemCount: requests.length,
        itemBuilder: (_, i) => _buildCard(requests[i]),
      ),
    );
  }

  Widget _buildCard(dynamic req) {
    final String  status   = req['status'] ?? 'Pending';
    final String? svcName  = req['serviceName'];
    final String  img      = _img(svcName);
    final num?    priceRaw = req['price'] as num?;
    final bool    hasPrice = priceRaw != null && priceRaw > 0;
    final String  priceStr = hasPrice ? priceRaw!.toStringAsFixed(0) : '0';

    final bool hasOffers   = status == "HasOffers";
    final bool isApproved  = status == "Approved From Customer";
    final bool isPaySent   = status == "PaymentSubmitted";
    final bool isChatOpen  = status == "ChatOpen";
    final bool isCompleted = status == "Completed";
    final bool isRejected  = status == "PaymentRejected";

    final bool showFooter = hasPrice || hasOffers || isApproved ||
                            isPaySent || isChatOpen || isCompleted || isRejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 16, offset: const Offset(0, 5),
        )],
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _ServiceThumb(img: img),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Text(svcName ?? S.of(context).services,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1A1A2E))),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(status: status),
                ]),
                const SizedBox(height: 8),
                Text(req['description_Req'] ?? '',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                _MetaRow(icon: Icons.location_on_outlined, text: req['address'] ?? ''),
                const SizedBox(height: 4),
                _MetaRow(icon: Icons.phone_outlined, text: req['phone'] ?? ''),
              ]),
            ),
          ]),
        ),

        if (showFooter)
          _CardFooter(
            hasPrice:    hasPrice,
            priceStr:    priceStr,
            hasOffers:   hasOffers,
            isApproved:  isApproved,
            isPaySent:   isPaySent,
            isChatOpen:  isChatOpen,
            isCompleted: isCompleted,
            isRejected:  isRejected,
            onAccept:    () => _confirmAccept(req),
            onPay:       () => _goToPayment(req),
            onChat:      () => _goToChat(req),
          ),
      ]),
    );
  }

  void _goToPayment(dynamic req) async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => PaymentProofView(
        requestId: req['request_Id'].toString(),
        amount:    req['price']?.toString() ?? '0',
      ),
    ));
    await _fetchRequests();
  }

  void _goToChat(dynamic req) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ChatView(
        requestId: req['request_Id'].toString(),
        status:    req['status'] ?? '',
        price:     req['price']?.toString() ?? '0',
      ),
    ));
  }

  void _confirmAccept(dynamic req) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF007052)),
          const SizedBox(width: 8),
          Text(S.of(context).confirm_offer_title, style: const TextStyle(fontSize: 17)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("${S.of(context).confirm_offer_msg} ${req['price']} ${S.of(context).egp}?",
              style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF007052).withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFF007052), size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(S.of(context).accept_offer_note,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF007052))),
              ),
            ]),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).no, style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007052),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () { Navigator.pop(context); _acceptOffer(req); },
            child: Text(S.of(context).yes,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// CARD FOOTER
// ═══════════════════════════════════════════════════════════════════════════
class _CardFooter extends StatelessWidget {
  final bool hasPrice, hasOffers, isApproved, isPaySent, isChatOpen, isCompleted, isRejected;
  final String priceStr;
  final VoidCallback onAccept, onPay, onChat;

  const _CardFooter({
    required this.hasPrice,    required this.priceStr,
    required this.hasOffers,   required this.isApproved,
    required this.isPaySent,   required this.isChatOpen,
    required this.isCompleted, required this.isRejected,
    required this.onAccept,    required this.onPay,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF7FFFE),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        border: Border(top: BorderSide(color: Color(0xFFEEF4F2))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(children: [
        if (hasPrice)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFF007052).withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF007052).withOpacity(0.18)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [
                const Icon(Icons.monetization_on_outlined,
                    color: Color(0xFF007052), size: 20),
                const SizedBox(width: 8),
                Text(S.of(context).price_offer,
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ]),
              Text("$priceStr ${S.of(context).egp}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: Color(0xFF007052))),
            ]),
          ),

        if (hasOffers)
          _ActionBtn(label: S.of(context).accept_offer,
              icon: Icons.check_circle_outline_rounded,
              color: const Color(0xFF007052), onTap: onAccept)
        else if (isApproved)
          _ActionBtn(label: S.of(context).pay_now,
              icon: Icons.payment_rounded,
              color: const Color(0xFFD97706), onTap: onPay)
        else if (isPaySent)
          _StatusLabel(label: S.of(context).awaiting_admin_approval,
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFF2563EB))
        else if (isChatOpen)
          _ActionBtn(label: S.of(context).open_chat,
              icon: Icons.chat_bubble_outline_rounded,
              color: const Color(0xFF007052), onTap: onChat)
        else if (isCompleted)
          _StatusLabel(label: S.of(context).completed,
              icon: Icons.verified_rounded, color: Colors.green.shade600)
        else if (isRejected)
          _StatusLabel(label: S.of(context).payment_rejected_retry,
              icon: Icons.cancel_rounded, color: Colors.red.shade600),
      ]),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity, height: 50,
    child: ElevatedButton.icon(
      onPressed: onTap, icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color, foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
    ),
  );
}

class _StatusLabel extends StatelessWidget {
  final String label; final IconData icon; final Color color;
  const _StatusLabel({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.07),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
    ]),
  );
}

class _ServiceThumb extends StatelessWidget {
  final String img;
  const _ServiceThumb({required this.img});

  @override
  Widget build(BuildContext context) => Container(
    width: 78, height: 78,
    decoration: BoxDecoration(
      color: const Color(0xFF007052).withOpacity(0.07),
      borderRadius: BorderRadius.circular(16),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: img.isNotEmpty
          ? Image.asset('assets/images/$img', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _FallbackIcon())
          : const _FallbackIcon(),
    ),
  );
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon();
  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(Icons.home_repair_service_rounded, size: 34, color: Color(0xFF007052)),
  );
}

class _MetaRow extends StatelessWidget {
  final IconData icon; final String text;
  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 13, color: Colors.grey.shade400),
    const SizedBox(width: 5),
    Expanded(child: Text(text,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        maxLines: 1, overflow: TextOverflow.ellipsis)),
  ]);
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color; String label; IconData icon;
    switch (status) {
      case "HasOffers":
        color = const Color(0xFF7C3AED); label = S.of(context).new_offer; icon = Icons.local_offer_rounded; break;
      case "Approved From Customer":
        color = const Color(0xFF2563EB); label = S.of(context).approved; icon = Icons.thumb_up_rounded; break;
      case "PaymentSubmitted":
        color = const Color(0xFFD97706); label = S.of(context).paid; icon = Icons.hourglass_top_rounded; break;
      case "ChatOpen":
        color = Colors.green.shade600; label = S.of(context).open_chat; icon = Icons.chat_rounded; break;
      case "Completed":
        color = Colors.teal.shade600; label = S.of(context).completed; icon = Icons.verified_rounded; break;
      case "PaymentRejected":
        color = Colors.red.shade600; label = S.of(context).payment_rejected_retry; icon = Icons.cancel_rounded; break;
      default:
        color = const Color(0xFFD97706); label = S.of(context).pending; icon = Icons.schedule_rounded;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}