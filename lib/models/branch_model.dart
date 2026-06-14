class BranchModel {
  final int id;
  final String name;
  final String address;
  final String description;

  BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.description,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      description: json['description'] ?? '',
    );
  }
}