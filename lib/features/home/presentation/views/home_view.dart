// FILE: lib/features/home/presentation/views/home_view.dart
// ACTION: Replace your existing home_view.dart with this file.
// CHANGES:
//   1. Points badge is now live (fetched from backend via PointsProvider).
//   2. Tapping the badge shows a tooltip with points explanation.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/home/presentation/widgets/my_requests_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/profile_view_body.dart';
import 'package:sa3dny/features/home/presentation/widgets/services_view_body.dart';
import 'package:sa3dny/generated/l10n.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;
  DateTime? lastPressed;

  final List<Widget> _pages = const [
    ServicesViewBody(),
    MyRequestsViewBody(),
    ProfileViewBody(),
  ];

  @override
  void initState() {
    super.initState();
    // Fetch points once when home loads (user just logged in)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PointsProvider>().fetchPoints();
    });
  }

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
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'اضغط مرة أخرى للخروج'
                  : 'Press again to exit',
            ),
            backgroundColor: const Color(0xFF007052),
            duration: const Duration(seconds: 2),
          ));
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8F9),
        appBar: _currentIndex == 2
            ? null
            : AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.white,
                elevation: 0.5,
                toolbarHeight: 70,
                title: Image.asset('assets/icons/Green_logo.PNG', height: 60),
                actions: [_buildPointsBadge()],
              ),
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor:   const Color(0xFF007052),
            unselectedItemColor: const Color(0xFF8391A1),
            selectedLabelStyle:   const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
                label: Localizations.localeOf(context).languageCode == 'ar'
                    ? "طلباتي"
                    : "My Requests",
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded, size: 28),
                label: Localizations.localeOf(context).languageCode == 'ar'
                    ? "حسابي"
                    : "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ NEW: Live points badge — reads from PointsProvider
  Widget _buildPointsBadge() {
    return Consumer<PointsProvider>(
      builder: (_, provider, __) {
        return GestureDetector(
          onTap: () => _showPointsTooltip(provider.points),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF007052).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded, color: Color(0xFF007052), size: 20),
                const SizedBox(width: 4),
                provider.isLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          color: Color(0xFF007052),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "${provider.points}",
                        style: const TextStyle(
                          color: Color(0xFF007052),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPointsTooltip(int points) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF007052).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.stars_rounded,
                  color: Color(0xFF007052), size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              "$points",
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFF007052),
              ),
            ),
            const Text(
              "نقاط",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: const Text(
                "🎉 تكسب 10 نقاط مع كل عرض تقبله!\nاستمر في استخدام التطبيق لتجمع أكثر.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.6, color: Colors.black87),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("حلو!", style: TextStyle(color: Color(0xFF007052), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
