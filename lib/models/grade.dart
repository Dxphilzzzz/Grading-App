class Grade {
  final String category;
  final String itemName;
  final int score;

  Grade({
    required this.category,
    required this.itemName,
    required this.score,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      category: json['category'] ?? '',
      itemName: json['item_name'] ?? '',
      score: json['score'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'item_name': itemName,
      'score': score,
    };
  }

  String get status {
    if (score >= 90) return 'Excellent';
    if (score >= 80) return 'Good';
    if (score >= 70) return 'Passing';
    return 'Needs Improvement';
  }
}

