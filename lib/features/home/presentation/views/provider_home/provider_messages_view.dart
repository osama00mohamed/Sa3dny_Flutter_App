import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_chat_view.dart';
import 'package:sa3dny/generated/l10n.dart';

class ProviderMessagesView extends StatefulWidget {
  const ProviderMessagesView({super.key});

  @override
  ProviderMessagesViewState createState() => ProviderMessagesViewState();
}

class ProviderMessagesViewState extends State<ProviderMessagesView> {
  static const _green      = Color(0xFF007052);
  static const _greenLight = Color(0xFFE8F5F0);
  static const _bg         = Color(0xFFF5F7FA);
  static const _textDark   = Color(0xFF1A2340);
  static const _textMuted  = Color(0xFF8A94A6);

  List<dynamic> _conversations = [];
  bool          _isLoading     = true;
  String        _providerId    = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> refresh() => _fetchConversations();

  Future<void> _load() async {
    _providerId = await TokenStorage.getUserId() ?? '';
    await _fetchConversations();
  }

  Future<void> _fetchConversations() async {
    try {
      final res = await DioClient.dio.get(
        ApiConstants.providerConversations,
        queryParameters: {'providerId': _providerId},
      );
      if (mounted) {
        setState(() {
          _conversations = res.data as List? ?? [];
          _isLoading     = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'ChatOpen':   return _green;
      case 'ChatClosed': return Colors.grey;
      default:           return _textMuted;
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case 'ChatOpen':   return Icons.chat_bubble_rounded;
      case 'ChatClosed': return Icons.lock_rounded;
      default:           return Icons.chat_bubble_outline_rounded;
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'ChatOpen':   return S.of(context).statusChatOpen;
      case 'ChatClosed': return S.of(context).statusChatClosed;
      default:           return status ?? '';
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
          S.of(context).messages,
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
              onRefresh: _fetchConversations,
              child: _conversations.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: _conversations.length,
                      itemBuilder: (_, i) =>
                          _buildCard(_conversations[i]),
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
            child: const Icon(Icons.chat_bubble_outline_rounded,
                size: 52, color: _green),
          ),
          const SizedBox(height: 20),
          Text(
            S.of(context).noMessages,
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

  Widget _buildCard(dynamic conv) {
    final status   = conv['status']?.toString();
    final isClosed = status == 'ChatClosed';
    final name     = conv['customerName']?.toString() ?? '?';
    final initial  = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final sColor   = _statusColor(status);

    return GestureDetector(
      onTap: isClosed
          ? null
          : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProviderChatView(
                    requestId:    conv['requestId'].toString(),
                    customerName: name,
                    status:       status ?? '',
                  ),
                ),
              ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isClosed
              ? Colors.white.withOpacity(0.7)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isClosed ? 0.03 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar with status ring
              Stack(
                children: [
                  Container(
                    width: 54, height: 54,
                    decoration: BoxDecoration(
                      color: isClosed
                          ? Colors.grey.shade100
                          : _greenLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isClosed
                            ? Colors.grey.shade300
                            : _green.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: isClosed
                              ? Colors.grey.shade500
                              : _green,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 1, right: 1,
                    child: Container(
                      width: 16, height: 16,
                      decoration: BoxDecoration(
                        color: sColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isClosed
                                  ? _textMuted
                                  : _textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: sColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_statusIcon(status),
                                  size: 10, color: sColor),
                              const SizedBox(width: 4),
                              Text(
                                _statusLabel(status),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: sColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      conv['serviceName']?.toString() ?? '',
                      style: const TextStyle(
                          color: _green,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                    if (conv['lastMessage'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        conv['lastMessage'].toString(),
                        style: TextStyle(
                            fontSize: 13,
                            color: isClosed
                                ? _textMuted
                                : Colors.grey.shade600,
                            height: 1.3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              if (!isClosed) ...[
                const SizedBox(width: 10),
                const Icon(Icons.chevron_right_rounded,
                    color: _green, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}