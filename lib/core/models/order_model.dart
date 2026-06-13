import 'dart:convert';

class OrderModel {
  final String id;
  final double total;
  final DateTime createdAt;
  final String paymentMethod;
  bool isSynced;

  OrderModel({
    required this.id,
    required this.total,
    required this.createdAt,
    required this.paymentMethod,
    this.isSynced = false,
  });

  // Convertir a un mapa para enviar a Firebase Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total': total,
      'createdAt': createdAt.toIso8601String(),
      'paymentMethod': paymentMethod,
      // No enviamos 'isSynced' a la nube, solo nos interesa localmente
    };
  }

  // Crear el modelo desde un mapa (cuando leamos de Hive o la nube)
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt']),
      paymentMethod: map['paymentMethod'] ?? 'Efectivo',
      isSynced: map['isSynced'] ?? false,
    );
  }

  // Facilidad para guardar estructuras complejas en Hive como texto JSON
  String toJson() => json.encode(toMap()..['isSynced'] = isSynced);
  
  factory OrderModel.fromJson(String source) => 
      OrderModel.fromMap(json.decode(source) as Map<String, dynamic>);
}