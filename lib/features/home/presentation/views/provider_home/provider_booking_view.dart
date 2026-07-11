import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

class ProviderBookingView extends StatefulWidget {
  const ProviderBookingView({super.key});

  @override
  ProviderBookingViewState createState() => ProviderBookingViewState();
}

class ProviderBookingViewState extends State<ProviderBookingView> {
  static const _green      = Color(0xFF007052);
  static const _greenLight = Color(0xFFE8F5F0);
  static const _bg         = Color(0xFFF5F7FA);
  static const _textDark   = Color(0xFF1A2340);
  static const _textMuted  = Color(0xFF8A94A6);

  List<dynamic> _offers     = [];
  bool          _isLoading  = true;
  String        _providerId = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> refresh() => _fetchOffers();

  Future<void> _load() async {
    _providerId = await TokenStorage.getUserId() ?? '';
    await _fetchOffers();
  }

  Future<void> _fetchOffers() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerMyOffers,
        queryParameters: {'providerId': _providerId},
      );
      if (mounted) {
        setState(() {
          _offers    = res.data as List? ?? [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Status helpers ────────────────────────────────────────────────────────
  _StatusStyle _getStatus(String? status) {
    switch (status) {
      case 'HasOffers':
        return _StatusStyle(
          color: Colors.orange,
          bg: Colors.orange.shade50,
          icon: Icons.local_offer_rounded,
          label: S.of(context).statusHasOffers,
        );
      case 'ChatOpen':
        return _StatusStyle(
          color: _green,
          bg: _greenLight,
          icon: Icons.chat_bubble_rounded,
          label: S.of(context).statusChatOpen,
        );
      case 'ChatClosed':
        return _StatusStyle(
          color: Colors.grey.shade600,
          bg: Colors.grey.shade100,
          icon: Icons.lock_rounded,
          label: S.of(context).statusChatClosed,
        );
      case 'PaymentSubmitted':
        return _StatusStyle(
          color: Colors.blue.shade700,
          bg: Colors.blue.shade50,
          icon: Icons.payment_rounded,
          label: S.of(context).statusPaymentSubmitted,
        );
      case 'Completed':
        return _StatusStyle(
          color: _green,
          bg: _greenLight,
          icon: Icons.check_circle_rounded,
          label: S.of(context).statusCompleted,
        );
      default:
        return _StatusStyle(
          color: _textMuted,
          bg: _bg,
          icon: Icons.info_outline_rounded,
          label: status ?? '',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 68,
        title: Text(
          S.of(context).booking,
          style: const TextStyle(
            color: _textDark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _green))
          : RefreshIndicator(
              color: _green,
              onRefresh: _fetchOffers,
              child: _offers.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: _offers.length,
                      itemBuilder: (_, i) =>
                          _buildOfferCard(_offers[i]),
                    ),
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
                color: _greenLight, shape: BoxShape.circle),
            child: const Icon(Icons.assignment_outlined,
                size: 52, color: _green),
          ),
          const SizedBox(height: 20),
          Text(
            S.of(context).noBookings,
            style: const TextStyle(
              fontSize: 16,
              color: _textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.of(context).pullToRefresh,
            style: const TextStyle(fontSize: 13, color: _textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(dynamic offer) {
    final req    = offer['request'];
    final status = req?['status']?.toString();
    final st     = _getStatus(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header strip ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: st.bg,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: st.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(st.icon, color: st.color, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    st.label,
                    style: TextStyle(
                      color: st.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                // Price badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.attach_money_rounded,
                          size: 14, color: _green),
                      Text(
                        '${offer['price']} EGP',
                        style: const TextStyle(
                          color: _green,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────
          if (req != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service name
                  Row(
                    children: [
                      const Icon(Icons.build_circle_rounded,
                          size: 15, color: _green),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          req['serviceName']?.toString() ??
                              req['service_Id']?.toString() ??
                              '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: _textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  if (req['description_Req'] != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      req['description_Req'].toString(),
                      style: TextStyle(
                        fontSize: 13,
                        color: _textMuted,
                        height: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: 12),
                  Container(
                    height: 1, color: Colors.grey.shade100),
                  const SizedBox(height: 12),

                  // Customer row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: _greenLight,
                        child: Text(
                          (req['customerName']?.toString() ?? '?')
                              .substring(0, 1)
                              .toUpperCase(),
                          style: const TextStyle(
                            color: _green,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          req['customerName']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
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

class _StatusStyle {
  final Color    color;
  final Color    bg;
  final IconData icon;
  final String   label;
  const _StatusStyle({
    required this.color,
    required this.bg,
    required this.icon,
    required this.label,
  });
}