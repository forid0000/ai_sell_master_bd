import '../models/order_model.dart';
import '../services/database_service.dart';

class OrderRepository {
  final DatabaseService _db = DatabaseService();

  Future<List<OrderModel>> getOrders(String ownerId, {String? status}) async {
    String query = 'SELECT * FROM orders WHERE owner_id = @ownerId';
    Map<String, dynamic> params = {'ownerId': ownerId};

    if (status != null && status != 'All') {
      query += ' AND status = @status';
      params['status'] = status.toLowerCase();
    }

    query += ' ORDER BY created_at DESC';

    final result = await _db.execute(query, parameters: params);
    
    List<OrderModel> orders = [];
    for (final row in result) {
      final orderMap = row.toColumnMap();
      final orderId = orderMap['id'] as String;
      
      // Fetch items for each order
      final itemsResult = await _db.execute(
        'SELECT * FROM order_items WHERE order_id = @orderId::uuid',
        parameters: {'orderId': orderId},
      );
      
      final items = itemsResult.map((itemRow) {
        final itemMap = itemRow.toColumnMap();
        return OrderItem(
          productId: itemMap['product_id']?.toString() ?? '',
          productName: itemMap['product_name'] as String,
          quantity: itemMap['quantity'] as int,
          price: (itemMap['price'] as double?) ?? 0.0,
          color: itemMap['color'] as String?,
          size: itemMap['size'] as String?,
        );
      }).toList();

      orders.add(OrderModel(
        id: orderId,
        customerId: orderMap['customer_id']?.toString() ?? '',
        items: items,
        deliveryCharge: (orderMap['delivery_charge'] as double?) ?? 0.0,
        totalAmount: (orderMap['total_amount'] as double?) ?? 0.0,
        status: _parseStatus(orderMap['status'] as String),
        courierName: orderMap['courier_name'] as String?,
        trackingId: orderMap['tracking_id'] as String?,
        createdAt: orderMap['created_at'] as DateTime,
      ));
    }
    
    return orders;
  }

  OrderStatus _parseStatus(String status) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == status.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}
