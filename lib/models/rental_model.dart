class RentalModel {
  final int id;
  final int roomId;
  final int userId;
  final int amountPaid;
  final String startDate;
  final String endDate;
  final int totalPrice;
  final String status; // 'pending', 'active', 'completed', dll

  RentalModel({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.amountPaid,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.status,
  });

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    return RentalModel(
      id: json['id'],
      roomId: json['room_id'],
      userId: json['user_id'],
      amountPaid: json['amount_paid'] ?? 0,
      startDate: json['start_date'],
      endDate: json['end_date'],
      totalPrice: json['total_price'],
      status: json['status'],
    );
  }
}