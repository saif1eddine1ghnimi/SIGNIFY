import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  final List<Map<String, String>> alphabet = [
    {"letter": "A", "desc": "Poing fermé, pouce sur le côté."},
    {"letter": "B", "desc": "Doigts tendus, paume vers l’avant."},
    {"letter": "C", "desc": "Main forme un C."},
    {"letter": "D", "desc": "Index levé, autres doigts repliés."},
    {"letter": "E", "desc": "Doigts repliés sur la paume."},
    {
      "letter": "F",
      "desc": "Pouce et index forment un cercle, autres doigts levés."
    },
    {
      "letter": "G",
      "desc": "Index et pouce tendus horizontalement, autres doigts repliés."
    },
    {
      "letter": "H",
      "desc": "Index et majeur tendus ensemble, autres doigts repliés."
    },
    {"letter": "I", "desc": "Petit doigt levé, autres doigts repliés."},
    {"letter": "J", "desc": "Petit doigt dessine un J en l’air."},
    {"letter": "K", "desc": "Index et majeur levés en V, pouce sur la paume."},
    {
      "letter": "L",
      "desc": "Index et pouce forment un L, autres doigts repliés."
    },
    {"letter": "M", "desc": "Trois doigts sur le pouce, paume vers l’avant."},
    {"letter": "N", "desc": "Deux doigts sur le pouce, paume vers l’avant."},
    {"letter": "O", "desc": "Doigts forment un O."},
    {"letter": "P", "desc": "Comme K mais paume vers le bas."},
    {"letter": "Q", "desc": "Pouce et index pointent vers le bas."},
    {"letter": "R", "desc": "Index et majeur croisés, autres doigts repliés."},
    {"letter": "S", "desc": "Poing fermé, pouce devant les doigts."},
    {"letter": "T", "desc": "Pouce entre index et majeur."},
    {
      "letter": "U",
      "desc": "Index et majeur tendus ensemble, paume vers l’avant."
    },
    {"letter": "V", "desc": "Index et majeur forment un V."},
    {"letter": "W", "desc": "Trois doigts levés, paume vers l’avant."},
    {"letter": "X", "desc": "Index courbé, autres doigts repliés."},
    {
      "letter": "Y",
      "desc": "Petit doigt et pouce tendus, autres doigts repliés."
    },
    {"letter": "Z", "desc": "Index dessine un Z en l’air."},
  ];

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
        title: Text('Guide de la langue des signes',
            style: TextStyle(
                color: isDark ? Color(0xFF64B5F6) : Color(0xFF1565C0),
                fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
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
                    "Alphabet de la langue des signes",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    height: 320,
                    child: ListView.separated(
                      itemCount: alphabet.length,
                      separatorBuilder: (context, i) =>
                          Divider(color: theme.cardColor.withOpacity(0.5)),
                      itemBuilder: (context, i) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isDark ? Color(0xFF64B5F6) : Color(0xFF90CAF9),
                            child: Text(
                              alphabet[i]["letter"]!,
                              style: TextStyle(
                                  fontSize: 22,
                                  color:
                                      isDark ? Colors.black : Color(0xFF1565C0),
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            alphabet[i]["desc"]!,
                            style: TextStyle(
                                fontSize: 16,
                                color: isDark
                                    ? Color(0xFFB0BEC5)
                                    : Color(0xFF1C1C1E)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18),
            AnimatedContainer(
              duration: Duration(milliseconds: 400),
              curve: Curves.easeOut,
              width: double.infinity,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Ce guide présente les gestes de base pour chaque lettre. Pour plus d’informations, consultez une ressource officielle de langue des signes.",
                style: TextStyle(
                    color: isDark ? Color(0xFF64B5F6) : Color(0xFF1565C0)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
