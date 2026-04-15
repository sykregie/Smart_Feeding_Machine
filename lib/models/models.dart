class FeedingSchedule {
  final String id;
  final String time; // HH:mm
  final double amount; // grams
  final String label;
  final bool isEnabled;

  FeedingSchedule({
    required this.id,
    required this.time,
    required this.amount,
    required this.label,
    this.isEnabled = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'amount': amount,
        'label': label,
        'isEnabled': isEnabled,
      };

  factory FeedingSchedule.fromJson(Map<String, dynamic> json) => FeedingSchedule(
        id: json['id'],
        time: json['time'],
        amount: (json['amount'] as num).toDouble(),
        label: json['label'],
        isEnabled: json['isEnabled'] ?? true,
      );
}

class FeedingHistory {
  final String timestamp;
  final double amount;

  FeedingHistory({
    required this.timestamp,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp,
        'amount': amount,
      };

  factory FeedingHistory.fromJson(Map<String, dynamic> json) => FeedingHistory(
        timestamp: json['timestamp'],
        amount: (json['amount'] as num).toDouble(),
      );
}
