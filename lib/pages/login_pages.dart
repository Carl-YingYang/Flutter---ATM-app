import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

// ---------------------------- HELPERS & MANAGERS ----------------------------
import 'package:first_app/loading_components/navigation_helper.dart';
import 'package:first_app/pages/dashboard_pages.dart';
import 'package:first_app/pages/account_manager.dart';

// ---------------------------- LOGIN PAGE ----------------------------

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  // ---------------------------- CONTROLLERS ----------------------------
  final usernmController = TextEditingController();
  final passwordController = TextEditingController();

  // ---------------------------- FUNCTIONS ----------------------------
  Future<void> logInUser(
    BuildContext context,
    String username,
    String password,
  ) async {
    if (username.isEmpty || password.isEmpty) {
      showCustomDialog(
        context,
        title: 'Missing Fields',
        message: 'Please fill in both username and password.',
        lottiePath: 'lib/assets/AnimaBot.json',
        titleColor: Colors.orange,
      );
      return;
    }

    final loginSuccess = await AccountManager.loginUser(username, password);

    if (loginSuccess) {
      final currentAccount = await AccountManager.getCurrentAccount();

      showCustomDialog(
        context,
        title: 'Welcome ${currentAccount.name}!',
        message: 'Login successful. Redirecting to dashboard...',
        lottiePath: 'lib/assets/AnimaBot.json',
        titleColor: Colors.green,
        autoClose: true,
      );

      Future.delayed(const Duration(seconds: 3), () {
        Navigator.of(context).pop();
        showLoadingThenNavigate(context, const DashboardPage());
      });
    } else {
      showCustomDialog(
        context,
        title: 'Login Failed',
        message: 'Invalid username or password. Please try again.',
        lottiePath: 'lib/assets/AnimaBot.json',
        titleColor: Colors.red,
      );
    }
  }

  // ---------------------------- UI ----------------------------
  @override
  Widget build(BuildContext context) {
    final double bgHeight = MediaQuery.of(context).size.height * 0.78;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          /// BACKGROUND IMAGE
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              child: Image.asset(
                'lib/images/bg_atm.jpg',
                fit: BoxFit.cover,
                height: bgHeight,
                width: double.infinity,
              ),
            ),
          ),

          /// BLUR OVERLAY
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: Container(
                  height: bgHeight,
                  color: Colors.black.withOpacity(0.2),
                ),
              ),
            ),
          ),

          /// TITLE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PayPoint',
                      style: TextStyle(
                        fontSize: 70,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: Colors.white.withOpacity(0.98),
                        height: 1.1,
                        shadows: [
                          Shadow(
                            blurRadius: 6,
                            color: Colors.black45,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'ATM',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            blurRadius: 6,
                            color: Colors.black45,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          /// LOTTIE LOADER
          Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 145,
                child: Transform.scale(
                  scale: 1.8,
                  child: Lottie.asset(
                    'lib/assets/loader_cat.json',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),

          /// LOGIN CARD
          Positioned(
            bottom: 131,
            left: 30,
            right: 30,
            child: _buildLoginCard(context),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------
  Widget _buildLoginCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// TITLE
              Text(
                'Please fill\nYour Information',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.95),
                  height: 1.2,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black45,
                      offset: Offset(1, 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Divider(
                thickness: 1.2,
                color: Colors.white.withOpacity(0.3),
                height: 20,
              ),
              const SizedBox(height: 15),

              /// USERNAME FIELD
              CustomTextField(
                controller: usernmController,
                hintText: 'Username',
                icon: Icons.person,
              ),
              const SizedBox(height: 12),

              /// PASSWORD FIELD
              CustomTextField(
                controller: passwordController,
                hintText: 'Password',
                icon: Icons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 16),

              /// LOGIN BUTTON
              ElevatedButton(
                onPressed: () => logInUser(
                  context,
                  usernmController.text,
                  passwordController.text,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.15),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Log In',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 9),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------- CUSTOM TEXT FIELD ----------------------------
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;

  const CustomTextField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.8)),
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ---------------------------- DIALOG ----------------------------
void showCustomDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String lottiePath,
  required Color titleColor,
  bool autoClose = false,
}) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              lottiePath,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            if (!autoClose)
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Okay'),
              ),
          ],
        ),
      ),
    ),
  );
}
