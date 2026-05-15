class Medication {
  final String id;
  final String name;
  final String rxcui;
  final String dosage;
  final String frequency;
  final List<String> times;
  final String userId;
  final DateTime createdAt;

  Medication({
    required this.id,
    required this.name,
    required this.rxcui,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.userId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rxcui': rxcui,
      'dosage': dosage,
      'frequency': frequency,
      'times': times,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'],
      name: map['name'],
      rxcui: map['rxcui'] ?? '',
      dosage: map['dosage'],
      frequency: map['frequency'],
      times: List<String>.from(map['times']),
      userId: map['userId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}