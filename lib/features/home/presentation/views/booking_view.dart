import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/home/presentation/views/widgets/booking_form_fields.dart';
import 'package:sa3dny/generated/l10n.dart';

class BookingView extends StatefulWidget {
  final String serviceId;
  final String serviceName;

  const BookingView({
    super.key,
    required this.serviceId,
    required this.serviceName,
  });

  @override
  State<BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<BookingView> {
  final _formKey   = GlobalKey<FormState>();
  final _descCtrl  = TextEditingController();
  final _addrCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isLoading  = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    _addrCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final customerId = await TokenStorage.getUserId();

      if (customerId == null || customerId.isEmpty) {
        _showDialog(
            success: false,
            message: 'User session expired. Please login again.');
        return;
      }

      await DioClient.dio.post(
        ApiConstants.createRequest,
        data: {
          'customer_Id':     customerId,
          'service_Id':      widget.serviceId,
          'description_Req': _descCtrl.text.trim(),
          'address':         _addrCtrl.text.trim(),
          'phone':           _phoneCtrl.text.trim(),
        },
      );

      _showDialog(success: true);
    } on DioException catch (e) {
      debugPrint('DIO ERROR ${e.response?.statusCode}: ${e.response?.data}');
      final msg = e.response?.data?['message']?.toString() ??
          'Request failed. Please try again.';
      _showDialog(success: false, message: msg);
    } catch (e) {
      debugPrint('ERROR: $e');
      _showDialog(success: false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showDialog({required bool success, String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: success ? const Color(0xFF007052) : Colors.red,
              size: 70,
            ),
            const SizedBox(height: 20),
            Text(
              message ??
                  (success
                      ? S.of(context).sentSuccessfully
                      : S.of(context).requestFailed),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007052),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context);
                if (success) Navigator.pop(context);
              },
              child: Text(S.of(context).ok,
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(S.of(context).requestService),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF007052)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildServiceBadge(),
                    const SizedBox(height: 30),

                    BookingInputField(
                      controller: _descCtrl,
                      label: S.of(context).description,
                      hint: S.of(context).whatDoYouNeedExactly,
                      icon: Icons.edit_note,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 20),

                    BookingInputField(
                      controller: _addrCtrl,
                      label: S.of(context).address,
                      hint: S.of(context).whereIsTheServiceLocation,
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 20),

                    BookingInputField(
                      controller: _phoneCtrl,
                      label: S.of(context).phoneNumber,
                      hint: S.of(context).numberToContactYou,
                      icon: Icons.phone_android,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007052),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                          elevation: 2,
                        ),
                        onPressed: _submitRequest,
                        child: Text(
                          S.of(context).confirmRequest,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildServiceBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF007052).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
            color: const Color(0xFF007052).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline,
              color: Color(0xFF007052)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${S.of(context).selectedService}: ${widget.serviceName}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF007052)),
            ),
          ),
        ],
      ),
    );
  }
}
