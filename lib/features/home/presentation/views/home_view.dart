import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa3dny/features/home/presentation/widgets/services_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/my_requests_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/profile_view_body.dart';
import 'package:sa3dny/generated/l10n.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;
  DateTime? lastPressed;

  // القائمة المحدثة بالصفحات الاحترافية
  final List<Widget> _pages = const [
    ServicesViewBody(),
    MyRequestsViewBody(), // صفحة الطلبات (بديلة للـ Points)
    ProfileViewBody(),    // صفحة الحساب الشخصي (بديلة للـ Settings)
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final now = DateTime.now();
        final isExitWarning = lastPressed == null || 
            now.difference(lastPressed!) > const Duration(seconds: 2);

        if (isExitWarning) {
          lastPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                Localizations.localeOf(context).languageCode == 'ar' 
                ? 'اضغط مرة أخرى للخروج' 
                : 'Press again to exit',
              ),
              backgroundColor: const Color(0xFF007052),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop(); // الخروج النهائي
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8F9),
        appBar: _currentIndex == 2 
          ? null // إخفاء الـ AppBar في صفحة البروفايل لأنها تحتوي على Header خاص بها
          : AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0.5,
              toolbarHeight: 70,
              title: Image.asset(
                'assets/icons/Green_logo.PNG',
                height: 60,
              ),
              actions: [
                _buildPointsBadge(),
              ],
            ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: const Color(0xFF007052),
            unselectedItemColor: const Color(0xFF8391A1),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.grid_view_rounded),
                activeIcon: const Icon(Icons.grid_view_rounded, size: 28),
                label: S.of(context).services,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.assignment_outlined),
                activeIcon: const Icon(Icons.assignment_rounded, size: 28),
                label: Localizations.localeOf(context).languageCode == 'ar' ? "طلباتي" : "My Requests",
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded, size: 28),
                label: Localizations.localeOf(context).languageCode == 'ar' ? "حسابي" : "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPointsBadge() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF007052).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.stars_rounded, color: Color(0xFF007052), size: 20),
          SizedBox(width: 4),
          Text(
            "150",
            style: TextStyle(
              color: Color(0xFF007052),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}