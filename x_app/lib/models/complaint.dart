class Complaint {
  int? id;
  int userId;
  String title;
  String description;
  String status; // 'pending', 'in_progress', 'resolved'
  DateTime date;

  Complaint({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.status,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'status': status,
      'date': date.toIso8601String(),
    };
  }

  factory Complaint.fromMap(Map<String, dynamic> map) {
    return Complaint(
      id: map['id'],
      userId: map['user_id'],
      title: map['title'],
      description: map['description'],
      status: map['status'],
      date: DateTime.parse(map['date']),
    );
  }
}