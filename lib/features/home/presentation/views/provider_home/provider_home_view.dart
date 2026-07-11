import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_dashboard_view.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_messages_view.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_booking_view.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_profile_view.dart';
import 'package:sa3dny/generated/l10n.dart';

final dashboardKey = GlobalKey<ProviderDashboardViewState>();
final messagesKey  = GlobalKey<ProviderMessagesViewState>();
final bookingKey   = GlobalKey<ProviderBookingViewState>();
final profileKey   = GlobalKey<ProviderProfileViewState>();

class ProviderHomeView extends StatefulWidget {
  const ProviderHomeView({super.key});

  @override
  State<ProviderHomeView> createState() => _ProviderHomeViewState();
}

class _ProviderHomeViewState extends State<ProviderHomeView> {
  int       _currentIndex  = 0;
  DateTime? _lastBackPress;

  late final List<Widget> _pages = [
    ProviderDashboardView(key: dashboardKey),
    ProviderMessagesView(key: messagesKey),
    ProviderBookingView(key: bookingKey),
    ProviderProfileView(key: profileKey),
  ];

  void _onTabTapped(int index) {
    if (index == _currentIndex) {
      _refreshTab(index);
    } else {
      setState(() => _currentIndex = index);
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshTab(index));
    }
  }

  void _refreshTab(int index) {
    switch (index) {
      case 0: dashboardKey.currentState?.refresh(); break;
      case 1: messagesKey.currentState?.refresh();  break;
      case 2: bookingKey.currentState?.refresh();   break;
      case 3: profileKey.currentState?.refresh();   break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context).pressAgainToExit),
              backgroundColor: const Color(0xFF007052),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8F9),
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            selectedItemColor:    const Color(0xFF007052),
            unselectedItemColor:  const Color(0xFF8391A1),
            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            items: [
              BottomNavigationBarItem(
                icon:       const Icon(Icons.dashboard_outlined),
                activeIcon: const Icon(Icons.dashboard_rounded, size: 28),
                label: S.of(context).dashboard,
              ),
              BottomNavigationBarItem(
                icon:       const Icon(Icons.chat_bubble_outline_rounded),
                activeIcon: const Icon(Icons.chat_bubble_rounded, size: 28),
                label: S.of(context).messages,
              ),
              BottomNavigationBarItem(
                icon:       const Icon(Icons.assignment_outlined),
                activeIcon: const Icon(Icons.assignment_rounded, size: 28),
                label: S.of(context).booking,
              ),
              BottomNavigationBarItem(
                icon:       const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded, size: 28),
                label: S.of(context).profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}