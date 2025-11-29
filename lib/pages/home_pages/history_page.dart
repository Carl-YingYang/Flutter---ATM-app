import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// MODELS & MANAGERS
import 'package:first_app/models/users_account.dart';
import 'package:first_app/pages/account_manager.dart';

// ---------------------------- HISTORY PAGE ----------------------------

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<TransactionItem> transactions = [];
  UserAccount? currentAccount;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  // ---------------------------- LOADERS ----------------------------
  Future<void> _loadTransactions() async {
    final account = await AccountManager.getCurrentAccount();
    final history = await AccountManager.getTransactionHistory(account.id);

    setState(() {
      currentAccount = account;
      transactions = history
          .map((e) => TransactionItem.fromJson(jsonDecode(e)))
          .toList();
    });
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text(
          'Transaction History',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text(
                "No transaction history yet.",
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: transactions.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: Colors.white24, height: 16),
              itemBuilder: (context, index) {
                final tx = transactions[index];
                final formattedAmount = NumberFormat(
                  "#,##0.00",
                  "en_US",
                ).format(tx.amount);
                final formattedDate = DateFormat("dd MMM yyyy").format(tx.date);

                return _buildTransactionTile(
                  tx,
                  formattedAmount,
                  formattedDate,
                );
              },
            ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------
  Widget _buildTransactionTile(
    TransactionItem tx,
    String formattedAmount,
    String formattedDate,
  ) {
    return ListTile(
      leading: Icon(
        tx.type == "Deposit" ? Icons.arrow_downward : Icons.arrow_upward,
        color: tx.type == "Deposit" ? Colors.greenAccent : Colors.redAccent,
      ),
      title: Text(
        tx.type,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        formattedDate,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      trailing: Text(
        "₱$formattedAmount",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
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
