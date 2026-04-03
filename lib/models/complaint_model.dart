class Complaint {
  final String id;
  final String title;
  final String description;
  final String status;
  final String userId;

  Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'status': status,
    'userId': userId,
    'createdAt': DateTime.now(),
  };
}
