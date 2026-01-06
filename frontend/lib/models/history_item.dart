class HistoryItem {
  final String letter;
  final double confidence;
  final DateTime timestamp;

  HistoryItem({
    required this.letter,
    required this.confidence,
    required this.timestamp,
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'letter': letter,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Convert from Map (from database)
  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(
      letter: map['letter'],
      confidence: map['confidence'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  @override
  String toString() {
    return 'HistoryItem(letter: $letter, confidence: $confidence, timestamp: $timestamp)';
  }
}