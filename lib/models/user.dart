class User {
  final String userId;
  final String fullName;
  final String email;
  final DateTime createdAt;

  User({required this.userId, required this.fullName, required this.email, required this.createdAt});

  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'fullName': fullName, 'email': email, 'createdAt': createdAt.toIso8601String()};
}
