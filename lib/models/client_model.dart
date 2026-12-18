class ClientModel {
  final String id;
  final String name;
  final String phone;
  final String nationalId;
  final String address;
  final String notes;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.address,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'nationalId': nationalId,
        'address': address,
        'notes': notes,
      };

  factory ClientModel.fromJson(Map<String, dynamic> json) => ClientModel(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        nationalId: json['nationalId'] as String? ?? '',
        address: json['address'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}
