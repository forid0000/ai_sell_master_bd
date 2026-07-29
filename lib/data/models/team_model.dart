import 'package:equatable/equatable.dart';

enum TeamRole { owner, manager, salesman, warehouse, delivery, cashier }

class TeamMemberModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final TeamRole role;
  final List<String> permissions;
  final bool isActive;

  const TeamMemberModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.permissions = const [],
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, phone, role, permissions, isActive];
}
