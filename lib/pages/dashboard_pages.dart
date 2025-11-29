import 'dart:ui';
import 'package:flutter/material.dart';

// ---------------------------- PAGES ----------------------------
import 'package:first_app/pages/buttom_pages/blank_page.dart';
import 'package:first_app/pages/buttom_pages/home_main_page.dart';
import 'package:first_app/pages/buttom_pages/profile_main_page.dart';

// ---------------------------- MAIN PAGE ----------------------------
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 1;

  // ---------------------------- LOGOUT ----------------------------
  void _logout() {
    print("User logged out");
  }

  // ---------------------------- PAGES LIST ----------------------------
  List<Widget> get _pages => [
    const BlankPage(),
    HomeMainPage(onLogout: _logout),
    ProfileMainPage(onLogout: _logout),
  ];

  // ---------------------------- TAB HANDLER ----------------------------
  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// --- Shared Background (same as other pages) ---
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// --- Foreground Content ---
          SafeArea(
            child: Column(
              children: [
                /// Pages
                Expanded(
                  child: IndexedStack(index: _selectedIndex, children: _pages),
                ),

                /// Bottom Navigation Bar
                _buildBottomNavBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  /// --- Bottom Navigation Bar ---
  Widget _buildBottomNavBar() {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 85,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            border: Border(
              top: BorderSide(
                color: Colors.white.withOpacity(0.25),
                width: 1.2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              /// Left Tab
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _buildTabIcon(
                    icon: Icons.account_balance_wallet,
                    index: 0,
                  ),
                ),
              ),

              const SizedBox(width: 190),

              /// Right Tab
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildTabIcon(icon: Icons.person, index: 2),
                ),
              ),
            ],
          ),
        ),

        /// Floating Center Button
        Positioned(bottom: 25, child: _buildCenterButton()),
      ],
    );
  }

  /// --- Center Floating Action Button ---
  Widget _buildCenterButton() {
    final isSelected = _selectedIndex == 1;

    return GestureDetector(
      onTap: () => _onTabSelected(1),
      child: AnimatedScale(
        scale: isSelected ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8E24AA), Color(0xFF6A1B9A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFF8E24AA).withOpacity(0.5)
                    : const Color(0xFF6A1B9A).withOpacity(0.3),
                blurRadius: isSelected ? 18 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  /// --- Tab Icon Builder ---
  Widget _buildTabIcon({required IconData icon, required int index}) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onTabSelected(index),
      child: AnimatedScale(
        scale: isSelected ? 1.25 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.85),
          size: isSelected ? 34 : 30,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(1, 1),
            ),
          ],
        ),
      ),
    );
  }
}
