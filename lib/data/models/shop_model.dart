import 'package:equatable/equatable.dart';

class ShopModel extends Equatable {
  final String id;
  final String name;
  final String? address;
  final String? logoUrl;
  final String? phone;
  final String? email;
  final String? tinNumber;
  final String currency;

  const ShopModel({
    required this.id,
    required this.name,
    this.address,
    this.logoUrl,
    this.phone,
    this.email,
    this.tinNumber,
    this.currency = '৳',
  });

  @override
  List<Object?> get props => [id, name, address, logoUrl, phone, email, tinNumber, currency];
}
