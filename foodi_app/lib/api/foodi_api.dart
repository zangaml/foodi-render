import '../models/models.dart';
import 'api_client.dart';

/// Toutes les routes utilisées par l'application (voir docs/API.md du backend).
class FoodiApi {
  FoodiApi(this.client);

  final ApiClient client;
  static const _v1 = '/api/v1';

  List<T> _many<T>(dynamic data, T Function(Json) parse) =>
      (data as List).cast<Json>().map(parse).toList();

  Future<dynamic> _get(String path, [Map<String, dynamic>? query]) =>
      client.send('GET', '$_v1$path', query: query);
  Future<dynamic> _post(String path, [Object? body, Map<String, String>? headers]) =>
      client.send('POST', '$_v1$path', body: body, headers: headers);
  Future<dynamic> _patch(String path, [Object? body]) =>
      client.send('PATCH', '$_v1$path', body: body);

  // Compte
  Future<(String, User)> login(String identifier, String password) async =>
      _session(await _post('/auth/login', {'identifier': identifier, 'password': password}));

  Future<(String, User)> register(
          String fullName, String phone, String email, String password) async =>
      _session(await _post('/auth/register',
          {'fullName': fullName, 'phone': phone, 'email': email, 'password': password}));

  (String, User) _session(dynamic data) =>
      (data['token'] as String, User.fromJson(data as Json));

  Future<User> me() async => User.fromJson(await _get('/auth/me'));
  Future<User> updateMe(Json changes) async =>
      User.fromJson(await client.send('PUT', '$_v1/auth/me', body: changes));
  Future<String> changePassword(String current, String next) async => (await _patch(
      '/auth/me/password', {'currentPassword': current, 'newPassword': next}))['token'] as String;
  Future<void> logout() => _post('/auth/logout');
  Future<void> forgotPassword(String identifier) =>
      _post('/auth/forgot-password', {'identifier': identifier});
  Future<void> resetPassword(String identifier, String code, String password) => _post(
      '/auth/reset-password',
      {'identifier': identifier, 'code': code, 'newPassword': password});

  // Restaurants
  Future<List<Restaurant>> restaurants({String? q, String? category, int page = 0}) async {
    final filtered = (q?.isNotEmpty ?? false) || category != null;
    return _many(
        await _get(filtered ? '/restaurants/search' : '/restaurants', {
          if (q?.isNotEmpty ?? false) 'q': q,
          if (category != null) 'category': category,
          'page': page,
          'size': 20,
        }),
        Restaurant.fromJson);
  }

  Future<List<String>> restaurantTypes() async =>
      (await _get('/restaurants/types') as List).cast<String>();
  Future<Restaurant> restaurant(int id) async =>
      Restaurant.fromJson(await _get('/restaurants/$id'));
  Future<List<MenuItem>> menu(int id) async =>
      _many(await _get('/restaurants/$id/menu', {'size': 100}), MenuItem.fromJson);
  Future<List<MenuItem>> searchDishes(String q) async =>
      _many(await _get('/menu-items/search', {'q': q, 'size': 40}), MenuItem.fromJson);

  // Panier
  Future<Cart> cart() async => Cart.fromJson(await _get('/cart'));
  Future<Cart> addToCart(int menuItemId, int quantity) async => Cart.fromJson(
      await _post('/cart/items', {'menuItemId': menuItemId, 'quantity': quantity}));
  Future<Cart> setQuantity(int lineId, int quantity) async =>
      Cart.fromJson(await _patch('/cart/items/$lineId', {'quantity': quantity}));
  Future<Cart> removeLine(int lineId) async =>
      Cart.fromJson(await client.send('DELETE', '$_v1/cart/items/$lineId'));
  Future<void> clearCart() => client.send('DELETE', '$_v1/cart');

  // Commandes
  Future<Order> checkout(Json body, String idempotencyKey) async => Order.fromJson(
      await _post('/orders/checkout', body, {'Idempotency-Key': idempotencyKey}));
  Future<List<Order>> orders({int page = 0}) async =>
      _many(await _get('/orders', {'page': page, 'size': 100}), Order.fromJson);
  Future<Order> order(int id) async => Order.fromJson(await _get('/orders/$id'));
  Future<Tracking> tracking(int id) async =>
      Tracking.fromJson(await _get('/orders/$id/tracking'));
  Future<void> cancelOrder(int id) => _patch('/orders/$id/cancel');

  // Paiements
  Future<List<PaymentOption>> paymentMethods() async =>
      _many(await _get('/payments/methods'), PaymentOption.fromJson);
  Future<Payment> pay(int orderId, String method, String phone) async => Payment.fromJson(
      await _post('/orders/$orderId/payments', {'method': method, 'payerPhone': phone}));
  Future<List<Payment>> payments(int orderId) async =>
      _many(await _get('/orders/$orderId/payments'), Payment.fromJson);
  Future<Payment> verifyPayment(String reference) async =>
      Payment.fromJson(await _post('/payments/$reference/verify'));

  // Notifications
  Future<List<AppNotification>> notifications() async =>
      _many(await _get('/notifications', {'size': 50}), AppNotification.fromJson);
  Future<int> unreadCount() async =>
      ((await _get('/notifications/unread-count'))['count'] as num).toInt();
  Future<void> markAllRead() => _patch('/notifications/read-all');
}
