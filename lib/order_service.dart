import 'dart:convert';
import 'dart:io';
import 'order.dart';

class OrderService {
  final String filePath = 'order.json';

  List<Order> getAllOrders() {
    final file = File(filePath);
    if (!file.existsSync()) return [];

    final jsonString = file.readAsStringSync();
    final List data = jsonDecode(jsonString);

    return data.map((e) => Order.fromJson(e)).toList();
  }

  void addOrder(Order order) {
    final orders = getAllOrders();
    orders.add(order);

    File(filePath).writeAsStringSync(
      JsonEncoder.withIndent('  ')
          .convert(orders.map((o) => o.toJson()).toList()),
    );
  }

  List<Order> search(String keyword) {
    return getAllOrders()
        .where((o) =>
            o.itemName.toLowerCase().contains(keyword.toLowerCase()))
        .toList();
  }
}
