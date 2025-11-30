class HealthRecord {
  final int? id;
  final String date;
  final int steps;
  final int calories;
  final int water; // in ml

  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  // Convert a HealthRecord into a Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'steps': steps,
      'calories': calories,
      'water': water,
    };
  }

  // Convert a Map into a HealthRecord
  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'],
      date: map['date'],
      steps: map['steps'],
      calories: map['calories'],
      water: map['water'],
    );
  }

  // For debugging - prints the record nicely
  @override
  String toString() {
    return 'HealthRecord{id: $id, date: $date, steps: $steps, calories: $calories, water: $water ml}';
  }
}
