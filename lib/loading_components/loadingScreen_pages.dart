import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Ilagay dito yung variable declaration
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'lib/assets/loading.json',
              width: size.width * 0.7, // 70% ng screen width
              height: size.height * 0.25, // 25% ng screen height
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            const Text(
              'Welcome sir Jesse...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
