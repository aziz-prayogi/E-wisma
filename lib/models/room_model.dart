class RoomModel {
  final int id;
  final int branchId;
  final String roomNumber;
  final int pricePerMonth;
  final String status; // 'available' atau 'occupied'
  final String description;

  RoomModel({
    required this.id,
    required this.branchId,
    required this.roomNumber,
    required this.pricePerMonth,
    required this.status,
    required this.description,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] ?? 0,
      branchId: json['branch_id'] ?? 0,
      roomNumber: json['room_number'] ?? '',
      pricePerMonth: json['price_per_month'] ?? 0,
      status: json['status'] ?? 'available',
      description: json['description'] ?? '',
    );
  }
}