import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/widgets/service_detail_card.dart';
import 'package:sa3dny/generated/l10n.dart';

class EducationalServicesView extends StatelessWidget {
  const EducationalServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      appBar: AppBar(
        title: Text(S.of(context).educationalServices),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 1,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.75, // تناسق الأبعاد ليكون الكارت مريحاً للعين
        children: [
          // إضافة الـ IDs الخاصة بكل خدمة تعليمية بناءً على الـ Seed Data
          ServiceDetailCard(
            title: S.of(context).wordReport,
            imagePath: 'assets/images/word.png',
            bgColor: Colors.blue,
            serviceId: "55555555-5555-5555-5555-555555555555",
          ),
          ServiceDetailCard(
            title: S.of(context).presentation,
            imagePath: 'assets/images/presentation.png',
            bgColor: Colors.orange,
            serviceId: "66666666-6666-6666-6666-666666666666",
          ),
          ServiceDetailCard(
            title: S.of(context).excel,
            imagePath: 'assets/images/excel.png',
            bgColor: Colors.green,
            serviceId: "77777777-7777-7777-7777-777777777777",
          ),
          ServiceDetailCard(
            title: S.of(context).cvCreation,
            imagePath: 'assets/images/cv.png',
            bgColor: Colors.purple,
            serviceId: "88888888-8888-8888-8888-888888888888",
          ),
        ],
      ),
    );
  }
}
