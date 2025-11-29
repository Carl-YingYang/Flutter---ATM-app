import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// PAGES
import 'package:first_app/pages/buttom_pages/home_main_page.dart';

// ---------------------------- SEND PAGE ----------------------------

class SendPage extends StatefulWidget {
  const SendPage({super.key});

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController accountController = TextEditingController();
  bool _isSending = false;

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

  // ---------------------------- ACTIONS ----------------------------
  void _sendMoney() async {
    if (!_formKey.currentState!.validate()) return;

    final input = amountController.text.trim();
    final amount = double.tryParse(input);

    if (amount == null) {
      _showMessage("Invalid amount.");
      return;
    }

    if (amount <= 0) {
      _showMessage("Amount must be greater than 0.");
      return;
    }

    if (amount > balance) {
      _showMessage(
        "Insufficient funds. Your balance is ₱${NumberFormat("#,##0.00", "en_US").format(balance)}",
      );
      return;
    }

    setState(() => _isSending = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    // Deduct amount from balance
    setState(() {
      balance -= amount;
      _isSending = false;
    });

    // Save updated balance
    await _saveBalance();

    // Save transaction to history
    await _saveTransaction("Sent", amount);

    final formattedAmount = NumberFormat("#,##0.00", "en_US").format(amount);
    final formattedBalance = NumberFormat("#,##0.00", "en_US").format(balance);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "✅ Successfully sent ₱$formattedAmount! New balance: ₱$formattedBalance",
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );

    amountController.clear();
    accountController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    final formattedBalance = NumberFormat("#,##0.00", "en_US").format(balance);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text(
          "Send Money",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Balance Display Card
              _glassCard(
                child: Center(
                  child: Column(
                    children: [
                      const Text(
                        "Available Balance",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "₱$formattedBalance",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              /// Quick Options
              _glassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _quickOption(
                      icon: Icons.person_add_alt_1,
                      label: "New Recipient",
                      color: Colors.deepPurpleAccent,
                      onTap: () => accountController.clear(),
                    ),
                    _quickOption(
                      icon: Icons.history,
                      label: "From Recents",
                      color: Colors.tealAccent,
                      onTap: () {
                        setState(() {
                          accountController.text = "1234567890";
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              /// Recent Recipients
              const Text(
                "Recent Recipients",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 75,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _recentRecipient(
                      "Alex",
                      "lib/images/profile1.jpg",
                      "1234567890",
                    ),
                    _recentRecipient(
                      "Jamie",
                      "lib/images/profile2.jpg",
                      "0987654321",
                    ),
                    _recentRecipient(
                      "Taylor",
                      "lib/images/profile3.jpg",
                      "5678901234",
                    ),
                    _recentRecipient(
                      "Chris",
                      "lib/images/profile4.jpg",
                      "3456789012",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              /// Recipient Field
              const Text(
                "Recipient Account Number",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              _glassTextField(
                controller: accountController,
                hint: "Enter account number",
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter account number" : null,
              ),
              const SizedBox(height: 16),

              /// Amount Field
              const Text(
                "Amount",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              _glassTextField(
                controller: amountController,
                hint: "Enter amount",
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Enter amount";
                  if (double.tryParse(val) == null) return "Enter valid number";
                  if (double.parse(val) <= 0) {
                    return "Amount must be greater than 0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),

              /// Send Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 8,
                    backgroundColor: Colors.deepPurpleAccent,
                    shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
                  ),
                  onPressed: _isSending ? null : _sendMoney,
                  child: _isSending
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Send Money",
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
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  /// Glass Card
  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.06),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Glass Text Field
  Widget _glassTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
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
      ),
    );
  }

  /// Quick Option
  Widget _quickOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Recent Recipient Avatar
  Widget _recentRecipient(String name, String imagePath, String accountNumber) {
    return GestureDetector(
      onTap: () {
        setState(() {
          accountController.text = accountNumber;
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            CircleAvatar(radius: 26, backgroundImage: AssetImage(imagePath)),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
