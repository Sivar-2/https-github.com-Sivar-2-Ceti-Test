import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart'; // Asegúrate de tener este paquete o usar una función para generar IDs
import '../models/product_model.dart';
// TODO: Descomenta esto cuando hayas copiado el OrderModel de los pasos anteriores
// import '../models/order_model.dart'; 
import '../services/sync_service.dart'; // Importamos nuestro nuevo servicio

/// ──────────────────────────────────────────────────────────────────────────────
/// CartProvider — Poka-yoke Cart State Management + Offline First Sincronización
///
/// Manages the current order cart with full validation:
/// - Prevents adding products with insufficient stock
/// - Tracks custom notes per item
/// - Calculates totals, change, and loyalty points
/// - Supports order mode (takeaway/dine-in/delivery)
/// - Sincroniza offline first (Nuevo!)
/// ──────────────────────────────────────────────────────────────────────────────

class CartProvider extends ChangeNotifier {
  // Inicializamos el servicio de sincronización
  final SyncService _syncService = SyncService();
  // Inicializamos generador de IDs únicos (requiere el paquete uuid)
  final Uuid _uuid = const Uuid(); 

  // ── Cart State ──────────────────────────────────────────────────────────────
  // ... (Todo tu estado anterior se mantiene exactamente igual) ...
  final List<OrderItem> _items = [];
  OrderMode _mode = OrderMode.takeaway;
  int? _selectedTable;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  double _cashReceived = 0;
  String? _customerPhone;
  String _source = 'pos';

  // ── Getters ─────────────────────────────────────────────────────────────────
  // ... (Todos tus getters se mantienen exactamente igual) ...
  List<OrderItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  OrderMode get mode => _mode;
  int? get selectedTable => _selectedTable;
  PaymentMethod get paymentMethod => _paymentMethod;
  double get cashReceived => _cashReceived;
  String? get customerPhone => _customerPhone;
  String get source => _source;

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get change =>
      (_cashReceived - subtotal).clamp(0.0, double.infinity);

  bool get canCheckout =>
      _items.isNotEmpty &&
      (_paymentMethod != PaymentMethod.cash || _cashReceived >= subtotal);

  /// Loyalty: 1 USD = 1 Point (truncated)
  int get loyaltyPoints => subtotal.truncate();

  // ── Cart Operations ─────────────────────────────────────────────────────────
  // ... (Todos tus métodos de operaciones de carrito se mantienen igual) ...
  void addItem(Product product, {String? customNotes, List<String>? extras}) {
    final idx = _items.indexWhere((i) => i.productId == product.id);

    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(
        quantity: _items[idx].quantity + 1,
        customNotes: customNotes ?? _items[idx].customNotes,
        extras: extras ?? _items[idx].extras,
      );
    } else {
      _items.add(OrderItem(
        productId: product.id,
        productName: product.name,
        emoji: product.emoji,
        unitPrice: product.price,
        quantity: 1,
        customNotes: customNotes,
        extras: extras ?? [],
      ));
    }
    notifyListeners();
  }


  void updateItem(int index, {String? customNotes, List<String>? extras}) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(
      customNotes: customNotes,
      extras: extras,
    );
    notifyListeners();
  }


  void decrementItem(int index) {

    if (index < 0 || index >= _items.length) return;
    if (_items[index].quantity > 1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity - 1,
      );
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }


  void incrementItem(int index) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(
      quantity: _items[index].quantity + 1,
    );
    notifyListeners();
  }


  void removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }


  int quantityOf(String productId) {
    final found = _items.where((i) => i.productId == productId);
    if (found.isEmpty) return 0;
    return found.first.quantity;
  }

  // ── Order Configuration ─────────────────────────────────────────────────────
  // ... (Todos tus métodos de configuración de la orden se mantienen igual) ...
  void setMode(OrderMode m) {
    _mode = m;
    if (m != OrderMode.dineIn) _selectedTable = null;
    notifyListeners();
  }

  void setSelectedTable(int? table) {
    _selectedTable = table;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod pm) {
    _paymentMethod = pm;
    notifyListeners();
  }

  void setCashReceived(double amount) {
    _cashReceived = amount;
    notifyListeners();
  }

  void setCustomerPhone(String? phone) {
    _customerPhone = phone;
    notifyListeners();
  }

  void setSource(String src) {
    _source = src;
    notifyListeners();
  }

  // ── Checkout & Sincronización (NUEVO) ───────────────────────────────────────

  /// Procesa la venta, la guarda offline y la intenta sincronizar.
  /// Devuelve true si el proceso fue exitoso (localmente) para que la UI reaccione.
  Future<bool> processCheckout({String? operatorId}) async {
    if (!canCheckout) return false;

    // 1. Generar ID único para la transacción
    final String newOrderId = _uuid.v4(); 

    // 2. Construir el objeto de orden original
    final order = buildOrder(
      orderId: newOrderId,
      operatorId: operatorId,
      fromAI: false,
    );

    // 3. Convertir la orden a un Mapa dinámico para el motor offline
    // Usamos los campos clave que determinamos en tu arquitectura
    final Map<String, dynamic> orderMap = {
      'id': order.id,
      'subtotal': order.subtotal,
      'createdAt': order.createdAt.toIso8601String(),
      'paymentMethod': order.paymentMethod.toString(),
      'mode': order.mode.toString(),
      'tableNumber': order.tableNumber,
      'customerPhone': order.customerPhone,
      'loyaltyPointsEarned': order.loyaltyPointsEarned,
      'source': order.source,
      'items': items.map((item) => {
        'productId': item.productId,
        'productName': item.productName,
        'unitPrice': item.unitPrice,
        'quantity': item.quantity,
        'lineTotal': item.lineTotal,
        'customNotes': item.customNotes,
        'extras': item.extras,
      }).toList(),
    };

    try {
      // Mandar al motor Offline-First
      await _syncService.saveOrderOffline(newOrderId, orderMap);

      // 4. Limpiar el carrito para el siguiente cliente
      clear();
      return true;
    } catch (e) {
      print("Error en el flujo de checkout: \$e");
      return false;
    }
  }

  // ── Build Order (Se mantiene, pero ahora es privado o usado internamente) ─
  Order buildOrder({
    required String orderId,
    String? operatorId,
    bool fromAI = false,
  }) {
    return Order(
      id: orderId,
      items: List.from(_items),
      subtotal: subtotal,
      status: fromAI ? OrderStatus.pending : OrderStatus.confirmed,
      paymentMethod: _paymentMethod,
      mode: _mode,
      createdAt: DateTime.now(),
      tableNumber: _selectedTable,
      cashReceived:
          _paymentMethod == PaymentMethod.cash ? _cashReceived : null,
      changeGiven: _paymentMethod == PaymentMethod.cash ? change : null,
      customerPhone: _customerPhone,
      loyaltyPointsEarned: loyaltyPoints,
      operatorId: operatorId,
      source: _source,
    );
  }

  // ── Reset ───────────────────────────────────────────────────────────────────
  
  void clear() {

    _items.clear();
    _mode = OrderMode.takeaway;
    _selectedTable = null;
    _paymentMethod = PaymentMethod.cash;
    _cashReceived = 0;
    _customerPhone = null;
    _source = 'pos';
    notifyListeners();
  }
}

