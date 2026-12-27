import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/foodi_api.dart';
import '../config.dart';
import '../models/models.dart';
import '../services/local_store.dart';
import '../services/realtime.dart';

class AppState extends ChangeNotifier {
  AppState() {
    client.onSessionExpired = () => _clearSession(expired: true);
  }

  final client = ApiClient(kDefaultBaseUrl);
  late final api = FoodiApi(client);
  final store = LocalStore();
  final _realtime = Realtime();

  final _orderEvents = StreamController<int>.broadcast();
  final _trackingEvents = StreamController<int>.broadcast();

  /// Identifiant de la commande modifiée (0 = tout recharger).
  Stream<int> get orderEvents => _orderEvents.stream;
  Stream<int> get trackingEvents => _trackingEvents.stream;

  User? user;
  Cart cart = Cart.empty();
  int unread = 0;
  bool starting = true;
  String? startupError;
  bool sessionExpired = false;

  Future<void> start() async {
    starting = true;
    startupError = null;
    notifyListeners();
    try {
      client.baseUrl = await store.baseUrl() ?? kDefaultBaseUrl;
      client.token = await store.token();
      if (client.token != null) {
        user = await api.me();
        _afterLogin();
      }
    } on ApiException catch (e) {
      // 401 : déjà traité. Sinon on garde le jeton et on propose de réessayer.
      if (e.status != 401) startupError = e.message;
    } catch (_) {
      await _clearSession();
    }
    starting = false;
    notifyListeners();
  }

  Future<void> login(String identifier, String password) async =>
      _open(await api.login(identifier, password));

  Future<void> register(String name, String phone, String email, String password) async =>
      _open(await api.register(name, phone, email, password));

  Future<void> _open((String, User) session) async {
    client.token = session.$1;
    user = session.$2;
    sessionExpired = false;
    await store.saveToken(session.$1);
    _afterLogin();
    notifyListeners();
  }

  void _afterLogin() {
    _connectRealtime();
    refreshCart().ignore();
    refreshUnread().ignore();
  }

  void _connectRealtime() {
    _realtime.connect(
      baseUrl: client.baseUrl,
      token: client.token!,
      onConnected: () {
        _orderEvents.add(0);
        refreshUnread().ignore();
      },
      onOrder: (e) => _orderEvents.add((e['orderId'] as num).toInt()),
      onTracking: (e) => _trackingEvents.add((e['orderId'] as num).toInt()),
      onNotification: () => refreshUnread().ignore(),
    );
  }

  Future<void> changePassword(String current, String next) async {
    final token = await api.changePassword(current, next);
    client.token = token;
    await store.saveToken(token);
    _connectRealtime();
  }

  Future<void> updateProfile(Json changes) async {
    user = await api.updateMe(changes);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } on ApiException {
      // Hors ligne : la session locale est tout de même effacée.
    }
    await _clearSession();
  }

  Future<void> _clearSession({bool expired = false}) async {
    _realtime.disconnect();
    client.token = null;
    user = null;
    cart = Cart.empty();
    unread = 0;
    sessionExpired = expired;
    notifyListeners();
    await store.saveToken(null);
  }

  Future<void> setBaseUrl(String url) async {
    client.baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    await store.saveBaseUrl(client.baseUrl);
    if (client.token != null) _connectRealtime();
    notifyListeners();
  }

  Future<void> refreshCart() async => setCart(await api.cart());

  void setCart(Cart value) {
    cart = value;
    notifyListeners();
  }

  Future<void> refreshUnread() async {
    unread = await api.unreadCount();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Sans abonnement : utilisable dans initState et les callbacks.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
