import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final String letter;
  final double confidence;

  ResultScreen({required this.letter, required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE3F0FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF2196F3)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Résultat',
            style: TextStyle(
                color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              color: Color(0xFFBBDEFB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              elevation: 6,
              child: Container(
                width: 320,
                height: 220,
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(letter,
                        style: TextStyle(
                            fontSize: 90,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2196F3))),
                    SizedBox(height: 16),
                    Text(
                        'Confiance : ${(confidence * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFF1565C0),
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),
            Text('Ce résultat est basé sur la détection en temps réel.',
                style: TextStyle(color: Color(0xFF2196F3), fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
