import 'dart:ui';
import 'package:flutter/material.dart';

// ---------------------------- MAIN PAGE ----------------------------

class BlankPage extends StatelessWidget {
  const BlankPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// BACKGROUND
          Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),

          /// OVERLAY
          Container(color: Colors.black.withOpacity(0.45)),

          /// FOREGROUND CONTENT
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  /// PAGE TITLE
                  const Text(
                    "Currency Exchange",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 28),

                  /// FIAT CURRENCIES
                  _buildSectionTitle("Fiat Currencies"),
                  const SizedBox(height: 12),
                  _buildTableHeader(),
                  const Divider(
                    color: Colors.white24,
                    thickness: 1.2,
                    height: 28,
                  ),
                  _buildExchangeList([
                    {"currency": "USD", "rate": "₱56.20", "change": "+0.25%"},
                    {"currency": "EUR", "rate": "₱61.45", "change": "-0.10%"},
                    {"currency": "JPY", "rate": "₱0.38", "change": "+0.05%"},
                  ]),

                  const SizedBox(height: 40),

                  /// ONLINE CURRENCIES
                  _buildSectionTitle("Online Currencies"),
                  const SizedBox(height: 12),
                  _buildTableHeader(),
                  const Divider(
                    color: Colors.white24,
                    thickness: 1.2,
                    height: 28,
                  ),
                  _buildExchangeList([
                    {
                      "currency": "BTC",
                      "rate": "₱3,250,000",
                      "change": "-1.2%",
                    },
                    {"currency": "ETH", "rate": "₱190,000", "change": "+2.8%"},
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------- WIDGETS ----------------------------

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Row(
      children: const [
        Expanded(child: _HeaderText("Currency")),
        Expanded(child: _HeaderText("Rate")),
        Expanded(child: _HeaderText("Change")),
        Expanded(child: _HeaderText("Action")),
      ],
    );
  }

  Widget _buildExchangeList(List<Map<String, String>> data) {
    return Column(
      children: data.map((item) {
        final isPositive = item["change"]!.contains("+");
        final changeColor = isPositive ? Colors.greenAccent : Colors.redAccent;

        return Column(
          children: [
            _GlassRow(
              currency: item["currency"]!,
              rate: item["rate"]!,
              change: item["change"]!,
              changeColor: changeColor,
            ),
            const Divider(color: Colors.white12, thickness: 1, height: 22),
          ],
        );
      }).toList(),
    );
  }
}

// ---------------------------- HELPERS ----------------------------

class _HeaderText extends StatelessWidget {
  final String text;
  const _HeaderText(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }
}

// ---------------------------- GLASS ROW ----------------------------

class _GlassRow extends StatelessWidget {
  final String currency;
  final String rate;
  final String change;
  final Color changeColor;

  const _GlassRow({
    required this.currency,
    required this.rate,
    required this.change,
    required this.changeColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.07),
                Colors.white.withOpacity(0.03),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    currency,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    rate,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    change,
                    style: TextStyle(
                      color: changeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurpleAccent,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Trade",
                      style: TextStyle(fontSize: 12, color: Colors.white),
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
}
