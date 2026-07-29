import 'package:postgres/postgres.dart';
import '../models/product_model.dart';
import '../services/database_service.dart';

class ProductRepository {
  final DatabaseService _db = DatabaseService();

  Future<List<ProductModel>> getProducts(String ownerId) async {
    final result = await _db.execute(
      'SELECT * FROM products WHERE owner_id = @ownerId ORDER BY created_at DESC',
      parameters: {'ownerId': ownerId},
    );

    return result.map((row) => _mapRowToProduct(row)).toList();
  }

  Future<void> addProduct(String ownerId, ProductModel product) async {
    await _db.execute(
      'INSERT INTO products (owner_id, name, description, base_price, sale_price, stock_quantity, category, image_url) '
      'VALUES (@ownerId, @name, @description, @basePrice, @salePrice, @stockQuantity, @category, @imageUrl)',
      parameters: {
        'ownerId': ownerId,
        'name': product.name,
        'description': product.aiDescription,
        'basePrice': product.purchasePrice,
        'salePrice': product.sellingPrice,
        'stockQuantity': product.currentStock,
        'category': product.category,
        'imageUrl': product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
      },
    );
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db.execute(
      'UPDATE products SET name = @name, description = @description, base_price = @basePrice, '
      'sale_price = @salePrice, stock_quantity = @stockQuantity, category = @category, image_url = @imageUrl '
      'WHERE id = @id::uuid',
      parameters: {
        'id': product.id,
        'name': product.name,
        'description': product.aiDescription,
        'basePrice': product.purchasePrice,
        'salePrice': product.sellingPrice,
        'stockQuantity': product.currentStock,
        'category': product.category,
        'imageUrl': product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
      },
    );
  }

  Future<void> deleteProduct(String id) async {
    await _db.execute(
      'DELETE FROM products WHERE id = @id::uuid',
      parameters: {'id': id},
    );
  }

  ProductModel _mapRowToProduct(ResultRow row) {
    final map = row.toColumnMap();
    return ProductModel(
      id: map['id'].toString(),
      name: map['name'] as String,
      sku: '', // Not in DB yet, can be added later
      purchasePrice: (map['base_price'] as double?) ?? 0.0,
      sellingPrice: (map['sale_price'] as double?) ?? 0.0,
      currentStock: (map['stock_quantity'] as int?) ?? 0,
      category: map['category'] as String?,
      aiDescription: map['description'] as String?,
      imageUrls: map['image_url'] != null ? [map['image_url'] as String] : [],
    );
  }
}
