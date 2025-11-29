import 'dart:convert';
import 'package:first_app/models/users_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------- ACCOUNT MANAGER ----------------------------
class AccountManager {
  static const String _currentAccountKey = 'current_account_id';
  static const String _accountsKey = 'user_accounts';

  // ---------------------------- DEFAULT ACCOUNTS ----------------------------
  static final List<UserAccount> _defaultAccounts = [
    UserAccount(
      id: 'carl',
      name: 'Carl Micky Nieva',
      accountNumber: '1234 5678 9012',
      profilePicPath: 'lib/images/carl.jpeg',
      initialBalance: 15750.50,
    ),
    UserAccount(
      id: 'ace',
      name: 'Ace Casera',
      accountNumber: '2345 6789 0123',
      profilePicPath: 'lib/images/ace.jpeg',
      initialBalance: 22100.75,
    ),
    UserAccount(
      id: 'mike',
      name: 'Mike Andrew Mangaliman',
      accountNumber: '3456 7890 1234',
      profilePicPath: 'lib/images/mike.jpeg',
      initialBalance: 8900.25,
    ),
  ];

  // ---------------------------- LOGIN CREDENTIALS ----------------------------
  static final Map<String, String> _loginCredentials = {
    'admin1': 'carl',
    'admin2': 'ace',
    'admin3': 'mike',
  };

  // ---------------------------- LOGIN ----------------------------
  static Future<bool> loginUser(String username, String password) async {
    if (!_loginCredentials.containsKey(username)) return false;

    final accountId = _loginCredentials[username]!;

    // Initialize if not yet done
    await initializeAccounts();

    final prefs = await SharedPreferences.getInstance();
    final storedPin = prefs.getString('${accountId}_pin') ?? '123456';

    if (password == storedPin) {
      await switchAccount(accountId);
      return true;
    }
    return false;
  }

  static String? getAccountIdFromUsername(String username) {
    return _loginCredentials[username];
  }

  // ---------------------------- INITIALIZATION ----------------------------
  static Future<void> initializeAccounts() async {
    final prefs = await SharedPreferences.getInstance();

    //prefs.clear(); // clears all saved data (reset)

    if (!prefs.containsKey(_accountsKey)) {
      final accountsJson = _defaultAccounts
          .map((a) => jsonEncode(a.toJson()))
          .toList();

      await prefs.setStringList(_accountsKey, accountsJson);
      await prefs.setString(_currentAccountKey, 'carl'); // default account

      for (var account in _defaultAccounts) {
        await prefs.setDouble('${account.id}_balance', account.initialBalance);
        await prefs.setStringList('${account.id}_transaction_history', []);
        await prefs.setString('${account.id}_pin', '123456'); // default pin
      }
    }
  }

  // ---------------------------- ACCOUNT MANAGEMENT ----------------------------
  static Future<List<UserAccount>> getAllAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final accountsJson = prefs.getStringList(_accountsKey) ?? [];

    if (accountsJson.isEmpty) {
      await initializeAccounts();
      return _defaultAccounts;
    }

    return accountsJson
        .map((str) => UserAccount.fromJson(jsonDecode(str)))
        .toList();
  }

  static Future<UserAccount> getCurrentAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString(_currentAccountKey) ?? 'carl';

    final accounts = await getAllAccounts();
    return accounts.firstWhere(
      (a) => a.id == currentId,
      orElse: () => accounts.first,
    );
  }

  static Future<void> switchAccount(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentAccountKey, accountId);
  }

  // ---------------------------- BALANCE ----------------------------
  static Future<double> getBalance(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('${accountId}_balance') ?? 0.0;
  }

  static Future<void> saveBalance(String accountId, double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('${accountId}_balance', balance);
  }

  // ---------------------------- TRANSACTIONS ----------------------------
  static Future<List<String>> getTransactionHistory(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('${accountId}_transaction_history') ?? [];
  }

  static Future<void> saveTransaction(
    String accountId,
    String transactionJson,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getTransactionHistory(accountId);

    history.insert(0, transactionJson);
    await prefs.setStringList('${accountId}_transaction_history', history);
  }

  // ---------------------------- PIN MANAGEMENT ----------------------------
  static Future<String> getUserPin(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('${accountId}_pin') ?? '123456';
  }

  static Future<void> saveUserPin(String accountId, String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${accountId}_pin', pin);
  }

  // ---------------------------- LOGOUT ----------------------------
  static Future<void> logout() async {
    await SharedPreferences.getInstance();
    // Optionally: clear current account
    // await prefs.remove(_currentAccountKey);
  }
}
