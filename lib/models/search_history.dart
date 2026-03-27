class SearchHistory {
  final String from;
  final String to;
  final DateTime timestamp;

  SearchHistory({
    required this.from,
    required this.to,
    required this.timestamp,
  });

  factory SearchHistory.fromMap(Map<String, dynamic> map) {
    return SearchHistory(
      from: map['from'] ?? '',
      to: map['to'] ?? '',
      timestamp: map['timestamp']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from': from,
      'to': to,
      'timestamp': timestamp,
    };
  }
}
