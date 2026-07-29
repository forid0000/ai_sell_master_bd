import 'package:equatable/equatable.dart';

enum SubscriptionStatus { active, inactive, pending }

class UserModel extends Equatable {
  final String id;
  final String phone;
  final String? email;
  final String? displayName;
  final SubscriptionStatus subscriptionStatus;
  
  // New connection fields
  final bool isFacebookConnected;
  final String? fbPageAccessToken;
  final String? fbPageId;
  
  final bool isWhatsAppConnected;
  final String? connectedWhatsAppNumber;

  const UserModel({
    required this.id,
    required this.phone,
    this.email,
    this.displayName,
    required this.subscriptionStatus,
    this.isFacebookConnected = false,
    this.fbPageAccessToken,
    this.fbPageId,
    this.isWhatsAppConnected = false,
    this.connectedWhatsAppNumber,
  });

  UserModel copyWith({
    String? id,
    String? phone,
    String? email,
    String? displayName,
    SubscriptionStatus? subscriptionStatus,
    bool? isFacebookConnected,
    String? fbPageAccessToken,
    String? fbPageId,
    bool? isWhatsAppConnected,
    String? connectedWhatsAppNumber,
  }) {
    return UserModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      isFacebookConnected: isFacebookConnected ?? this.isFacebookConnected,
      fbPageAccessToken: fbPageAccessToken ?? this.fbPageAccessToken,
      fbPageId: fbPageId ?? this.fbPageId,
      isWhatsAppConnected: isWhatsAppConnected ?? this.isWhatsAppConnected,
      connectedWhatsAppNumber: connectedWhatsAppNumber ?? this.connectedWhatsAppNumber,
    );
  }

  @override
  List<Object?> get props => [
    id, phone, email, displayName, subscriptionStatus, 
    isFacebookConnected, fbPageAccessToken, fbPageId, 
    isWhatsAppConnected, connectedWhatsAppNumber
  ];
}
