class Medication {
  final String imagePath;
  final String title;
  final String value;
  final String unit;
  final String time;
  final bool isDone;

  Medication({
    required this.imagePath,
    required this.title,
    required this.value,
    required this.unit,
    required this.time,
    this.isDone = false,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      imagePath: json['imagePath'] as String,
      title: json['title'] as String,
      value: json['value'] as String,
      unit: json['unit'] as String,
      time: json['time'] as String,
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imagePath': imagePath,
      'title': title,
      'value': value,
      'unit': unit,
      'time': time,
      'isDone': isDone,
    };
  }
}
