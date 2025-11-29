import 'dart:ui';
import 'package:flutter/material.dart';

// ---------------------------- CARDS PAGE ----------------------------

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // ---------------------------- APP BAR ----------------------------
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "My Cards",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // ---------------------------- BODY ----------------------------
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// BACKGROUND
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// FOREGROUND
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---------------------------- HEADER ----------------------------
                        const Text(
                          "Cards Overview",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ---------------------------- CARD LIST ----------------------------
                        Expanded(
                          child: ListView(
                            children: [
                              _cardGroup(
                                imagePath: "lib/images/visa_card.png",
                                name: "Visa Platinum",
                                number: "**** 4392",
                              ),
                              _cardGroup(
                                imagePath: "lib/images/gold_card.png",
                                name: "Mastercard Gold",
                                number: "**** 1123",
                              ),
                              _cardGroup(
                                imagePath: "lib/images/debit_card.png",
                                name: "Debit Card",
                                number: "**** 9876",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- CARD GROUP WIDGET ----------------------------
  Widget _cardGroup({
    required String imagePath,
    required String name,
    required String number,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// CARD IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 12),

          /// CARD NAME
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          /// ACCOUNT NUMBER
          Text(
            number,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
