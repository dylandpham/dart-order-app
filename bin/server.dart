import 'dart:io';
import 'dart:convert';
import '../lib/order_service.dart';
import '../lib/order.dart';

void main() async {
  final service = OrderService();

  final server = await HttpServer.bind('localhost', 8080);
  print('Server running at http://localhost:8080');

  await for (HttpRequest request in server) {
    if (request.method == 'GET') {
      handleGet(request, service);
    } else if (request.method == 'POST') {
      await handlePost(request, service);
    }
  }
}

// GET
void handleGet(HttpRequest request, OrderService service) {
  final keyword = request.uri.queryParameters['search'];

  final orders = keyword == null || keyword.isEmpty
      ? service.getAllOrders()
      : service.search(keyword);

  request.response
    ..headers.contentType = ContentType.html
    ..write(buildHtml(orders))
    ..close();
}

// POST 
Future<void> handlePost(
    HttpRequest request, OrderService service) async {
  final body = await utf8.decoder.bind(request).join();

  final data = Uri.splitQueryString(body);

  final order = Order(
    item: data['item']!,
    itemName: data['itemName']!,
    price: double.parse(data['price']!),
    currency: data['currency']!,
    quantity: int.parse(data['quantity']!),
  );

  service.addOrder(order);

  request.response
    ..statusCode = HttpStatus.found
    ..headers.set('Location', '/')
    ..close();
}

// HTML 
String buildHtml(List<Order> orders) {
  return '''
<!DOCTYPE html>
<html>
<head>
  <title>Order Management</title>
  <style>
    body {
      font-family: Arial, Helvetica, sans-serif;
      background: #f4f6f8;
      padding: 30px;
    }

    .container {
      max-width: 900px;
      margin: auto;
      background: #fff;
      padding: 25px;
      border-radius: 10px;
      box-shadow: 0 5px 20px rgba(0,0,0,0.1);
    }

    h2, h3 {
      color: #333;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 15px;
    }

    th {
      background: #4f46e5;
      color: white;
      padding: 10px;
    }

    td {
      padding: 10px;
      text-align: center;
      border-bottom: 1px solid #ddd;
    }

    tr:hover {
      background: #f1f1f1;
    }

    .search-box {
      margin-bottom: 15px;
    }

    input {
      padding: 8px;
      margin: 5px 0;
      width: 100%;
      border-radius: 5px;
      border: 1px solid #ccc;
    }

    button {
      background: #4f46e5;
      color: white;
      border: none;
      padding: 10px 15px;
      border-radius: 5px;
      cursor: pointer;
    }

    button:hover {
      background: #4338ca;
    }

    .form-group {
      margin-bottom: 10px;
    }
  </style>
</head>

<body>
  <div class="container">
    <h2>📦 Order Management</h2>

    <!-- SEARCH -->
    <form method="get" class="search-box">
      <input name="search" placeholder="🔍 Search Item Name">
    </form>

    <!-- TABLE -->
    <table>
      <tr>
        <th>Item</th>
        <th>Item Name</th>
        <th>Price</th>
        <th>Currency</th>
        <th>Quantity</th>
      </tr>

      ${orders.map((o) => '''
      <tr>
        <td>${o.item}</td>
        <td>${o.itemName}</td>
        <td>\$${o.price}</td>
        <td>${o.currency}</td>
        <td>${o.quantity}</td>
      </tr>
      ''').join()}
    </table>

    <hr>

    <h3>➕ Add New Order</h3>

    <form method="post">
      <div class="form-group">
        <input name="item" placeholder="Item Code" required>
      </div>
      <div class="form-group">
        <input name="itemName" placeholder="Item Name" required>
      </div>
      <div class="form-group">
        <input name="price" placeholder="Price" required>
      </div>
      <div class="form-group">
        <input name="currency" placeholder="Currency (USD)" required>
      </div>
      <div class="form-group">
        <input name="quantity" placeholder="Quantity" required>
      </div>
      <button type="submit">Add Order</button>
    </form>
  </div>
</body>
</html>
''';
}

