import 'package:flutter/material.dart';

class MobileNav extends StatelessWidget {
  final String activeTab;
  final Function(String) onTabChange;

  const MobileNav({
    super.key,
    required this.activeTab,
    required this.onTabChange,
  });

  final List<MobileNavItem> navItems = const [
    MobileNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', route: 'home'),
    MobileNavItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Patients', route: 'patients'),
    MobileNavItem(icon: Icons.medical_services_outlined, activeIcon: Icons.medical_services, label: 'Records', route: 'records'),
    MobileNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile', route: 'profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: navItems.indexWhere((item) => item.route == activeTab),
        onTap: (index) {
          onTabChange(navItems[index].route);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF3BC1A8),
        unselectedItemColor: const Color(0xFF9CA3AF),
        selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: navItems.map((item) {
          final isActive = activeTab == item.route;
          return BottomNavigationBarItem(
            icon: Icon(item.icon, size: 24),
            activeIcon: Icon(item.activeIcon, size: 24),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class MobileNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;

  const MobileNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}