import 'package:first_app/pages/account_manager.dart';
import 'package:flutter/material.dart';
import 'package:first_app/pages/login_pages.dart';
import 'package:first_app/pages/dashboard_pages.dart'; // i-import mo yung dashboard page

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize account system
  await AccountManager.initializeAccounts();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PayPoint ATM',
      theme: ThemeData(primarySwatch: Colors.purple),

      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login': (_) => LoginPage(),
        '/dashboard': (_) => DashboardPage(),
      },
    );
  }
}
