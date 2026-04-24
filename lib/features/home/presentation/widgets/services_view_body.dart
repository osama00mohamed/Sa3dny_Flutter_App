import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/views/educational_services_view.dart';
import 'package:sa3dny/features/home/presentation/views/home_services_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'service_card_item.dart';

class ServicesViewBody extends StatelessWidget {
  const ServicesViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      physics: const BouncingScrollPhysics(),
      children: [
        ServiceCardItem(
          title: S.of(context).homeServices,
          description: S.of(context).homeServicesDesc,
          mediaPath: "assets/video/homeV.mp4",
          rating: 4.8,
          totalOrders: 200,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HomeServicesView()),
            );
          },
        ),

        ServiceCardItem(
          title: S.of(context).educationalServices,
          description: S.of(context).educationalServicesDesc,
          mediaPath: "assets/video/edu.mp4",
          rating: 4.2,
          totalOrders: 150,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EducationalServicesView(),
              ),
            );
          },
        ),

        ServiceCardItem(
          title: S.of(context).healthServices,
          description: S.of(context).healthServicesDesc,
          mediaPath: "assets/video/med.mp4",
          rating: 4.0,
          totalOrders: 210,
          isComingSoon: true,
        ),
      ],
    );
  }
}
