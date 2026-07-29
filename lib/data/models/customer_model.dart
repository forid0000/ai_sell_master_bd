import 'package:equatable/equatable.dart';

class CustomerModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String? address;
  final DateTime? birthday;
  final List<String> tags;
  final String? notes;
  final double lifetimeValue;
  final double dueAmount;
  final double rating;
  final DateTime? lastFollowUp;
  final List<String> favoriteProductIds;
  final bool isHighValue; // AI Derived
  final double churnRisk; // AI Derived (0.0 to 1.0)

  const CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    this.birthday,
    this.tags = const [],
    this.notes,
    this.lifetimeValue = 0.0,
    this.dueAmount = 0.0,
    this.rating = 0.0,
    this.lastFollowUp,
    this.favoriteProductIds = const [],
    this.isHighValue = false,
    this.churnRisk = 0.0,
  });

  @override
  List<Object?> get props => [
        id, name, phone, address, birthday, tags, notes, 
        lifetimeValue, dueAmount, rating, lastFollowUp, 
        favoriteProductIds, isHighValue, churnRisk
      ];
}
