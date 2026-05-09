import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'chat_view.dart';

class PaymentProofView extends StatefulWidget {
  final String requestId;
  final String amount;

  const PaymentProofView({
    super.key,
    required this.requestId,
    required this.amount,
  });

  @override
  State<PaymentProofView> createState() => _PaymentProofViewState();
}

class _PaymentProofViewState extends State<PaymentProofView> {
  File? _image;
  bool  _isSubmitting = false;
  final _phoneCtrl    = TextEditingController();
  final _formKey      = GlobalKey<FormState>();

  static const String _walletNumber = "01023354598";
  static const String _instapayLink =
      "https://ipn.eg/S/osama7mohamed11/instapay/9ckbMk";

  static const _bg      = Color(0xFFF4F6F8);
  static const _surface = Colors.white;
  static const _primary = Color(0xFF007052);
  static const _border  = Color(0xFFE2E8F0);

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      _snack(S.of(context).error_pick_image, Colors.red);
      return;
    }
    setState(() => _isSubmitting = true);

    try {
      final fileName = _image!.path.split('/').last;
      final formData = FormData.fromMap({
        "RequestId":    widget.requestId,
        "Amount":       widget.amount,
        "Method":       "Wallet/Instapay",
        "SenderNumber": _phoneCtrl.text.trim(),
        "Image": await MultipartFile.fromFile(_image!.path, filename: fileName),
      });

      final response = await DioClient.dio.post(
        ApiConstants.submitPaymentProof,
        data: formData,
      );

      if (response.statusCode == 200 && mounted) {
        // ✅ لا نضيف نقاط هنا إطلاقاً
        // النقاط تتضاف في الـ backend عند ApprovePayment
        // وبتتحدث في الـ Flutter عبر fetchPoints في my_requests_view_body
        _showSuccess();
      }
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response?.data['message']?.toString() ?? S.of(context).payment_failed)
          : (e.response?.data?.toString() ?? S.of(context).payment_failed);
      _snack(msg, Colors.red);
    } catch (_) {
      _snack(S.of(context).payment_failed, Colors.red);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: _primary, size: 48),
            ),
            const SizedBox(height: 18),
            Text(S.of(context).payment_sent_title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                    color: Color(0xFF1E293B))),
            const SizedBox(height: 10),
            // ✅ وضحنا للكاستومر إن النقاط بتيجي بعد موافقة الأدمن
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(children: [
                Icon(Icons.info_outline_rounded,
                    color: Colors.blue.shade600, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.of(context).points_after_admin,
                    style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 12,
                        height: 1.4),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Text(S.of(context).payment_sent_msg,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 13, height: 1.5)),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatView(
                        requestId: widget.requestId,
                        status:    "PaymentSubmitted",
                        price:     widget.amount,
                      ),
                    ),
                  );
                },
                child: Text(S.of(context).ok,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _openInstapay() async {
    final uri = Uri.parse(_instapayLink);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _snack(S.of(context).cannot_open_link, Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        title: Text(S.of(context).confirm_payment,
            style: const TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w600,
                fontSize: 17)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            _AmountCard(amount: widget.amount),
            const SizedBox(height: 24),

            _SectionLabel(S.of(context).payment_methods),
            const SizedBox(height: 10),
            _InfoTile(
              icon: Icons.phone_android_rounded,
              label: S.of(context).wallet_number_label,
              value: _walletNumber,
              accentColor: Colors.red.shade400,
            ),
            const SizedBox(height: 10),
            _InstapayTile(hint: S.of(context).instapay_hint, onTap: _openInstapay),
            const SizedBox(height: 24),

            _SectionLabel(S.of(context).sender_phone_label),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B)),
              decoration: _fieldDecor(
                  S.of(context).sender_phone_hint, Icons.send_to_mobile_rounded),
              validator: (v) =>
                  (v == null || v.isEmpty) ? S.of(context).thisIsRequired : null,
            ),
            const SizedBox(height: 24),

            _SectionLabel(S.of(context).upload_screenshot_hint),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 185,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _surface,
                  border: Border.all(
                    color: _image == null ? _border : _primary,
                    width: _image == null ? 1.5 : 2,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: _image == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 44, color: Colors.grey.shade400),
                          const SizedBox(height: 10),
                          Text(S.of(context).pick_image_label,
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 13)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_image!, fit: BoxFit.cover),
                      ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  disabledBackgroundColor: _primary.withOpacity(0.45),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : Text(S.of(context).submit_for_review,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  InputDecoration _fieldDecor(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
    prefixIcon: Icon(icon, color: _primary, size: 20),
    filled: true,
    fillColor: _surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primary, width: 1.8)),
    errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red)),
    focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.8)),
  );
}

// ── Sub-widgets (unchanged) ────────────────────────────────────────────────

class _AmountCard extends StatelessWidget {
  final String amount;
  const _AmountCard({required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF007052),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: const Color(0xFF007052).withOpacity(0.3),
          blurRadius: 18, offset: const Offset(0, 6),
        )],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.receipt_long_rounded, color: Colors.white70, size: 16),
          const SizedBox(width: 6),
          Text(S.of(context).required_amount,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(amount,
              style: const TextStyle(
                  color: Colors.white, fontSize: 46,
                  fontWeight: FontWeight.bold, letterSpacing: -1)),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Text(S.of(context).egp,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500)),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.shield_rounded, color: Colors.amber, size: 14),
            const SizedBox(width: 6),
            // ✅ وضحنا إن النقاط بعد الموافقة مش فوراً
            Text(S.of(context).points_after_admin,
                style: const TextStyle(color: Colors.white, fontSize: 11)),
          ]),
        ),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: Color(0xFF64748B), fontSize: 12,
          fontWeight: FontWeight.w600, letterSpacing: 0.4));
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color accentColor;
  const _InfoTile({required this.icon, required this.label,
      required this.value, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentColor, size: 20),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          const SizedBox(height: 3),
          Text(value,
              style: const TextStyle(color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8)),
        ]),
      ]),
    );
  }
}

class _InstapayTile extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;
  const _InstapayTile({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.purple.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.purple.shade100),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.link_rounded, color: Colors.purple, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("InstaPay",
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
              const SizedBox(height: 3),
              Text(hint,
                  style: const TextStyle(
                      color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 14)),
            ]),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.purple),
        ]),
      ),
    );
  }
}