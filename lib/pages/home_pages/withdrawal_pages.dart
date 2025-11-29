import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// PAGES
import 'package:first_app/pages/buttom_pages/home_main_page.dart';

// ---------------------------- WITHDRAWAL PAGE ----------------------------

class WithdrawalPages extends StatefulWidget {
  const WithdrawalPages({super.key});

  @override
  State<WithdrawalPages> createState() => _WithdrawalPagesState();
}

class _WithdrawalPagesState extends State<WithdrawalPages> {
  final TextEditingController amountController = TextEditingController();

  double balance = 0.0;
  UserAccount? currentAccount;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  // ---------------------------- LOADERS ----------------------------
  Future<void> _loadBalance() async {
    final account = await AccountManager.getCurrentAccount();
    final accountBalance = await AccountManager.getBalance(account.id);

    setState(() {
      currentAccount = account;
      balance = accountBalance;
    });
  }

  Future<void> _saveBalance() async {
    if (currentAccount != null) {
      await AccountManager.saveBalance(currentAccount!.id, balance);
    }
  }

  // ---------------------------- HANDLERS ----------------------------
  void _handleWithdraw() {
    final input = amountController.text.trim();
    if (input.isEmpty) {
      _showMessage("Please enter an amount.");
      return;
    }

    final amount = double.tryParse(input);
    if (amount == null) {
      _showMessage("Invalid amount.");
      return;
    }

    // 🔹 Withdrawal Rules
    if (amount < 500) {
      _showMessage("The minimum withdrawal amount is ₱500.");
      return;
    }
    if (amount % 100 != 0) {
      _showMessage("The amount must be divisible by 100.");
      return;
    }
    if (amount > balance) {
      _showMessage("Insufficient funds.");
      return;
    }

    // Valid → Deduct balance
    setState(() {
      balance -= amount;
      amountController.clear();
    });

    _saveBalance();

    final formattedBalance = NumberFormat("#,##0.00", "en_US").format(balance);
    _showMessage("Withdrawal successful! New balance: ₱$formattedBalance");

    // Save transaction
    _saveTransaction("Withdrawal", amount);
  }

  Future<void> _saveTransaction(String type, double amount) async {
    if (currentAccount == null) return;

    final transaction = TransactionItem(
      type: type,
      amount: amount,
      date: DateTime.now(),
    );

    await AccountManager.saveTransaction(
      currentAccount!.id,
      jsonEncode(transaction.toJson()),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    final formattedBalance = NumberFormat("#,##0.00", "en_US").format(balance);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text(
          'Withdraw Cash',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// BALANCE CARD
            _glassCard(
              child: Column(
                children: [
                  const Text(
                    "Your Balance",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₱$formattedBalance",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            /// QUICK WITHDRAW
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Quick Withdraw",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _quickAmountButton("₱500"),
                _quickAmountButton("₱1,000"),
                _quickAmountButton("₱5,000"),
              ],
            ),

            const SizedBox(height: 36),

            /// ENTER AMOUNT
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Enter Amount",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _glassTextField(
              controller: amountController,
              hint: "₱0.00",
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 40),

            /// CONFIRM BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: Colors.redAccent.withOpacity(0.4),
                ),
                onPressed: _handleWithdraw,
                child: const Text(
                  "Confirm Withdrawal",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------
  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _glassTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _quickAmountButton(String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          final value = label.replaceAll("₱", "").replaceAll(",", "");
          amountController.text = value;
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
