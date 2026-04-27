import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';
import '../views/chat_view.dart';

class MyRequestsViewBody extends StatefulWidget {
  const MyRequestsViewBody({super.key});

  @override
  State<MyRequestsViewBody> createState() => _MyRequestsViewBodyState();
}

class _MyRequestsViewBodyState extends State<MyRequestsViewBody> {
  List<dynamic> requests = [];
  bool isLoading = true;

  final Map<String, String> _serviceImages = {
    'cleaning': 'cleaning.png',
    'plumbing': 'plumbing.png',
    'electricity': 'electricity.png',
    'carpentry': 'carpenter.png',
    'word / report': 'word.png',
    'presentation': 'presentation.png',
    'excel': 'excel.png',
    'cv creation': 'cv.png',
  };

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    try {
      setState(() => isLoading = true);
      final userName = await TokenStorage.getName();
      if (userName == null || userName.isEmpty) {
        setState(() => isLoading = false);
        return;
      }
      final response = await DioClient.dio.get('/api/Customer/all-requests');
      final List<dynamic> allRequests = response.data;
      setState(() {
        requests = allRequests.where((r) => r['customerName'] == userName).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("❌ Error: $e");
    }
  }

  Future<void> _acceptOffer(dynamic req) async {
    try {
      final offerId = req['offerId'];
      if (offerId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).no_offer_to_accept), backgroundColor: Colors.red));
        }
        return;
      }
      await DioClient.dio.post('/api/Customer/customer-approve', data: {"offerId": offerId});
      await _fetchRequests();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).offer_accepted_success), backgroundColor: const Color(0xFF007052)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).error_accepting_offer), backgroundColor: Colors.red));
      }
    }
  }

  String _getServiceImage(String? serviceName) {
    if (serviceName == null) return '';
    return _serviceImages[serviceName.toLowerCase().trim()] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF007052)));

    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_late_outlined, size: 100, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            Text(S.of(context).no_requests_found, style: const TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchRequests,
      color: const Color(0xFF007052),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: requests.length,
        itemBuilder: (context, index) => _buildRequestCard(requests[index]),
      ),
    );
  }

  Widget _buildRequestCard(dynamic req) {
    final String status = req['status'] ?? 'Pending';
    final String? serviceName = req['serviceName'];
    final String imageFile = _getServiceImage(serviceName);
    final bool hasPrice = req['price'] != null && req['price'] > 0;
    final bool hasOffers = status == "HasOffers";
    final bool isApproved = status == "Approved";
    final bool isPaid = status == "Paid";
    final bool showBottom = hasPrice || hasOffers || isApproved || isPaid;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 85, height: 85,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: const Color(0xFF007052).withOpacity(0.08)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: imageFile.isNotEmpty 
                      ? Image.asset('assets/images/$imageFile', fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildServiceIcon())
                      : _buildServiceIcon(),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(serviceName ?? S.of(context).services, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1A1A2E)))),
                          _buildStatusBadge(status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(req['description_Req'] ?? "", style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.location_on_outlined, req['address'] ?? ""),
                      const SizedBox(height: 4),
                      _buildInfoRow(Icons.phone_outlined, req['phone'] ?? ""),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showBottom)
            Container(
              decoration: BoxDecoration(color: const Color(0xFF007052).withOpacity(0.04), borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24))),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                  if (hasPrice) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          const Icon(Icons.monetization_on_outlined, color: Color(0xFF007052), size: 18),
                          const SizedBox(width: 6),
                          Text(S.of(context).price_offer, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ]),
                        Text("${req['price']} ${S.of(context).egp}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF007052))),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasOffers)
                    _buildFullButton(label: S.of(context).accept_offer, icon: Icons.check_circle_outline, color: const Color(0xFF007052), onTap: () => _showAcceptDialog(req))
                  else if (isApproved)
                    _buildFullButton(label: S.of(context).pay_now, icon: Icons.payment, color: Colors.orange, onTap: () => _goToChat(req))
                  else if (isPaid)
                    _buildFullButton(label: S.of(context).open_chat, icon: Icons.chat_bubble_outline, color: const Color(0xFF007052), onTap: () => _goToChat(req)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _goToChat(dynamic req) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatView(requestId: req['request_Id'], status: req['status'], price: req['price']?.toString() ?? '0')));
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 13, color: Colors.grey.shade500),
      const SizedBox(width: 4),
      Expanded(child: Text(text, style: TextStyle(color: Colors.grey.shade500, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]);
  }

  Widget _buildFullButton({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap, icon: Icon(icon, size: 20), label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
      ),
    );
  }

  Widget _buildServiceIcon() => Container(color: const Color(0xFF007052).withOpacity(0.08), child: const Icon(Icons.home_repair_service, size: 40, color: Color(0xFF007052)));

  void _showAcceptDialog(dynamic req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(children: [const Icon(Icons.check_circle, color: Color(0xFF007052)), const SizedBox(width: 8), Text(S.of(context).confirm_offer_title)]),
        content: Text("${S.of(context).confirm_offer_msg} ${req['price']} ${S.of(context).egp}?", style: const TextStyle(fontSize: 15, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(S.of(context).no, style: const TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007052), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
            onPressed: () { Navigator.pop(context); _acceptOffer(req); },
            child: Text(S.of(context).yes, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color; String label; IconData icon;
    switch (status) {
      case "HasOffers": color = Colors.purple; label = S.of(context).new_offer; icon = Icons.local_offer_outlined; break;
      case "Approved": color = Colors.blue; label = S.of(context).approved; icon = Icons.thumb_up_outlined; break;
      case "Paid": color = Colors.green; label = S.of(context).paid; icon = Icons.check_circle_outline; break;
      default: color = Colors.orange; label = S.of(context).pending; icon = Icons.hourglass_empty;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.3))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color), const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}