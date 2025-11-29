import 'dart:ui';
import 'package:flutter/material.dart';

// ---------------------------- LINKED ACCOUNTS PAGE ----------------------------

class LinkedAccountsPage extends StatelessWidget {
  const LinkedAccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ---------------------------- DATA ----------------------------
    final accounts = [
      {"name": "PayPal", "icon": Icons.account_balance_wallet, "linked": true},
      {"name": "GCash", "icon": Icons.phone_iphone, "linked": true},
      {"name": "BPI", "icon": Icons.account_balance, "linked": false},
      {"name": "BDO", "icon": Icons.account_balance, "linked": false},
      {"name": "UnionBank", "icon": Icons.account_balance, "linked": false},
    ];

    // ---------------------------- UI ----------------------------
    return Scaffold(
      extendBodyBehindAppBar: true,

      /// APP BAR
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Linked Accounts",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      /// BODY
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// BACKGROUND
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// FOREGROUND
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.12),
                          Colors.white.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),

                    /// ACCOUNTS LIST
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: accounts.length,
                      separatorBuilder: (_, __) => Divider(
                        color: Colors.white.withOpacity(0.12),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final acc = accounts[index];
                        return _accountTile(
                          icon: acc["icon"] as IconData,
                          name: acc["name"] as String,
                          linked: acc["linked"] as bool,
                          onTap: () {
                            // Handle linking or managing account
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- ACCOUNT TILE WIDGET ----------------------------
  Widget _accountTile({
    required IconData icon,
    required String name,
    required bool linked,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      splashColor: Colors.white.withOpacity(0.05),
      highlightColor: Colors.white.withOpacity(0.03),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            /// ICON
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),

            /// NAME
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            /// STATUS BADGE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: linked
                    ? Colors.green.withOpacity(0.15)
                    : Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: linked ? Colors.greenAccent : Colors.orangeAccent,
                  width: 1,
                ),
              ),
              child: Text(
                linked ? "Linked" : "Not Linked",
                style: TextStyle(
                  color: linked ? Colors.greenAccent : Colors.orangeAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),

            /// ARROW
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
