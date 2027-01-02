import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import '../services/usage_tracker.dart';
import '../state/library_controller.dart';
import 'exam_vault_tab.dart';
import 'home_tab.dart';
import 'offline_shelf_tab.dart';
import 'profile_tab.dart';
import 'upload_exam_paper_screen.dart';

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

  Future<void> _onUploadPressed() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const UploadExamPaperScreen(),
      ),
    );

    if (!mounted) return;
    if (result == true) {
      _controller.selectTab(1);
    }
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

    final currentIndex = _controller.currentTabIndex.clamp(0, pages.length - 1);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && currentIndex != 0) {
          _controller.selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: navyBg,
        extendBody: true,
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset > 0 ? bottomInset : 12),
          child: SizedBox(
            height: 78,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 66,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(34),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        decoration: BoxDecoration(
                          color: navBg.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(34),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _FloatingNavItem(
                                index: 0,
                                currentIndex: currentIndex,
                                label: 'Home',
                                icon: Icons.home_outlined,
                                activeIcon: Icons.home,
                                onTap: () => _controller.selectTab(0),
                              ),
                            ),
                            Expanded(
                              child: _FloatingNavItem(
                                index: 1,
                                currentIndex: currentIndex,
                                label: 'Exam Vault',
                                icon: Icons.assignment_outlined,
                                activeIcon: Icons.assignment,
                                onTap: () => _controller.selectTab(1),
                              ),
                            ),
                            const SizedBox(width: 64),
                            Expanded(
                              child: _FloatingNavItem(
                                index: 2,
                                currentIndex: currentIndex,
                                label: 'Offline Shelf',
                                icon: Icons.inventory_2_outlined,
                                activeIcon: Icons.inventory_2,
                                onTap: () => _controller.selectTab(2),
                              ),
                            ),
                            Expanded(
                              child: _FloatingNavItem(
                                index: 3,
                                currentIndex: currentIndex,
                                label: 'Profile',
                                icon: Icons.person_outline,
                                activeIcon: Icons.person,
                                onTap: () => _controller.selectTab(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => unawaited(_onUploadPressed()),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: navBg,
                          border: Border.all(
                            color: goldAccent.withValues(alpha: 0.75),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: goldAccent.withValues(alpha: 0.25),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final VoidCallback onTap;

  const _FloatingNavItem({
    required this.index,
    required this.currentIndex,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? _MainNavigationScreenState.goldAccent.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 21,
                color: isSelected
                    ? _MainNavigationScreenState.goldAccent
                    : Colors.white60,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? _MainNavigationScreenState.goldAccent
                      : Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


