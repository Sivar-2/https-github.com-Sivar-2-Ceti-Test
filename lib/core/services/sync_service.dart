import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'dart:convert';

class SyncService {
  final _firestore = FirebaseFirestore.instance;
  static const String boxName = 'offline_orders';

  void initialize() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.isNotEmpty && results.first != ConnectivityResult.none) {
        syncPendingOrders();
      }
    });
  }

  /// Guarda cualquier orden en formato de mapa (JSON) de manera inmediata
  Future<void> saveOrderOffline(String orderId, Map<String, dynamic> orderData) async {
    final box = await Hive.openBox<String>(boxName);
    
    // Marcamos localmente que el registro está pendiente de subirse
    orderData['isSynced'] = false;
    
    // Guardamos en el teléfono instantáneamente
    await box.put(orderId, json.encode(orderData));

    // Intentamos enviar a Firebase si hay señal en este segundo
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.isNotEmpty && connectivityResult.first != ConnectivityResult.none) {
      try {
        // Removemos el flag local antes de enviar a la nube para mantenerla limpia
        final cloudData = Map<String, dynamic>.from(orderData)..remove('isSynced');
        await _firestore.collection('orders').doc(orderId).set(cloudData);
        
        // Éxito: Actualizamos el estado local a sincronizado
        orderData['isSynced'] = true;
        await box.put(orderId, json.encode(orderData));
        print("Venta sincronizada inmediatamente con la nube.");
      } catch (e) {
        print("Firebase no disponible temporalmente, se queda en cola offline: \$e");
      }
    }
  }

  /// Sincroniza en lote todas las ventas acumuladas sin internet
  Future<void> syncPendingOrders() async {
    final box = await Hive.openBox<String>(boxName);
    final keys = box.keys.toList();
    
    if (keys.isEmpty) return;

    final batch = _firestore.batch();
    List<String> syncedKeys = [];

    for (var key in keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        final Map<String, dynamic> orderData = json.decode(jsonStr);
        
        if (orderData['isSynced'] == false) {
          final docRef = _firestore.collection('orders').doc(key.toString());
          final cloudData = Map<String, dynamic>.from(orderData)..remove('isSynced');
          
          batch.set(docRef, cloudData);
          syncedKeys.add(key.toString());
        }
      }
    }

    if (syncedKeys.isEmpty) return;

    try {
      await batch.commit();
      
      // Actualizamos la base local marcando todo como sincronizado
      for (var key in syncedKeys) {
        final jsonStr = box.get(key);
        if (jsonStr != null) {
          final Map<String, dynamic> orderData = json.decode(jsonStr);
          orderData['isSynced'] = true;
          await box.put(key, json.encode(orderData));
        }
      }
      print("¡Sincronización masiva exitosa de \${syncedKeys.length} órdenes!");
    } catch (e) {
      print("Error al procesar el lote en segundo plano: \$e");
    }
  }
}