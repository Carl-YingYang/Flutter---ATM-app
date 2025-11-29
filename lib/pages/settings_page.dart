import 'dart:ui';
import 'package:flutter/material.dart';

// ---------------------------- MAIN SETTINGS PAGE ----------------------------

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _glassAppBar("Settings", context),
      body: _glassBackground(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            const Text(
              "General",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            /// PROFILE & ACCOUNT
            _settingsTile(
              icon: Icons.person_outline,
              title: "Profile & Account",
              subtitle: "View and edit your account details",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              ),
            ),
            _divider(),

            /// APP PREFERENCES
            _settingsTile(
              icon: Icons.settings_suggest_outlined,
              title: "App Preferences",
              subtitle: "Theme, language, and more",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PreferencesPage()),
              ),
            ),
            _divider(),

            /// QR SCAN
            _settingsTile(
              icon: Icons.qr_code_scanner,
              title: "Scan",
              subtitle: "Scan QR or ATM card",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QRScanPage()),
              ),
            ),
            _divider(),

            /// ABOUT
            _settingsTile(
              icon: Icons.info_outline,
              title: "About",
              subtitle: "App version, developer info",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------- APPBAR ----------------------------

  PreferredSizeWidget _glassAppBar(String title, BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  // ---------------------------- BACKGROUND ----------------------------

  Widget _glassBackground({required Widget child}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('lib/images/bg_dash_v4.jpg', fit: BoxFit.cover),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.12),
                        Colors.white.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------- TILE ----------------------------

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      splashColor: Colors.white.withOpacity(0.05),
      highlightColor: Colors.white.withOpacity(0.03),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),

            /// TEXT CONTENT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            /// ARROW
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 4),
    color: Colors.white.withOpacity(0.12),
  );
}

// ---------------------------- PROFILE PAGE ----------------------------

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SettingsPage()._glassAppBar("Profile & Account", context),
      body: SettingsPage()._glassBackground(
        child: Column(
          children: const [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            SizedBox(height: 16),
            Text(
              "Ace Bading",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            Text(
              "acebading@gmail.com",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------- PREFERENCES PAGE ----------------------------

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  bool darkMode = false;
  bool notifications = true;
  double fontSize = 14;
  String language = "English";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SettingsPage()._glassAppBar("App Preferences", context),
      body: SettingsPage()._glassBackground(
        child: ListView(
          children: [
            /// DARK MODE
            SwitchListTile(
              value: darkMode,
              onChanged: (val) => setState(() => darkMode = val),
              title: const Text(
                "Dark Mode",
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                "Enable or disable dark mode",
                style: TextStyle(color: Colors.white70),
              ),
            ),

            /// NOTIFICATIONS
            SwitchListTile(
              value: notifications,
              onChanged: (val) => setState(() => notifications = val),
              title: const Text(
                "Notifications",
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                "Enable or disable push notifications",
                style: TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 16),

            /// LANGUAGE
            DropdownButtonFormField<String>(
              dropdownColor: Colors.black,
              value: language,
              items: ["English", "Spanish", "French", "Tagalog"]
                  .map(
                    (lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(
                        lang,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => language = val!),
              decoration: const InputDecoration(
                labelText: "Language",
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// FONT SIZE
            Text(
              "Font Size: ${fontSize.toStringAsFixed(0)}",
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: fontSize,
              min: 12,
              max: 24,
              divisions: 6,
              activeColor: Colors.blueAccent,
              onChanged: (val) => setState(() => fontSize = val),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------- QR SCAN PAGE ----------------------------

class QRScanPage extends StatelessWidget {
  const QRScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SettingsPage()._glassAppBar("QR Scanner", context),
      body: SettingsPage()._glassBackground(
        child: const Center(
          child: Text(
            "QR Scanner will be integrated here.",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      ),
    );
  }
}

// ---------------------------- ABOUT PAGE ----------------------------

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SettingsPage()._glassAppBar("About", context),
      body: SettingsPage()._glassBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "App Name: My Awesome App",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              "Version: 1.0.0",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(height: 16),
            Text(
              "Developer:",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              "Your Name Here",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(height: 16),
            Text(
              "This app is created with Flutter.\n"
              "Future updates will include authentication, "
              "real QR scanning, and cloud sync.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
