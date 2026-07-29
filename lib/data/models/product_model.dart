import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final String id;
  final String name;
  final String sku;
  final String? barcode;
  final String? qrCode;
  final double purchasePrice;
  final double sellingPrice;
  final double wholesalePrice;
  final int currentStock;
  final int minStockLevel;
  final String? category;
  final String? warehouseId;
  final DateTime? expiryDate;
  final String? batchNumber;
  final String? supplierId;
  final List<String> imageUrls;
  final String? aiDescription;

  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    this.qrCode,
    required this.purchasePrice,
    required this.sellingPrice,
    this.wholesalePrice = 0.0,
    this.currentStock = 0,
    this.minStockLevel = 5,
    this.category,
    this.warehouseId,
    this.expiryDate,
    this.batchNumber,
    this.supplierId,
    this.imageUrls = const [],
    this.aiDescription,
  });

  @override
  List<Object?> get props => [
        id, name, sku, barcode, qrCode, purchasePrice, 
        sellingPrice, wholesalePrice, currentStock, 
        minStockLevel, category, warehouseId, expiryDate, 
        batchNumber, supplierId, imageUrls, aiDescription
      ];
}
