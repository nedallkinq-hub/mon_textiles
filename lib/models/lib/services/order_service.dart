import 'package:firebase_database/firebase_database.dart';
import '../models/order_model.dart';

class OrderService {
  static const String databaseUrl =
      'https://erification-default-rtdb.firebaseio.com';

  final DatabaseReference _ordersRef = FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL: databaseUrl,
  ).ref('orders');

  Future<String> submitOrder(TextileOrder order) async {
    final newOrderRef = _ordersRef.push();
    final payload = order.toMap()
      ..['createdAt'] = ServerValue.timestamp
      ..['status'] = 'new';
    await newOrderRef.set(payload);
    return newOrderRef.key ?? '';
  }

  Stream<List<TextileOrder>> watchOrders() {
    return _ordersRef.orderByChild('createdAt').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <TextileOrder>[];

      final list = <TextileOrder>[];
      value.forEach((key, raw) {
        if (raw is Map) {
          list.add(TextileOrder.fromMap(key.toString(), raw));
        }
      });

      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _ordersRef.child(orderId).update({'status': status});
  }
}
