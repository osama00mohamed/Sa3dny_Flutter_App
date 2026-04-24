import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/widgets/service_detail_card.dart';
import 'package:sa3dny/generated/l10n.dart';


class HomeServicesView extends StatelessWidget {
  const HomeServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      appBar: AppBar(
        title: Text(S.of(context).homeServices),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 1, 
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.75, 
        children: [
          ServiceDetailCard(
            title: S.of(context).cleaning,
            imagePath: 'assets/images/cleaning.png',
            bgColor: Colors.blue,
          ),
          ServiceDetailCard(
            title: S.of(context).plumbing,
            imagePath: 'assets/images/plumbing.png',
            bgColor: Colors.orange,
          ),
          ServiceDetailCard(
            title: S.of(context).electricity,
            imagePath: 'assets/images/electricity.png',
            bgColor: Colors.yellow,
          ),
          ServiceDetailCard(
            title: S.of(context).carpentry,
            imagePath: 'assets/images/carpenter.png',
            bgColor: Colors.purple,
          ),
        ],
      ),
    );
  }
}