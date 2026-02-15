import 'package:flutter/material.dart';
import 'package:sa3dny/features/home/presentation/widgets/services_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/points_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/settings_view_body.dart';
import 'package:sa3dny/generated/l10n.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 75,
        title: Image.asset(
          'assets/icons/Green_logo.PNG',
          height: 70,
        ),
        centerTitle: false,
        actions: [
          _buildPointsBadge(), // استعادة عداد النقاط في الأعلى
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          ServicesViewBody(),
          PointsViewBody(),
          SettingsViewBody(), // إعادة الإعدادات للصفحات الرئيسية
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        selectedItemColor: const Color(0xFF007052),
        unselectedItemColor: const Color(0xFF8391A1),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.grid_view_rounded),
            label: S.of(context).services,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.stars_rounded),
            label: S.of(context).points,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_rounded),
            label: S.of(context).settings,
          ),
        ],
      ),
    );
  }

  Widget _buildPointsBadge() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF007052).withOpacity(0.08),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.monetization_on_rounded, color: Color(0xFF007052), size: 30),
          SizedBox(width: 6),
          Text(
            "0",
            style: TextStyle(color: Color(0xFF007052), fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}