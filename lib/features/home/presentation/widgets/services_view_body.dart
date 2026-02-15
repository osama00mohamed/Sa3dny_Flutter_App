import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'service_card_item.dart';

class ServicesViewBody extends StatelessWidget {
  const ServicesViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 50),
      physics: const BouncingScrollPhysics(),
      children: [
        ServiceCardItem(
          title: S.of(context).homeServices,
          description: S.of(context).homeServicesDesc, 
          imagePath: "assets/icons/home.png",
        ),
        ServiceCardItem(
          title: S.of(context).educationalServices,
          description: S.of(context).educationalServicesDesc, 
          imagePath: "assets/icons/education.png",
        ),
        ServiceCardItem(
          title: S.of(context).healthServices,
          description: S.of(context).healthServicesDesc, 
          imagePath: "assets/icons/medical.png",
          isComingSoon: true,
        ),
        ServiceCardItem(
          title: S.of(context).accommodationServices,
          description: S.of(context).accommodationServicesDesc, 
          imagePath: "assets/icons/housing.png",
          isComingSoon: true,
        ),
      ],
    );
  }
}