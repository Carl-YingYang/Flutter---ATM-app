import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// PAGES
import 'package:first_app/pages/home_pages/check_balance.dart';
import 'package:first_app/pages/home_pages/deposit_page.dart';
import 'package:first_app/pages/home_pages/withdrawal_pages.dart';
import 'package:first_app/pages/home_pages/history_page.dart';
import 'package:first_app/pages/send_request/send_page.dart';
import 'package:first_app/pages/send_request/request_page.dart';
import 'package:first_app/pages/support/personal_AI.dart';

// ---------------------------- MAIN PAGE ----------------------------

class HomeMainPage extends StatefulWidget {
  final VoidCallback? onLogout;

  const HomeMainPage({super.key, this.onLogout});

  @override
  State<HomeMainPage> createState() => _HomeMainPageState();
}

class _HomeMainPageState extends State<HomeMainPage> {
  UserAccount? currentAccount;
  double balance = 0.0;

  @override
  void initState() {
    super.initState();
    _loadCurrentAccount();
  }

  // ---------------------------- LOADERS ----------------------------
  Future<void> _loadCurrentAccount() async {
    final account = await AccountManager.getCurrentAccount();
    final accountBalance = await AccountManager.getBalance(account.id);

    setState(() {
      currentAccount = account;
      balance = accountBalance;
    });
  }

  Future<double> _getBalance() async {
    if (currentAccount == null) return 0.0;
    return await AccountManager.getBalance(currentAccount!.id);
  }

  Future<List<TransactionItem>> _getRecentTransactions() async {
    if (currentAccount == null) return [];

    final history = await AccountManager.getTransactionHistory(
      currentAccount!.id,
    );
    return history
        .map((e) => TransactionItem.fromJson(jsonDecode(e)))
        .take(2)
        .toList();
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),

                  /// BALANCE CARD
                  _buildBalanceCard(context),

                  const SizedBox(height: 15),

                  /// SEND & REQUEST BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildGlassButton(
                        context,
                        title: 'Send',
                        page: const SendPage(),
                        width: 138,
                        height: 40,
                      ),
                      const SizedBox(width: 35),
                      _buildGlassButton(
                        context,
                        title: 'Request',
                        page: const RequestPage(),
                        width: 138,
                        height: 40,
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  /// WITHDRAW & DEPOSIT TILES
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 40,
                      mainAxisSpacing: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      childAspectRatio: 1,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildGlassTile(
                          context,
                          title: 'Withdraw',
                          asset: 'lib/assets/checkBalance.json',
                          page: const WithdrawalPages(),
                        ),
                        _buildGlassTile(
                          context,
                          title: 'Deposit',
                          asset: 'lib/assets/Withdraw.json',
                          page: const DepositPage(),
                        ),
                      ],
                    ),
                  ),

                  /// DIVIDER
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildDivider(),
                  ),

                  const SizedBox(height: 5),

                  /// RECENT ACTIVITY
                  _buildRecentActivity(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  Widget _buildBalanceCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CheckBalancePage()),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 250,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.25),
                  Colors.purple.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.purple.withOpacity(0.3),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                /// LEFT CONTENT
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileSection(),
                    const SizedBox(height: 14),
                    _buildDivider(),
                    const SizedBox(height: 14),
                    _buildBalanceDisplay(),
                  ],
                ),

                /// AI BUTTON
                Positioned(bottom: 0, right: 0, child: _buildAIButton(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Avatar
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 38,
            backgroundImage: AssetImage(currentAccount!.profilePicPath),
          ),
        ),
        const SizedBox(width: 15),

        // Account Info
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentAccount!.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Account No: ${currentAccount!.accountNumber}",
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceDisplay() {
    return FutureBuilder<double>(
      future: _getBalance(),
      builder: (context, snapshot) {
        final bal = snapshot.data ?? 0.0;
        final formatted = NumberFormat("#,##0.00", "en_US").format(bal);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "Your current balance",
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Text(
              "₱$formatted",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildAIButton(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PersonalAIPage()),
          ),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color.fromARGB(255, 46, 150, 140),
              boxShadow: [
                BoxShadow(
                  color: Colors.tealAccent.withOpacity(0.5),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Lottie.asset(
              'lib/assets/Fluid_Loading.json',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "AI Chat\nSupport",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Recent Activity",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 5),

        // Activity Box
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: FutureBuilder<List<TransactionItem>>(
            future: _getRecentTransactions(),
            builder: (context, snapshot) {
              final items = snapshot.data ?? [];

              if (items.isEmpty) {
                return const Text(
                  "No recent activity.",
                  style: TextStyle(color: Colors.white54),
                );
              }

              return Column(
                children: List.generate(items.length, (index) {
                  final tx = items[index];
                  final amount = NumberFormat(
                    "#,##0.00",
                    "en_US",
                  ).format(tx.amount);
                  final date = DateFormat("MMM dd").format(tx.date);
                  final label = tx.type == "Sent"
                      ? "Sent ₱$amount"
                      : "${tx.type} ₱$amount";

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < items.length - 1 ? 6 : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          date,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // View All Button
        Align(
          alignment: Alignment.centerRight,
          child: _buildViewAllButton(context),
        ),
      ],
    );
  }

  Widget _buildViewAllButton(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryPage()),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.25),
                  Colors.purple.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.purple.withOpacity(0.3),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              "View All",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1.2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.0),
            Colors.white.withOpacity(0.4),
            Colors.white.withOpacity(0.0),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }

  // ---------------------------- HELPERS ----------------------------

  Widget _buildGlassTile(
    BuildContext context, {
    required String title,
    required String asset,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        _loadCurrentAccount();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: _glassDecoration(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Lottie.asset(asset, width: 80, repeat: true, animate: true),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 4,
                        color: Colors.black45,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassButton(
    BuildContext context, {
    required String title,
    required Widget page,
    double width = 120,
    double height = 70,
  }) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        _loadCurrentAccount();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            width: width,
            height: height,
            alignment: Alignment.center,
            decoration: _glassDecoration(borderRadius: 14),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                shadows: [
                  Shadow(
                    blurRadius: 4,
                    color: Colors.black45,
                    offset: Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _glassDecoration({double borderRadius = 18}) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.white.withOpacity(0.20),
          Colors.white.withOpacity(0.05),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

// ---------------------------- TRANSACTION ITEM ----------------------------

class TransactionItem {
  final String type;
  final double amount;
  final DateTime date;

  TransactionItem({
    required this.type,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'amount': amount,
    'date': date.toIso8601String(),
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      type: json['type'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
    );
  }
}
