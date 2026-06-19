class CourseModel {
  final int? id;
  final int userId;
  final String title;
  final String body;

  CourseModel({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as int?,
      userId: json['userId'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }

  /// Used for API calls (no id — server assigns it).
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  /// Used for local storage (id must be preserved).
  Map<String, dynamic> toJsonWithId() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  CourseModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
  }) {
    return CourseModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CourseModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
