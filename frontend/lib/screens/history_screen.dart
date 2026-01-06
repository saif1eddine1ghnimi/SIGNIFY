import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/history_item.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _formatTime(DateTime timestamp) {
    // Format as HH:mm:ss
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }

  List<HistoryItem> _historyItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final items = await DatabaseService.getHistory();
      setState(() {
        _historyItems = items;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading history: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearHistory() async {
    await DatabaseService.clearHistory();
    _loadHistory();
  }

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
        title: Text('Historique',
            style: TextStyle(
                color: isDark ? Color(0xFF64B5F6) : Color(0xFF1565C0),
                fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          if (_historyItems.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: _clearHistory,
              tooltip: 'Effacer tout',
            ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                  color: isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3)))
          : _historyItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history,
                          size: 64,
                          color:
                              isDark ? Color(0xFF64B5F6) : Color(0xFF90CAF9)),
                      SizedBox(height: 16),
                      Text(
                        'Aucune détection enregistrée.',
                        style: TextStyle(
                            fontSize: 18,
                            color:
                                isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  itemCount: _historyItems.length,
                  itemBuilder: (context, index) {
                    final item = _historyItems[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isDark ? Color(0xFF64B5F6) : Color(0xFF2196F3),
                        child: Text(item.letter,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                      title: Text('Lettre : ${item.letter}',
                          style: TextStyle(
                              color: isDark
                                  ? Color(0xFF64B5F6)
                                  : Color(0xFF1565C0),
                              fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          'Confiance : ${(item.confidence * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                              color: isDark
                                  ? Color(0xFFB0BEC5)
                                  : Color(0xFF1565C0).withOpacity(0.7))),
                      trailing: Text(
                        _formatTime(item.timestamp),
                        style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Color(0xFFB0BEC5)
                                : Color(0xFF1565C0).withOpacity(0.6)),
                      ),
                    );
                  },
                ),
    );
  }
}
