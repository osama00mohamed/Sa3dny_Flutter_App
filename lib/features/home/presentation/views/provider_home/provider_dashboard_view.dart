import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';

class ProviderDashboardView extends StatefulWidget {
  const ProviderDashboardView({super.key});

  @override
  ProviderDashboardViewState createState() => ProviderDashboardViewState();
}

class ProviderDashboardViewState extends State<ProviderDashboardView> {
  static const _green      = Color(0xFF007052);
  static const _greenLight = Color(0xFFE8F5F0);
  static const _bg         = Color(0xFFF5F7FA);
  static const _cardBg     = Colors.white;
  static const _textDark   = Color(0xFF1A2340);
  static const _textMuted  = Color(0xFF8A94A6);

  List<dynamic> _requests      = [];
  List<dynamic> _notifications = [];
  int           _unreadCount   = 0;
  bool          _isLoading     = true;
  String        _providerId    = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> refresh() async =>
      Future.wait([_fetchRequests(), _fetchNotifications()]);

  Future<void> _loadData() async {
    _providerId = await TokenStorage.getUserId() ?? '';
    await Future.wait([_fetchRequests(), _fetchNotifications()]);
  }

  Future<void> _fetchRequests() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerRequests,
        queryParameters: {'providerId': _providerId},
      );
      if (mounted) {
        setState(() {
          _requests  = res.data as List? ?? [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchNotifications() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerNotifications,
        queryParameters: {'userId': _providerId},
      );
      final list = res.data as List? ?? [];
      if (mounted) {
        setState(() {
          _notifications = list;
          _unreadCount   = list.where((n) => n['isRead'] == false).length;
        });
      }
    } catch (e) {
      debugPrint('NOTIFICATIONS ERROR: $e');
    }
  }

  Future<void> _markAsRead(dynamic notif) async {
    if (notif['isRead'] == true) return;
    try {
      await DioClient.dio.post(
        ApiConstants.providerMarkNotificationRead,
        data: {
          'notificationId': notif['id'],
          'userId':         _providerId,
        },
      );
      await _fetchNotifications();
    } catch (_) {}
  }

  // ── Notifications Sheet ───────────────────────────────────────────────────
  void _showNotificationsSheet() {
    _fetchNotifications().then((_) {
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _NotificationsSheet(
          notifications: _notifications,
          unreadCount:   _unreadCount,
          onMarkRead:    _markAsRead,
          onRefresh:     _fetchNotifications,
        ),
      );
    });
  }

  // ── Send Offer ────────────────────────────────────────────────────────────
  Future<void> _sendOffer(String requestId, double price) async {
    try {
      await DioClient.dio.post(
        ApiConstants.providerSendOffer,
        data: {
          'requestId':  requestId,
          'providerId': _providerId,
          'price':      price,
        },
      );
      if (mounted) {
        _showSnack(S.of(context).offerSentSuccess, _green);

        await Future.wait([_fetchRequests(), _fetchNotifications()]);
      }
    } on DioException catch (e) {
      if (mounted) {
        _showSnack(
          e.response?.data?['message'] ?? S.of(context).generalError,
          Colors.red.shade700,
        );
      }
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _showOfferDialog(Map<String, dynamic> request) {
    final ctrl     = TextEditingController();
    final existing = request['myOfferPrice'];
    if (existing != null) ctrl.text = existing.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 28,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 24),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Icon + title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _greenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.local_offer_rounded,
                      color: _green, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).sendOffer,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      if (request['description_Req'] != null)
                        Text(
                          request['description_Req'].toString(),
                          style: TextStyle(fontSize: 12, color: _textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: S.of(context).enterPrice,
                hintStyle: TextStyle(
                    color: _textMuted, fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.attach_money_rounded,
                    color: _green),
                suffixText: 'EGP',
                suffixStyle: const TextStyle(
                    color: _green, fontWeight: FontWeight.bold),
                filled: true,
                fillColor: _bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: _green, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  final price = double.tryParse(ctrl.text.trim());
                  if (price == null || price <= 0) return;
                  Navigator.pop(context);
                  _sendOffer(request['request_Id'].toString(), price);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  existing != null
                      ? S.of(context).editOffer
                      : S.of(context).sendOffer,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _green))
          : RefreshIndicator(
              color: _green,
              onRefresh: _fetchRequests,
              child: _requests.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: _requests.length,
                      itemBuilder: (_, i) => _buildRequestCard(
                          _requests[i] as Map<String, dynamic>),
                    ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 68,
      title: Image.asset('assets/icons/Green_logo.PNG', height: 44),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: Colors.grey.shade100, height: 1),
      ),
      actions: [
        GestureDetector(
          onTap: _showNotificationsSheet,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(right: 4),
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: _unreadCount > 0 ? _greenLight : _bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _unreadCount > 0
                      ? Icons.notifications_rounded
                      : Icons.notifications_outlined,
                  color: _unreadCount > 0 ? _green : _textMuted,
                  size: 22,
                ),
              ),
              if (_unreadCount > 0)
                Positioned(
                  top: 6, right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      _unreadCount > 99
                          ? '99+'
                          : '$_unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
      ],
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
              color: _greenLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.inbox_rounded,
                size: 52, color: _green),
          ),
          const SizedBox(height: 20),
          Text(
            S.of(context).noRequestsAvailable,
            style: const TextStyle(
              fontSize: 16,
              color: _textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.of(context).pullToRefresh,
            style: TextStyle(fontSize: 13, color: _textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> req) {
    final hasOffer = req['myOfferPrice'] != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _cardBg,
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
          // ── Top colored strip ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: hasOffer
                  ? Colors.amber.shade50
                  : _greenLight,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.build_circle_rounded,
                        size: 16,
                        color: hasOffer
                            ? Colors.amber.shade700
                            : _green,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          req['serviceName']?.toString() ?? '',
                          style: TextStyle(
                            color: hasOffer
                                ? Colors.amber.shade800
                                : _green,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasOffer)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 13,
                            color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text(
                          '${req['myOfferPrice']} EGP',
                          style: TextStyle(
                            color: Colors.amber.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: _greenLight,
                      child: Text(
                        (req['customerName']?.toString() ?? '?')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          color: _green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        req['customerName']?.toString() ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: _textDark,
                        ),
                      ),
                    ),
                  ],
                ),

                if (req['description_Req'] != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    req['description_Req'].toString(),
                    style: TextStyle(
                        fontSize: 13,
                        color: _textMuted,
                        height: 1.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                if (req['address'] != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 15,
                          color: Color(0xFFE57373)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          req['address'].toString(),
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFE57373)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _showOfferDialog(req),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          hasOffer ? Colors.white : _green,
                      elevation: 0,
                      side: hasOffer
                          ? const BorderSide(
                              color: _green, width: 1.5)
                          : null,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          hasOffer
                              ? Icons.edit_rounded
                              : Icons.send_rounded,
                          size: 16,
                          color: hasOffer ? _green : Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasOffer
                              ? S.of(context).editOffer
                              : S.of(context).sendOffer,
                          style: TextStyle(
                            color:
                                hasOffer ? _green : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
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

// ── Notifications Bottom Sheet ─────────────────────────────────────────────────
class _NotificationsSheet extends StatelessWidget {
  final List<dynamic>                  notifications;
  final int                            unreadCount;
  final Future<void> Function(dynamic) onMarkRead;
  final Future<void> Function()        onRefresh;

  const _NotificationsSheet({
    required this.notifications,
    required this.unreadCount,
    required this.onMarkRead,
    required this.onRefresh,
  });

  String _formatTime(String dateStr) {
    try {
      final dt   = DateTime.parse(dateStr).toLocal();
      final now  = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1)  return 'الآن';
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
      if (diff.inHours < 24)   return 'منذ ${diff.inHours} س';
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    const green      = Color(0xFF007052);
    const greenLight = Color(0xFFE8F5F0);
    const bg         = Color(0xFFF5F7FA);
    const textDark   = Color(0xFF1A2340);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, ctrl) => Column(
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: greenLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.notifications_rounded,
                        color: green, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).notifications,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        if (unreadCount > 0)
                          Text(
                            '$unreadCount ${S.of(context).unread}',
                            style: const TextStyle(
                                fontSize: 12, color: green),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Container(height: 1, color: Colors.grey.shade100),

            // List
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: const BoxDecoration(
                              color: greenLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                                Icons.notifications_off_outlined,
                                size: 40, color: green),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            S.of(context).noNotifications,
                            style: const TextStyle(
                              fontSize: 15,
                              color: textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      controller: ctrl,
                      padding:
                          const EdgeInsets.symmetric(vertical: 8),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => Container(
                        height: 1,
                        color: Colors.grey.shade100,
                        margin: const EdgeInsets.only(left: 72),
                      ),
                      itemBuilder: (ctx, i) {
                        final n      = notifications[i];
                        final isRead = n['isRead'] == true;
                        final title  = n['title']?.toString()     ?? '';
                        final body   = n['message']?.toString()   ?? '';
                        final time   = n['createdAt']?.toString() ?? '';

                        return InkWell(
                          onTap: () => onMarkRead(n),
                          child: Container(
                            color: isRead
                                ? Colors.transparent
                                : greenLight.withOpacity(0.5),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                    color: isRead ? bg : greenLight,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.notifications_rounded,
                                    size: 20,
                                    color: isRead
                                        ? Colors.grey.shade400
                                        : green,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              title,
                                              style: TextStyle(
                                                fontWeight: isRead
                                                    ? FontWeight.w500
                                                    : FontWeight.bold,
                                                fontSize: 14,
                                                color: textDark,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          if (!isRead)
                                            Container(
                                              width: 8, height: 8,
                                              margin: const EdgeInsets
                                                  .only(top: 4),
                                              decoration:
                                                  const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (body.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          body,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color:
                                                Colors.grey.shade600,
                                            height: 1.4,
                                          ),
                                          maxLines: 2,
                                          overflow:
                                              TextOverflow.ellipsis,
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        _formatTime(time),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isRead
                                              ? Colors.grey.shade400
                                              : green,
                                          fontWeight: isRead
                                              ? FontWeight.normal
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}