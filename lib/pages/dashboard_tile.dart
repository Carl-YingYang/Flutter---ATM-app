import 'package:flutter/material.dart';

// ---------------------------- DASHBOARD TILE ----------------------------

class DashboardTile extends StatelessWidget {
  final String title;
  final Widget leading;
  final VoidCallback onTap;

  const DashboardTile({
    super.key,
    required this.title,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        // ---------------------------- STYLE ----------------------------
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 46, 150, 140),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),

        // ---------------------------- CONTENT ----------------------------
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
