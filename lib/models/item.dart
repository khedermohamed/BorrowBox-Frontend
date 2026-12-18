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
