import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../services/usage_tracker.dart';
import '../state/library_controller.dart';
import 'exam_vault_tab.dart';
import 'home_tab.dart';
import 'offline_shelf_tab.dart';
import 'profile_tab.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  static const Color navyBg = Color(0xFF121622);
  static const Color navBg = Color(0xFF1A2030);
  static const Color goldAccent = Color(0xFFD99B26);

  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = LibraryController();
    _controller.addListener(_onControllerChanged);
    unawaited(UsageTracker.instance.startSession(appVersion: '1.0.0+1'));
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(UsageTracker.instance.onAppResumed(appVersion: '1.0.0+1'));
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(UsageTracker.instance.onAppPaused());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(UsageTracker.instance.onAppPaused());
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _openSubjectInVault(String subject) {
    _controller.setSubject(subject);
    _controller.selectTab(1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Filtered Exam Vault by $subject'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(
        controller: _controller,
        onSubjectSelected: _openSubjectInVault,
      ),
      ExamVaultTab(
        controller: _controller,
      ),
      OfflineShelfTab(
        controller: _controller,
      ),
      ProfileTab(
        controller: _controller,
      ),
    ];

    final currentIndex = _controller.currentTabIndex;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && currentIndex != 0) {
          _controller.selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: navyBg,
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: _controller.selectTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: navBg,
            selectedItemColor: goldAccent,
            unselectedItemColor: Colors.white60,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                activeIcon: Icon(Icons.assignment),
                label: 'Exam Vault',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_outlined),
                activeIcon: Icon(Icons.inventory_2),
                label: 'Offline Shelf',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
