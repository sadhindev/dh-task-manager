class TaskModel {
  final String? id;
  final String title;
  final String description;
  final String status; // New, Progress, Completed, Cancelled
  final String? createdAt;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    this.createdAt,
  });

  // Convert JSON to TaskModel
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['_id'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'New',
      createdAt: json['createdDate'] as String?,
    );
  }

  // Convert TaskModel to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'status': status,
      'createdDate': createdAt,
    };
  }

  // Get status color
  String get statusColor {
    switch (status) {
      case 'Completed':
        return '#4CAF50'; // Green
      case 'Progress':
        return '#FF9800'; // Orange
      case 'Cancelled':
        return '#F44336'; // Red
      case 'New':
      default:
        return '#2196F3'; // Blue
    }
  }
}
