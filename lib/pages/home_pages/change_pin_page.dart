import 'dart:ui';
import 'package:first_app/pages/account_manager.dart';
import 'package:flutter/material.dart';

// ---------------------------- MAIN PAGE ----------------------------
class ChangePinPage extends StatefulWidget {
  const ChangePinPage({super.key});

  @override
  State<ChangePinPage> createState() => _ChangePinPageState();
}

class _ChangePinPageState extends State<ChangePinPage> {
  final existingPinController = TextEditingController();
  final newPinController = TextEditingController();
  final confirmPinController = TextEditingController();

  bool _obscureExisting = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    existingPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _updatePin() async {
    final currentAccount = await AccountManager.getCurrentAccount();
    final storedPin = await AccountManager.getUserPin(currentAccount.id);

    final currentPin = existingPinController.text.trim();
    final newPin = newPinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (currentPin != storedPin) {
      _showMessage("Incorrect current PIN.");
      return;
    }

    if (newPin.isEmpty || confirmPin.isEmpty) {
      _showMessage("Please fill in all fields.");
      return;
    }

    if (newPin.length != 6) {
      _showMessage("PIN must be exactly 6 digits.");
      return;
    }

    if (newPin != confirmPin) {
      _showMessage("New PINs do not match.");
      return;
    }

    final confirmed = await _showConfirmDialog();
    if (!confirmed) return;

    await AccountManager.saveUserPin(currentAccount.id, newPin);
    _showMessage("PIN updated successfully!");

    existingPinController.clear();
    newPinController.clear();
    confirmPinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Change PIN',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                offset: Offset(0, 1.5),
                blurRadius: 4,
                color: Colors.black54,
              ),
            ],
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _glassContainer(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ---------------------------- HEADER ----------------------------
                      Center(
                        child: Column(
                          children: const [
                            Icon(
                              Icons.lock_outline,
                              color: Colors.white70,
                              size: 48,
                            ),
                            SizedBox(height: 10),
                            _HeaderText("Update your ATM PIN securely"),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // ---------------------------- EXISTING PIN ----------------------------
                      _label("Existing PIN"),
                      _pinField(
                        controller: existingPinController,
                        hint: "Enter current PIN",
                        icon: Icons.lock,
                        obscure: _obscureExisting,
                        toggleObscure: () {
                          setState(() => _obscureExisting = !_obscureExisting);
                        },
                      ),
                      const SizedBox(height: 25),

                      // ---------------------------- NEW PIN ----------------------------
                      _label("New PIN"),
                      _pinField(
                        controller: newPinController,
                        hint: "Enter new PIN (6 digits)",
                        icon: Icons.fiber_new_rounded,
                        obscure: _obscureNew,
                        toggleObscure: () {
                          setState(() => _obscureNew = !_obscureNew);
                        },
                      ),
                      const SizedBox(height: 25),

                      // ---------------------------- CONFIRM PIN ----------------------------
                      _label("Confirm New PIN"),
                      _pinField(
                        controller: confirmPinController,
                        hint: "Re-enter new PIN",
                        icon: Icons.check_circle_outline,
                        obscure: _obscureConfirm,
                        toggleObscure: () {
                          setState(() => _obscureConfirm = !_obscureConfirm);
                        },
                      ),
                      const SizedBox(height: 35),

                      // ---------------------------- BUTTON ----------------------------
                      _glassRowButton(
                        label: "UPDATE PIN",
                        onPressed: _updatePin,
                      ),
                      const SizedBox(height: 20),

                      // ---------------------------- SECURITY NOTE ----------------------------
                      _securityNote(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains("successfully")
            ? Colors.green.withOpacity(0.8)
            : Colors.red.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<bool> _showConfirmDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Confirm PIN Update"),
            content: const Text("Are you sure you want to update your PIN?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0DBF6F),
                ),
                child: const Text("Confirm"),
              ),
            ],
          ),
        ) ??
        false;
  }
}

// ---------------------------- WIDGETS ----------------------------
class _HeaderText extends StatelessWidget {
  final String text;
  const _HeaderText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        shadows: [
          Shadow(offset: Offset(0, 1), blurRadius: 3, color: Colors.black45),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

Widget _label(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

Widget _pinField({
  required TextEditingController controller,
  required String hint,
  required IconData icon,
  required bool obscure,
  required VoidCallback toggleObscure,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: TextInputType.number,
    maxLength: 6,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white54),
      suffixIcon: IconButton(
        icon: Icon(
          obscure ? Icons.visibility_off : Icons.visibility,
          color: Colors.white54,
        ),
        onPressed: toggleObscure,
      ),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      counterText: "",
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0DBF6F), width: 1.5),
      ),
    ),
  );
}

Widget _glassRowButton({
  required String label,
  required VoidCallback onPressed,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0DBF6F).withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _securityNote() {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.amber.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: Colors.amber.shade300, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "Keep your PIN secure and never share it with anyone.",
            style: TextStyle(color: Colors.amber.shade200, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

Widget _glassContainer({required Widget child}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: child,
      ),
    ),
  );
}
