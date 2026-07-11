import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/features/home/presentation/views/chat/chat_view.dart';
import 'package:sa3dny/features/home/presentation/views/payment_proof_view.dart';

class MyRequestsViewBody extends StatefulWidget {
  const MyRequestsViewBody({super.key});

  @override
  State<MyRequestsViewBody> createState() => _MyRequestsViewBodyState();
}

class _MyRequestsViewBodyState extends State<MyRequestsViewBody> {
  List<dynamic> requests  = [];
  bool          isLoading = true;
  Timer?        _autoRefresh;

  final Map<String, String> _prevStatuses = {};

  final Map<String, String> _serviceImages = {
    'cleaning':      'cleaning.png',
    'plumbing':      'plumbing.png',
    'electricity':   'electricity.png',
    'carpentry':     'carpenter.png',
    'word / report': 'word.png',
    'presentation':  'presentation.png',
    'excel':         'excel.png',
    'cv creation':   'cv.png',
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
      final response = await DioClient.dio
          .get(ApiConstants.customerRequests(customerId));
      if (!mounted) return;

      final newRequests = response.data as List<dynamic>;

      for (final req in newRequests) {
        final id     = req['request_Id']?.toString() ?? '';
        final status = req['status']?.toString()     ?? '';
        final prev   = _prevStatuses[id];
        if (prev == 'PaymentSubmitted' && status == 'ChatOpen') {
          context.read<PointsProvider>().fetchPoints();
          break;
        }
      }

      for (final req in newRequests) {
        final id     = req['request_Id']?.toString() ?? '';
        final status = req['status']?.toString()     ?? '';
        if (id.isNotEmpty) _prevStatuses[id] = status;
      }

      setState(() {
        requests  = newRequests;
        isLoading = false;
      });
    } catch (e) {
      if (mounted && !silent) setState(() => isLoading = false);
      debugPrint(' Fetch error: $e');
    }
  }

  Future<void> _acceptOffer(dynamic req, String offerId, String price) async {
    try {
      await DioClient.dio.post(
        ApiConstants.approveOffer,
        data: {'offerId': offerId},
      );
      await _fetchRequests();
      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentProofView(
            requestId: req['request_Id'].toString(),
            amount:    price,
          ),
        ),
      );
      if (result == true) await _fetchRequests();
    } catch (_) {
      _snack(S.of(context).error_accepting_offer, Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:         Text(msg),
      backgroundColor: color,
      behavior:        SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
    ));
  }

  String _img(String? name) =>
      _serviceImages[name?.toLowerCase().trim() ?? ''] ?? '';

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFF007052)));
    }
    if (requests.isEmpty) {
      return Center(
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_late_outlined,
                  size: 90, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text(S.of(context).no_requests_found,
                  style: const TextStyle(
                      fontSize: 18,
                      color:    Colors.grey,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Text(S.of(context).auto_refresh_hint,
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade400)),
            ]),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchRequests(),
      color: const Color(0xFF007052),
      child: ListView.builder(
        padding:   const EdgeInsets.fromLTRB(16, 20, 16, 100),
        itemCount: requests.length,
        itemBuilder: (_, i) => _buildCard(requests[i]),
      ),
    );
  }

  Widget _buildCard(dynamic req) {
    final String  status  = req['status'] ?? 'Pending';
    final String? svcName = req['serviceName'];
    final String  img     = _img(svcName);

   
    final num?   priceRaw = req['price'] as num?;
    final bool   hasPrice = priceRaw != null && priceRaw > 0;
    final String priceStr = hasPrice ? priceRaw.toStringAsFixed(0) : '0';


    final num?   additionalRaw = req['additionalAmount'] as num?;
    final bool   hasAdditional = additionalRaw != null && additionalRaw > 0;
    final String additionalStr =
        hasAdditional ? additionalRaw.toStringAsFixed(0) : '0';


    final String? lastPaymentMsg    = req['lastPaymentRequestAmount'] as String?;
    final String  lastAdditionalStr = lastPaymentMsg != null
        ? lastPaymentMsg
            .replaceAll(RegExp(r'[^0-9.]'), '')
            .replaceAll(RegExp(r'\.0+$'), '')
        : '';
    final bool hasLastAdditional =
        lastAdditionalStr.isNotEmpty && lastAdditionalStr != '0';


    final String providerName = req['providerName'] as String? ?? '';


    final List<dynamic> offers =
        (req['offers'] as List<dynamic>?) ?? [];

  
    final bool hasOffers   = status == 'HasOffers';
    final bool isApproved  = status == 'Approved From Customer';
    final bool isPaySent   = status == 'PaymentSubmitted';
    final bool isChatOpen  = status == 'ChatOpen';
    final bool isCompleted = status == 'Completed';

  
    final bool isFirstPaymentRejected = status == 'PaymentRejected';


    final bool showAdditionalRequired = isChatOpen && hasAdditional;

  
    final bool additionalPaymentPending =
        isPaySent && hasLastAdditional && !hasAdditional;


    final bool additionalPaymentApproved =
        isChatOpen && hasLastAdditional && !hasAdditional;

    final bool showFooter = hasOffers || isApproved || isPaySent ||
        isChatOpen || isCompleted || isFirstPaymentRejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset:     const Offset(0, 5),
          )
        ],
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ServiceThumb(img: img),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                    svcName ?? S.of(context).services,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize:   16,
                                        color:      Color(0xFF1A1A2E)),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 8),
                              _StatusChip(status: status),
                            ]),
                        const SizedBox(height: 8),
                        Text(req['description_Req'] ?? '',
                            style: TextStyle(
                                color:    Colors.grey.shade600,
                                fontSize: 13,
                                height:   1.4),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 10),
                        _MetaRow(
                            icon: Icons.location_on_outlined,
                            text: req['address'] ?? ''),
                        const SizedBox(height: 4),
                        _MetaRow(
                            icon: Icons.phone_outlined,
                            text: req['phone'] ?? ''),
                        if (providerName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _MetaRow(
                              icon: Icons.person_outline_rounded,
                              text: providerName),
                        ],
                      ]),
                ),
              ]),
        ),


        if (hasOffers && offers.isNotEmpty)
          _OffersSection(
            offers:    offers,
            requestId: req['request_Id'].toString(),
            onAccept:  (offerId, price, provName) =>
                _confirmAccept(req, offerId, price, provName),
          ),

        if (showFooter && !hasOffers)
          _CardFooter(
            hasPrice:                  hasPrice,
            priceStr:                  priceStr,
            showAdditionalRequired:    showAdditionalRequired,
            additionalStr:             additionalStr,
            additionalPaymentPending:  additionalPaymentPending,
            additionalPaymentApproved: additionalPaymentApproved,
            lastAdditionalStr:         lastAdditionalStr,
            isApproved:                isApproved,
            isPaySent:                 isPaySent,
            isChatOpen:                isChatOpen,
            isCompleted:               isCompleted,
            
            isFirstPaymentRejected:    isFirstPaymentRejected,
            onPay:  () => _goToPayment(req),
            onChat: () => _goToChat(req),
          ),
      ]),
    );
  }

  Future<void> _goToPayment(dynamic req) async {
  final num?   additionalRaw  = req['additionalAmount'] as num?;
  final bool   hasAdditional  = additionalRaw != null && additionalRaw > 0;

 
  final num?   rejectedRaw    = req['rejectedAmount'] as num?;
  final bool   hasRejected    = rejectedRaw != null && rejectedRaw > 0;
  final String status         = req['status']?.toString() ?? '';

  final String amount;
  if (status == 'PaymentRejected' && hasRejected) {
    amount = rejectedRaw.toStringAsFixed(0);  
  } else if (hasAdditional) {
    amount = additionalRaw.toStringAsFixed(0); 
  } else {
    amount = req['price']?.toString() ?? '0';   
  }

  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => PaymentProofView(
        requestId: req['request_Id'].toString(),
        amount:    amount,
      ),
    ),
  );
  if (result == true) await _fetchRequests();
}

  Future<void> _goToChat(dynamic req) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatView(
          requestId:    req['request_Id'].toString(),
          status:       req['status'] ?? '',
          price:        req['price']?.toString() ?? '0',
          providerName: req['providerName'] as String? ?? '',
        ),
      ),
    );
    await _fetchRequests();
  }

  void _confirmAccept(
      dynamic req, String offerId, String price, String provName) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        title: Row(children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF007052)),
          const SizedBox(width: 8),
          Text(S.of(context).confirm_offer_title,
              style: const TextStyle(fontSize: 17)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            '${S.of(context).confirm_offer_msg} $price ${S.of(context).egp}?',
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          if (provName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'المزود: $provName',
              style: const TextStyle(
                  fontSize:   14,
                  color:      Color(0xFF007052),
                  fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:        const Color(0xFF007052).withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded,
                  color: Color(0xFF007052), size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(S.of(context).accept_offer_note,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF007052))),
              ),
            ]),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).no,
                style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007052),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              _acceptOffer(req, offerId, price);
            },
            child: Text(S.of(context).yes,
                style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ── Offers Section ────────────────────────────────────────────────────────────

class _OffersSection extends StatelessWidget {
  final List<dynamic> offers;
  final String        requestId;
  final void Function(String offerId, String price, String provName) onAccept;

  const _OffersSection({
    required this.offers,
    required this.requestId,
    required this.onAccept,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.local_offer_rounded,
                color: Color(0xFF7C3AED), size: 16),
            const SizedBox(width: 6),
            Text(
              '${offers.length} ${offers.length == 1 ? 'عرض' : 'عروض'} وصلتلك',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize:   13,
                  color:      Color(0xFF7C3AED)),
            ),
          ]),
          const SizedBox(height: 12),
          ...offers.map((offer) {
            final offerId  = offer['offerId']?.toString()      ?? '';
            final price    = offer['price']?.toString()        ?? '0';
            final provName = offer['providerName']?.toString() ?? '';
            final priceNum = double.tryParse(price) ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:        Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF007052).withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(
                    color:      Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset:     const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(children: [
                CircleAvatar(
                  radius:          22,
                  backgroundColor:
                      const Color(0xFF007052).withOpacity(0.1),
                  child: Text(
                    provName.isNotEmpty
                        ? provName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        color:      Color(0xFF007052),
                        fontWeight: FontWeight.bold,
                        fontSize:   16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provName.isNotEmpty ? provName : 'مزود خدمة',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize:   14,
                              color:      Color(0xFF1A1A2E)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${priceNum.toStringAsFixed(0)} جنيه',
                          style: const TextStyle(
                              color:      Color(0xFF007052),
                              fontWeight: FontWeight.bold,
                              fontSize:   20),
                        ),
                      ]),
                ),
                ElevatedButton(
                  onPressed: () => onAccept(offerId, price, provName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007052),
                    foregroundColor: Colors.white,
                    elevation:       0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'قبول',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ]),
            );
          }),
        ],
      ),
    );
  }
}

// ── Card Footer ───────────────────────────────────────────────────────────────

class _CardFooter extends StatelessWidget {
  final bool   hasPrice;
  final bool   showAdditionalRequired;
  final bool   additionalPaymentPending;
  final bool   additionalPaymentApproved;
  final bool   isApproved, isPaySent, isChatOpen, isCompleted;

  final bool   isFirstPaymentRejected;
  final String priceStr, additionalStr, lastAdditionalStr;
  final VoidCallback onPay, onChat;

  const _CardFooter({
    required this.hasPrice,
    required this.priceStr,
    required this.showAdditionalRequired,
    required this.additionalStr,
    required this.additionalPaymentPending,
    required this.additionalPaymentApproved,
    required this.lastAdditionalStr,
    required this.isApproved,
    required this.isPaySent,
    required this.isChatOpen,
    required this.isCompleted,
    required this.isFirstPaymentRejected,
    required this.onPay,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF7FFFE),
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(20)),
        border: Border(top: BorderSide(color: Color(0xFFEEF4F2))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(children: [

    
        if (hasPrice)
          Container(
            width:  double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFF007052).withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF007052).withOpacity(0.18)),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(children: [
                      const Icon(Icons.monetization_on_outlined,
                          color: Color(0xFF007052), size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(S.of(context).price_offer,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text('$priceStr ${S.of(context).egp}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize:   26,
                            color:      Color(0xFF007052)),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
          ),


        if (showAdditionalRequired)
          Container(
            width:  double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:        Colors.orange.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(children: [
                      const Icon(Icons.add_circle_outline_rounded,
                          color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                            '${S.of(context).additional_amount} — مطلوب دفع إضافي',
                            style: const TextStyle(
                                color:      Colors.orange,
                                fontSize:   13,
                                fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text('$additionalStr ${S.of(context).egp}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize:   22,
                            color:      Colors.orange),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
          ),


        if (additionalPaymentPending)
          Container(
            width:  double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color:        Colors.blue.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: Colors.blue.withOpacity(0.25)),
            ),
            child: Row(children: [
              const Icon(Icons.hourglass_top_rounded,
                  color: Colors.blue, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$lastAdditionalStr ${S.of(context).egp} — جاري مراجعة إيصال الدفع الإضافي',
                  style: const TextStyle(
                      color:      Colors.blue,
                      fontWeight: FontWeight.w600,
                      fontSize:   12),
                ),
              ),
            ]),
          ),


        if (additionalPaymentApproved)
          Container(
            width:  double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:        Colors.green.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.green.withOpacity(0.25)),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Colors.green, size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                            '${S.of(context).additional_payment_done} ✔',
                            style: const TextStyle(
                                color:      Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize:   13),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                        '$lastAdditionalStr ${S.of(context).egp}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize:   16,
                            color:      Colors.green),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
          ),

        if (isFirstPaymentRejected) ...[
          _StatusLabel(
            label: S.of(context).payment_rejected_retry,
            icon:  Icons.cancel_rounded,
            color: Colors.red.shade600,
          ),
          const SizedBox(height: 10),
          _ActionBtn(
            label: S.of(context).pay_now,
            icon:  Icons.payment_rounded,
            color: const Color(0xFFD97706),
            onTap: onPay,
          ),
        ]

        else if (isApproved)
          _ActionBtn(
              label: S.of(context).pay_now,
              icon:  Icons.payment_rounded,
              color: const Color(0xFFD97706),
              onTap: onPay)

        else if (isPaySent)
          Column(children: [
            _StatusLabel(
                label: S.of(context).awaiting_admin_approval,
                icon:  Icons.hourglass_top_rounded,
                color: const Color(0xFF2563EB)),
            const SizedBox(height: 10),
            _ActionBtn(
                label: S.of(context).open_chat_for_payment,
                icon:  Icons.chat_bubble_outline_rounded,
                color: Colors.orange,
                onTap: onChat),
          ])

        else if (isChatOpen)
          _ActionBtn(
              label: S.of(context).open_chat,
              icon:  Icons.chat_bubble_outline_rounded,
              color: const Color(0xFF007052),
              onTap: onChat)

        else if (isCompleted)
          _StatusLabel(
              label: S.of(context).completed,
              icon:  Icons.verified_rounded,
              color: Colors.green.shade600),
      ]),
    );
  }
}

// ── Reusable Widgets ──────────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final String       label;
  final IconData     icon;
  final Color        color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity, height: 50,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon:  Icon(icon, size: 20),
          label: Text(label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
        ),
      );
}

class _StatusLabel extends StatelessWidget {
  final String   label;
  final IconData icon;
  final Color    color;
  const _StatusLabel({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
            vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color:        color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    style: TextStyle(
                        color:      color,
                        fontWeight: FontWeight.bold,
                        fontSize:   14),
                    overflow: TextOverflow.ellipsis),
              ),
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
          color:        const Color(0xFF007052).withOpacity(0.07),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: img.isNotEmpty
              ? Image.asset('assets/images/$img',
                  fit:          BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const _FallbackIcon())
              : const _FallbackIcon(),
        ),
      );
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon();
  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(Icons.home_repair_service_rounded,
            size: 34, color: Color(0xFF007052)),
      );
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String   text;
  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 13, color: Colors.grey.shade400),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ]);
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color    color;
    String   label;
    IconData icon;
    switch (status) {
      case 'HasOffers':
        color = const Color(0xFF7C3AED);
        label = S.of(context).new_offer;
        icon  = Icons.local_offer_rounded;
        break;
      case 'Approved From Customer':
        color = const Color(0xFF2563EB);
        label = S.of(context).approved;
        icon  = Icons.thumb_up_rounded;
        break;
      case 'PaymentSubmitted':
        color = const Color(0xFFD97706);
        label = S.of(context).paid;
        icon  = Icons.hourglass_top_rounded;
        break;
      case 'ChatOpen':
        color = Colors.green.shade600;
        label = S.of(context).open_chat;
        icon  = Icons.chat_rounded;
        break;
      case 'Completed':
        color = Colors.teal.shade600;
        label = S.of(context).completed;
        icon  = Icons.verified_rounded;
        break;
        
      case 'PaymentRejected':
        color = Colors.red.shade600;
        label = S.of(context).payment_rejected_retry;
        icon  = Icons.cancel_rounded;
        break;
      default:
        color = const Color(0xFFD97706);
        label = S.of(context).pending;
        icon  = Icons.schedule_rounded;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(label,
              style: TextStyle(
                  color:      color,
                  fontSize:   10,
                  fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
}