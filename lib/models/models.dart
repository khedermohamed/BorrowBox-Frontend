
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

class Item {
  final String itemId;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final String category;
  final double dailyRate;
  final String pickupLocation;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;
  final int openBookingCount;

  Item({
    required this.itemId,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.category,
    required this.dailyRate,
    required this.pickupLocation,
    this.imageUrl,
    required this.isActive,
    required this.createdAt,
    this.openBookingCount = 0,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        itemId: json['itemId'] as String,
        ownerId: json['ownerId'] as String,
        ownerName: (json['ownerName'] as String?) ?? '',
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        category: json['category'] as String,
        dailyRate: (json['dailyRate'] as num).toDouble(),
        pickupLocation: json['pickupLocation'] as String,
        imageUrl: json['imageUrl'] as String?,
        isActive: (json['isActive'] as bool?) ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        openBookingCount: (json['openBookingCount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'title': title,
        'description': description,
        'category': category,
        'dailyRate': dailyRate,
        'pickupLocation': pickupLocation,
        'imageUrl': imageUrl,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'openBookingCount': openBookingCount,
      };
}

class Booking {
  final String bookingId;
  final String itemId;
  final String itemTitle;
  final String itemImageUrl;
  final String borrowerId;
  final String borrowerName;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final double agreedDailyRate;
  final double totalAmount;
  final DateTime createdAt;
  final bool isOwnerView;

  Booking({
    required this.bookingId,
    required this.itemId,
    required this.itemTitle,
    required this.itemImageUrl,
    required this.borrowerId,
    required this.borrowerName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.agreedDailyRate,
    required this.totalAmount,
    required this.createdAt,
    this.isOwnerView = false,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        bookingId: json['bookingId'] as String,
        itemId: json['itemId'] as String,
        itemTitle: (json['itemTitle'] as String?) ?? '',
        itemImageUrl: (json['itemImageUrl'] as String?) ?? '',
        borrowerId: json['borrowerId'] as String,
        borrowerName: (json['borrowerName'] as String?) ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        status: json['status'] as String,
        agreedDailyRate: (json['agreedDailyRate'] as num).toDouble(),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        isOwnerView: (json['isOwnerView'] as bool?) ?? false,
      );

  int get dayCount => endDate.difference(startDate).inDays + 1;
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
