import 'package:flutter/material.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get _darkMode => darkModeNotifier.value;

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
        title: Text('Paramètres',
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
                  Text(
                    "Préférences",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3)),
                  ),
                  SizedBox(height: 18),
                  SwitchListTile(
                    title: Text("Mode sombre",
                        style: TextStyle(
                            color:
                                isDark ? Color(0xFFB0BEC5) : Color(0xFF1565C0),
                            fontWeight: FontWeight.w500)),
                    value: _darkMode,
                    onChanged: (v) {
                      darkModeNotifier.value = v;
                      setState(() {});
                    },
                    activeColor: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                  ),
                  SizedBox(height: 10),
                  ListTile(
                    leading: Icon(Icons.info_outline,
                        color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3)),
                    title: Text("À propos de l'application",
                        style: TextStyle(
                            color: isDark
                                ? Color(0xFF64B5F6)
                                : Color(0xFF1565C0))),
                    subtitle: Text("Version 1.0.0",
                        style: TextStyle(
                            color: isDark
                                ? Color(0xFFB0BEC5)
                                : Color(0xFF1565C0).withOpacity(0.7))),
                    onTap: () {
                      Navigator.pushNamed(context, '/about');
                    },
                  ),
                ],
              ),
            ),
            Spacer(),
            Center(
              child: Text(
                "Développé avec ❤ pour la communauté des malentendants",
                style: TextStyle(
                    color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
