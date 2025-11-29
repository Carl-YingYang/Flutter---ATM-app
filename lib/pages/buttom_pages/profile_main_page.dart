import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// PAGES
import 'package:first_app/pages/accounts_page.dart';
import 'package:first_app/pages/cards_pages.dart';
import 'package:first_app/pages/home_pages/check_balance.dart';
import 'package:first_app/pages/home_pages/change_pin_page.dart';
import 'package:first_app/pages/linked_accounts.dart';
import 'package:first_app/pages/settings_page.dart';
import 'package:first_app/pages/notifications_page.dart';

// ---------------------------- MAIN PAGE ----------------------------

class ProfileMainPage extends StatefulWidget {
  final VoidCallback? onLogout;

  const ProfileMainPage({super.key, this.onLogout});

  @override
  State<ProfileMainPage> createState() => _ProfileMainPageState();
}

class _ProfileMainPageState extends State<ProfileMainPage> {
  UserAccount? currentAccount;
  double balance = 0.0;
  int totalAccounts = 0;
  int totalCards = 3; // static for now, can be dynamic if needed

  @override
  void initState() {
    super.initState();
    _loadCurrentAccount();
  }

  // ---------------------------- LOADERS ----------------------------

  Future<void> _loadCurrentAccount() async {
    final account = await AccountManager.getCurrentAccount();
    final accountBalance = await AccountManager.getBalance(account.id);
    final allAccounts = await AccountManager.getAllAccounts();

    setState(() {
      currentAccount = account;
      balance = accountBalance;
      totalAccounts = allAccounts.length;
    });
  }

  // ---------------------------- UI ----------------------------

  @override
  Widget build(BuildContext context) {
    if (currentAccount == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// BACKGROUND
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// FOREGROUND
          SafeArea(
            child: Column(
              children: [
                /// PROFILE HEADER
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: _buildProfileHeader(context),
                ),

                /// MENU ITEMS
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildMenuList(context),
                  ),
                ),

                /// LOGOUT BUTTON
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: _buildLogoutButton(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  Widget _buildProfileHeader(BuildContext context) {
    return _glassContainer(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Stack(
        children: [
          Column(
            children: [
              // Profile Picture
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundImage: AssetImage(currentAccount!.profilePicPath),
                ),
              ),
              const SizedBox(height: 16),

              // Name
              Text(
                currentAccount!.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Account Number
              _glassContainer(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Text(
                  "Account ${currentAccount!.accountNumber}",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatTile(
                    context,
                    value:
                        "₱${NumberFormat("#,##0.00", "en_US").format(balance)}",
                    label: "Balance",
                    color: Colors.greenAccent,
                    page: const CheckBalancePage(),
                  ),
                  _divider(),
                  _buildStatTile(
                    context,
                    value: "$totalAccounts",
                    label: "Accounts",
                    color: Colors.lightBlueAccent,
                    page: const AccountsPage(),
                  ),
                  _divider(),
                  _buildStatTile(
                    context,
                    value: "$totalCards",
                    label: "Cards",
                    color: Colors.orangeAccent,
                    page: const CardsPage(),
                  ),
                ],
              ),
            ],
          ),

          // Notification Bell
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: const Icon(
                Icons.notifications,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList(BuildContext context) {
    return _glassContainer(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Scrollbar(
        thumbVisibility: true,
        thickness: 5,
        radius: const Radius.circular(8),
        interactive: true,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          itemCount: _menuItems.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, index) {
            final item = _menuItems[index];
            return _glassMenuItemTinted(
              context,
              item['icon'] as IconData,
              item['title'] as String,
              item['subtitle'] as String,
              item['page'] as Widget,
              onReturn: _loadCurrentAccount,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _handleLogout(context),
        icon: const Icon(Icons.logout, size: 20),
        label: const Text(
          'LOG OUT',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          backgroundColor: Colors.redAccent.withOpacity(0.9),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  // ---------------------------- HELPERS ----------------------------

  static Widget _glassContainer({
    required Widget child,
    required BorderRadius borderRadius,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: borderRadius,
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.4,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  static Widget _glassMenuItemTinted(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget page, {
    VoidCallback? onReturn,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.2,
            ),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            title: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.white54,
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => page),
              );
              if (onReturn != null) onReturn();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required String value,
    required String label,
    required Color color,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        _loadCurrentAccount();
      },
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  static Widget _divider() {
    return Container(height: 32, width: 1, color: Colors.white24);
  }

  // ---------------------------- LOGOUT ----------------------------

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Logout Confirmation',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to logout from your account?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performLogout(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _performLogout(BuildContext context) {
    if (widget.onLogout != null) widget.onLogout!();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }
}

// ---------------------------- MENU DATA ----------------------------

final List<Map<String, Object>> _menuItems = [
  {
    'icon': Icons.pin,
    'title': "Change PIN",
    'subtitle': "Update your security PIN",
    'page': const ChangePinPage(),
  },
  {
    'icon': Icons.account_balance,
    'title': "Linked Accounts",
    'subtitle': "Manage linked accounts",
    'page': const LinkedAccountsPage(),
  },
  {
    'icon': Icons.settings,
    'title': "Settings",
    'subtitle': "Account preferences",
    'page': const SettingsPage(),
  },
];
