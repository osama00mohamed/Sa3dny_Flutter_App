import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/home/presentation/widgets/booking_form_fields.dart';
import 'package:sa3dny/generated/l10n.dart';

class BookingView extends StatefulWidget {
  final String serviceId;
  final String serviceName;

  const BookingView({
    super.key, 
    required this.serviceId, 
    required this.serviceName
  });

  @override
  State<BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<BookingView> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  /// دالة إرسال الطلب للسيرفر
  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      // ✅ جلب الـ ID الحقيقي الخاص بالمستخدم من التخزين الآمن
      // هذا الـ ID تم تخزينه أثناء عملية الـ Login المحدثة
      final customerId = await TokenStorage.getUserId();

      // تجهيز البيانات لتطابق CreateRequestDto في السيرفر
      final data = {
        "customer_Id": customerId, // استخدام المعرف الديناميكي بدلاً من الثابت
        "service_Id": widget.serviceId,
        "description_Req": _descController.text,
        "address": _addressController.text,
        "phone": _phoneController.text,
      };

      // إرسال الطلب عبر DioClient
      final response = await DioClient.dio.post(
        '/api/Customer/request',
        data: data,
      );

      // التحقق من نجاح العملية
      if (response.statusCode == 200 || response.statusCode == 201) {
        _showStatusDialog(success: true);
      }
    } on DioException catch (e) {
      debugPrint("=== DIO ERROR ${e.response?.statusCode} ===");
      debugPrint("Error Data: ${e.response?.data}");
      _showStatusDialog(success: false);
    } catch (e) {
      debugPrint("=== GENERAL ERROR: $e ===");
      _showStatusDialog(success: false);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// عرض رسالة النجاح أو الفشل للمستخدم
  void _showStatusDialog({required bool success}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              success ? S.of(context).sentSuccessfully : S.of(context).requestFailed,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007052),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context); // إغلاق الديالوج
                if (success) {
                  Navigator.pop(context); // العودة للصفحة السابقة عند النجاح
                }
              },
              child: Text(
                S.of(context).ok, 
                style: const TextStyle(color: Colors.white)
              ),
            )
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
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF007052)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildServiceBadge(),
                    const SizedBox(height: 30),
                    
                    // حقل وصف الطلب
                    BookingInputField(
                      controller: _descController,
                      label: S.of(context).description,
                      hint: S.of(context).whatDoYouNeedExactly,
                      icon: Icons.edit_note,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 20),
                    
                    // حقل العنوان
                    BookingInputField(
                      controller: _addressController,
                      label: S.of(context).address,
                      hint: S.of(context).whereIsTheServiceLocation,
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 20),
                    
                    // حقل الهاتف
                    BookingInputField(
                      controller: _phoneController,
                      label: S.of(context).phoneNumber,
                      hint: S.of(context).numberToContactYou,
                      icon: Icons.phone_android,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 40),
                    
                    // زر التأكيد والإرسال
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007052),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)
                          ),
                          elevation: 2,
                        ),
                        onPressed: _submitRequest,
                        child: Text(
                          S.of(context).confirmRequest,
                          style: const TextStyle(
                            color: Colors.white, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// عرض اسم الخدمة المختارة بشكل مميز
  Widget _buildServiceBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF007052).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF007052).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF007052)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "${S.of(context).selectedService}: ${widget.serviceName}",
              style: const TextStyle(
                fontWeight: FontWeight.bold, 
                color: Color(0xFF007052)
              ),
            ),
          ),
        ],
      ),
    );
  }
}