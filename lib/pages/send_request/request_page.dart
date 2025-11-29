// ignore_for_file: unused_import
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// PAGES
import 'package:first_app/pages/buttom_pages/home_main_page.dart';

// ---------------------------- MAIN PAGE ----------------------------

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final accountController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  UserAccount? currentAccount;
  final List<Map<String, String>> _recentRequests = [];

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  // ---------------------------- LOADERS ----------------------------

  Future<void> _loadAccount() async {
    final account = await AccountManager.getCurrentAccount();
    setState(() {
      currentAccount = account;
    });
  }

  Future<void> _saveTransaction(
    String type,
    String recipient,
    double amount,
    String note,
  ) async {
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

  // ---------------------------- HANDLERS ----------------------------

  void _handleRequest() {
    final account = accountController.text.trim();
    final amount = amountController.text.trim();
    final note = noteController.text.trim();

    if (account.isEmpty || amount.isEmpty) {
      _showMessage("Please fill in all required fields.", isError: true);
      return;
    }

    final amountValue = double.tryParse(amount);
    if (amountValue == null || amountValue <= 0) {
      _showMessage("Enter a valid amount.", isError: true);
      return;
    }

    _showConfirmationDialog(account, amountValue, note);
  }

  void _showMessage(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ---------------------------- DIALOG ----------------------------

  void _showConfirmationDialog(String account, double amount, String note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Confirm Request",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Send request details:",
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _dialogRow(
              "Amount:",
              "₱${NumberFormat("#,##0.00", "en_US").format(amount)}",
            ),
            const SizedBox(height: 6),
            _dialogRow("To Account:", account),
            const SizedBox(height: 6),
            _dialogRow("Note:", note.isEmpty ? "None" : note),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent[700],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);

              setState(() {
                _recentRequests.insert(0, {
                  "account": account,
                  "amount":
                      "₱${NumberFormat("#,##0.00", "en_US").format(amount)}",
                  "note": note,
                });
                if (_recentRequests.length > 5) {
                  _recentRequests.removeRange(5, _recentRequests.length);
                }
              });

              await _saveTransaction("Request", account, amount, note);

              accountController.clear();
              amountController.clear();
              noteController.clear();

              _showMessage(
                "Request for ₱${NumberFormat("#,##0.00", "en_US").format(amount)} sent successfully!",
                isError: false,
              );
            },
            child: const Text(
              "Confirm",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------- UI ----------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text(
          "Request Money",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Quick Options
            _glassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _quickOption(
                    icon: Icons.contacts,
                    label: "From Contacts",
                    color: Colors.tealAccent,
                    onTap: () {
                      _showMessage(
                        "Contacts feature coming soon!",
                        isError: false,
                      );
                    },
                  ),
                  _quickOption(
                    icon: Icons.group_add,
                    label: "Split Bill",
                    color: Colors.orangeAccent,
                    onTap: () {
                      _showMessage(
                        "Split bill feature coming soon!",
                        isError: false,
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// Recent Requests Section
            if (_recentRequests.isNotEmpty) ...[
              const Text(
                "Recent Requests",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _recentRequests.length,
                  itemBuilder: (context, index) {
                    return _recentRequestCard(_recentRequests[index]);
                  },
                ),
              ),
              const SizedBox(height: 28),
            ],

            /// Form Fields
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
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            const Text(
              "Amount to Request",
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
            ),

            const SizedBox(height: 16),

            const Text(
              "Note (optional)",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            _glassTextField(
              controller: noteController,
              hint: "Enter note (e.g., 'For lunch', 'Split bill')",
              maxLines: 2,
            ),

            const SizedBox(height: 28),

            /// Request Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 6,
                  shadowColor: Colors.tealAccent.withOpacity(0.6),
                ),
                onPressed: _handleRequest,
                child: const Text(
                  "Send Request",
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

  // ---------------------------- UI HELPERS ----------------------------

  Widget _recentRequestCard(Map<String, String> req) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () {
          setState(() {
            accountController.text = req["account"] ?? "";
            amountController.text = (req["amount"] ?? "")
                .replaceAll("₱", "")
                .replaceAll(",", "");
            noteController.text = req["note"] ?? "";
          });
          _showMessage("Form filled with recent request data", isError: false);
        },
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                req["account"] ?? "",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                req["amount"] ?? "",
                style: const TextStyle(
                  color: Colors.tealAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                req["note"]?.isEmpty ?? true ? "No note" : req["note"]!,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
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
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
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
}

// ---------------------------- DATA MODEL ----------------------------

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
