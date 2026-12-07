import 'package:flutter/material.dart';
import 'home_page.dart';
import 'find_page.dart';
import 'scanik_page.dart';
import 'profile_page.dart';
import 'rewards_page.dart';

class MainNavigationPage extends StatefulWidget {
  final int initialIndex;

  const MainNavigationPage({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late int _currentIndex;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _buttonGreen = Color(0xFF1F6B2B);

  // Daftar halaman utama yang menggunakan navbar
  final List<Widget> _pages = [
    const HomePage(),
    const FindPage(),
    const RewardsPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      height: 76 + MediaQuery.of(context).padding.bottom,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            icon: _currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
            label: 'Home',
            active: _currentIndex == 0,
            onTap: () => _onTabTapped(0),
          ),
          _navItem(
            icon: _currentIndex == 1 ? Icons.location_on : Icons.location_on_outlined,
            label: 'Find',
            active: _currentIndex == 1,
            onTap: () => _onTabTapped(1),
          ),
          Transform.translate(
            offset: const Offset(0, -14),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanikPage()),
                );
              },
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _buttonGreen,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x281F6B2B),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.center_focus_strong_rounded, color: Colors.white, size: 24),
                    SizedBox(height: 2),
                    Text(
                      'Scanik',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _navItem(
            icon: _currentIndex == 2
                ? Icons.confirmation_number_rounded
                : Icons.confirmation_number_outlined,
            label: 'Rewards',
            active: _currentIndex == 2,
            onTap: () => _onTabTapped(2),
          ),
          _navItem(
            icon: _currentIndex == 3 ? Icons.person_rounded : Icons.person_outline_rounded,
            label: 'Profile',
            active: _currentIndex == 3,
            onTap: () => _onTabTapped(3),
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final color = active ? _primaryGreen : const Color(0xFF9EA59E);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}