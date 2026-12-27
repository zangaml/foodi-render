typedef Json = Map<String, dynamic>;

int _int(dynamic v) => v is num ? v.toInt() : 0;
double? _double(dynamic v) => v is num ? v.toDouble() : null;
DateTime? _date(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
List<Json> _list(dynamic v) => v is List ? v.cast<Json>() : const [];

class User {
  User.fromJson(Json j)
      : id = _int(j['id']),
        fullName = j['fullName'] ?? '',
        email = j['email'] ?? '',
        phone = j['phone'] ?? '',
        role = j['role'] ?? 'CLIENT';

  final int id;
  final String fullName, email, phone, role;
}

class Restaurant {
  Restaurant.fromJson(Json j)
      : id = _int(j['id']),
        name = j['name'] ?? '',
        description = j['description'] ?? '',
        category = j['category'] ?? '',
        city = j['city'] ?? '',
        address = j['address'] ?? '',
        imageUrl = j['imageUrl'],
        open = j['open'] as bool?;

  final int id;
  final String name, description, category, city, address;
  final String? imageUrl;
  final bool? open;
}

class MenuItem {
  MenuItem.fromJson(Json j)
      : id = _int(j['id']),
        name = j['name'] ?? '',
        description = j['description'] ?? '',
        price = _int(j['price']),
        imageUrl = j['imageUrl'],
        available = j['available'] ?? true,
        categoryId = _int(j['categoryId']),
        categoryName = j['categoryName'] ?? '',
        restaurantId = _int(j['restaurantId']),
        restaurantName = j['restaurantName'] ?? '';

  final int id, price, categoryId, restaurantId;
  final String name, description, categoryName, restaurantName;
  final String? imageUrl;
  final bool available;
}

class CartLine {
  CartLine.fromJson(Json j)
      : id = _int(j['id']),
        menuItemId = _int(j['menuItemId']),
        name = j['name'] ?? '',
        imageUrl = j['imageUrl'],
        unitPrice = _int(j['unitPrice']),
        quantity = _int(j['quantity']),
        subtotal = _int(j['subtotal']),
        available = j['available'] ?? true;

  final int id, menuItemId, unitPrice, quantity, subtotal;
  final String name;
  final String? imageUrl;
  final bool available;
}

class Cart {
  Cart.fromJson(Json j)
      : items = _list(j['items']).map(CartLine.fromJson).toList(),
        total = _int(j['total']),
        itemCount = _int(j['itemCount']),
        restaurantName = j['restaurantName'];

  Cart.empty()
      : items = const [],
        total = 0,
        itemCount = 0,
        restaurantName = null;

  final List<CartLine> items;
  final int total, itemCount;
  final String? restaurantName;
}

class OrderLine {
  OrderLine.fromJson(Json j)
      : name = j['name'] ?? '',
        quantity = _int(j['quantity']),
        subtotal = _int(j['subtotal']);

  final String name;
  final int quantity, subtotal;
}

class Order {
  Order.fromJson(Json j)
      : id = _int(j['id']),
        restaurantId = _int(j['restaurantId']),
        restaurantName = j['restaurantName'] ?? '',
        items = _list(j['items']).map(OrderLine.fromJson).toList(),
        deliveryFee = _int(j['deliveryFee']),
        totalAmount = _int(j['totalAmount']),
        status = j['status'] ?? 'PENDING',
        deliveryAddress = j['deliveryAddress'],
        deliveryPhone = j['deliveryPhone'] ?? '',
        deliveryMode = j['deliveryMode'] ?? 'DELIVERY',
        paymentMethod = j['paymentMethod'] ?? 'CASH_ON_DELIVERY',
        paymentStatus = j['paymentStatus'] ?? 'UNPAID',
        confirmationCode = j['confirmationCode']?.toString(),
        createdAt = _date(j['createdAt']);

  final int id, restaurantId, deliveryFee, totalAmount;
  final String restaurantName, status, deliveryPhone, deliveryMode, paymentMethod, paymentStatus;
  final String? deliveryAddress, confirmationCode;
  final List<OrderLine> items;
  final DateTime? createdAt;

  bool get isDone => status == 'DELIVERED' || status == 'CANCELLED';
  bool get needsPayment =>
      paymentMethod != 'CASH_ON_DELIVERY' && paymentStatus != 'SUCCEEDED' && !isDone;
}

class Tracking {
  Tracking.fromJson(Json j)
      : status = j['status'] ?? 'PENDING',
        courierName = j['courier']?['fullName'],
        courierPhone = j['courier']?['phone'],
        latitude = _double(j['lastLocation']?['latitude']),
        longitude = _double(j['lastLocation']?['longitude']),
        recordedAt = _date(j['lastLocation']?['recordedAt']);

  final String status;
  final String? courierName, courierPhone;
  final double? latitude, longitude;
  final DateTime? recordedAt;
}

class PaymentOption {
  PaymentOption.fromJson(Json j)
      : method = j['method'] ?? '',
        label = j['label'] ?? '',
        available = j['available'] ?? false,
        sandbox = j['sandbox'] ?? false;

  final String method, label;
  final bool available, sandbox;
}

class Payment {
  Payment.fromJson(Json j)
      : reference = j['reference'] ?? '',
        status = j['status'] ?? 'PENDING',
        sandbox = j['sandbox'] ?? false,
        paymentUrl = j['paymentUrl'],
        instructions = j['instructions'],
        failureReason = j['failureReason'];

  final String reference, status;
  final bool sandbox;
  final String? paymentUrl, instructions, failureReason;
}

class AppNotification {
  AppNotification.fromJson(Json j)
      : id = _int(j['id']),
        title = j['title'] ?? '',
        message = j['message'] ?? '',
        orderId = j['orderId'] == null ? null : _int(j['orderId']),
        read = j['read'] ?? false,
        createdAt = _date(j['createdAt']);

  final int id;
  final String title, message;
  final int? orderId;
  final bool read;
  final DateTime? createdAt;
}

