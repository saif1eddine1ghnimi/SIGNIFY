import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('À propos',
            style: TextStyle(
                color: isDark ? Color(0xFF64B5F6) : Color(0xFF1565C0),
                fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 400),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black26 : Color(0x332196F3),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.pan_tool_rounded,
                          color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                          size: 38),
                      SizedBox(width: 12),
                      Text(
                        "Signify",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                  Text(
                    "Application de reconnaissance de la langue des signes.\n\nDéveloppée pour faciliter la communication et l'inclusion des personnes sourdes et malentendantes.\n\nVersion 1.0.0\n\nÉquipe : Saif Eddine Ghnimi\nÉtudiant en cycle ingénieur en télécommunications à Sup'Com Tunisie",
                    style: TextStyle(
                        fontSize: 17,
                        color: isDark ? Color(0xFFB0BEC5) : Color(0xFF1565C0)),
                  ),
                ],
              ),
            ),
            Spacer(),
            Center(
              child: Text(
                "© 2025 Signify",
                style: TextStyle(
                    color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                    fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
