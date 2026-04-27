import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/views/booking_view.dart';
import 'package:sa3dny/generated/l10n.dart';

class ServiceDetailCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color bgColor;
  final String serviceId;

  const ServiceDetailCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.bgColor,
    required this.serviceId,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double cardWidth = constraints.maxWidth;
        double imageHeight = cardWidth * 0.9;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // الآن النقر على أي مكان في الكارت سينقلك لصفحة الحجز
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      BookingView(serviceId: serviceId, serviceName: title),
                ),
              );
            },
            borderRadius: BorderRadius.circular(25),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // النصف العلوي: الصورة
                  Container(
                    height: imageHeight,
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: bgColor.withOpacity(0.15),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(25),
                        topRight: Radius.circular(25),
                        bottomLeft: Radius.circular(100),
                        bottomRight: Radius.circular(100),
                      ),
                    ),
                    child: Image.asset(imagePath, fit: BoxFit.contain),
                  ),

                  // النصف السفلي: العنوان والزر
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E232C),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // أبقينا على الزر ليعطي تلميحاً للمستخدم (Visual Cue)
                          // ولكن النقر يعمل على الكارت كله الآن
                          IgnorePointer(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E232C),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                              ),
                              onPressed:
                                  () {}, // لا نحتاج للأكشن هنا لأن الأب (InkWell) سيتولى الأمر
                              child: Text(
                                S.of(context).bookNow,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
