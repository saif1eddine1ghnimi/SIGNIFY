import 'package:flutter/material.dart';
import 'real_camera_screen.dart';
import 'guide_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [Color(0xFF393E46), Color(0xFF222831)]
                      : [Color(0xFF64B5F6), Color(0xFF2196F3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
                boxShadow: [
                  BoxShadow(
                      color: isDark ? Color(0xFF393E46) : Color(0x332196F3),
                      blurRadius: 16,
                      offset: Offset(0, 8))
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pan_tool_rounded, color: Colors.white, size: 60),
                  SizedBox(height: 10),
                  Text(
                    'SIGNIFY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Reconnaissance de la langue des signes',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 1),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 36),
            // Buttons
            _homeButton(
              context,
              label: 'Démarrer',
              icon: Icons.camera_alt_rounded,
              color: Color(0xFF2196F3),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => RealCameraScreen())),
            ),
            SizedBox(height: 18),
            _homeButton(
              context,
              label: 'Guide',
              icon: Icons.menu_book_rounded,
              color: Color(0xFF64B5F6),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => GuideScreen())),
            ),
            SizedBox(height: 18),
            _homeButton(
              context,
              label: 'Historique',
              icon: Icons.history_rounded,
              color: Color(0xFF90CAF9),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => HistoryScreen())),
            ),
            SizedBox(height: 18),
            _homeButton(
              context,
              label: 'Paramètres',
              icon: Icons.settings,
              color: Color(0xFFBBDEFB),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => SettingsScreen())),
            ),
            Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: Color(0xFF2196F3), fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeButton(BuildContext context,
      {required String label,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: MediaQuery.of(context).size.width * 0.82,
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(isDark ? 0.28 : 0.18),
                blurRadius: 12,
                offset: Offset(0, 6))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            SizedBox(width: 18),
            Text(
              label,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  shadows: [
                    Shadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    )
                  ]),
            ),
          ],
        ),
      ),
    );
  }
}
// ...existing code...
