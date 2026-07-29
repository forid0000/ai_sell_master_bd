import 'package:equatable/equatable.dart';

enum OrderStatus { pending, confirmed, packed, courier, delivered, cancelled, returned }

class OrderModel extends Equatable {
  final String id;
  final String customerId;
  final List<OrderItem> items;
  final double deliveryCharge;
  final double totalAmount;
  final OrderStatus status;
  final String? courierName;
  final String? trackingId;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.customerId,
    required this.items,
    required this.deliveryCharge,
    required this.totalAmount,
    required this.status,
    this.courierName,
    this.trackingId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, customerId, items, deliveryCharge, totalAmount, status, courierName, trackingId, createdAt];
}

class OrderItem extends Equatable {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final String? color;
  final String? size;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.color,
    this.size,
  });

  @override
  List<Object?> get props => [productId, productName, quantity, price, color, size];
}
