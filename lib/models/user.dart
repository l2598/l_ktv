class User {
  final String id;
  final String name;
  final String avatar;
  final String membershipLevel;
  final int points;
  final int bookingCount;
  final int songCount;

  User({
    required this.id,
    required this.name,
    required this.avatar,
    required this.membershipLevel,
    required this.points,
    required this.bookingCount,
    required this.songCount,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      avatar: json['avatar'],
      membershipLevel: json['membershipLevel'],
      points: json['points'],
      bookingCount: json['bookingCount'],
      songCount: json['songCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'membershipLevel': membershipLevel,
      'points': points,
      'bookingCount': bookingCount,
      'songCount': songCount,
    };
  }
}

class ConsumptionRecord {
  final String id;
  final DateTime date;
  final int amount;
  final String description;

  ConsumptionRecord({
    required this.id,
    required this.date,
    required this.amount,
    required this.description,
  });

  factory ConsumptionRecord.fromJson(Map<String, dynamic> json) {
    return ConsumptionRecord(
      id: json['id'],
      date: DateTime.parse(json['date']),
      amount: json['amount'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'amount': amount,
      'description': description,
    };
  }
}
