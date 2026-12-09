import 'package:material_ui/material_ui.dart';
import '../state /library_controller.dart';
import 'exam_vault_tab.dart';
import 'home_tab.dart';
import 'offline_shelf_tab.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const Color navyBg = Color(0xFF121622);
  static const Color navBg = Color(0xFF1A2030);
  static const Color goldAccent = Color(0xFFD99B26);

  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LibraryController();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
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
        onSubjectSelected: _openSubjectInVault,
      ),
      ExamVaultTab(
        controller: _controller,
      ),
      OfflineShelfTab(
        controller: _controller,
      ),
      const _PlaceholderTab(
        title: 'Profile',
        subtitle: 'Student level, study preferences, and app info.',
        icon: Icons.person_outline,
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

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderTab({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _MainNavigationScreenState.navyBg,
      appBar: AppBar(
        backgroundColor: _MainNavigationScreenState.navyBg,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: _MainNavigationScreenState.goldAccent),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}







/*import 'package:material_ui/material_ui.dart';
import '../state /library_controller.dart';
import 'exam_vault_tab.dart';
import 'home_tab.dart';
import 'offline_shelf_tab.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const Color navyBg = Color(0xFF121622);
  static const Color navBg = Color(0xFF1A2030);
  static const Color goldAccent = Color(0xFFD99B26);

  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LibraryController();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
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
        onSubjectSelected: _openSubjectInVault,
      ),
      ExamVaultTab(
        controller: _controller,
      ),
      const _PlaceholderTab(
        title: 'Offline Shelf',
        subtitle: 'Saved papers and marking guides for offline reading.',
        icon: Icons.inventory_2_outlined,
      ),
      const _PlaceholderTab(
        title: 'Profile',
        subtitle: 'Student level, study preferences, and app info.',
        icon: Icons.person_outline,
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

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderTab({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _MainNavigationScreenState.navyBg,
      appBar: AppBar(
        backgroundColor: _MainNavigationScreenState.navyBg,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: _MainNavigationScreenState.goldAccent),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
*/