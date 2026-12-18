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
