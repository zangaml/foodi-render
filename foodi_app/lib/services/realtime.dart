import 'dart:convert';

import 'package:stomp_dart_client/stomp_dart_client.dart';

/// Connexion STOMP : le client écoute seulement, le serveur refuse tout envoi.
class Realtime {
  StompClient? _client;

  void connect({
    required String baseUrl,
    required String token,
    required void Function() onConnected,
    required void Function(Map<String, dynamic>) onOrder,
    required void Function(Map<String, dynamic>) onTracking,
    required void Function() onNotification,
  }) {
    disconnect();
    final auth = {'Authorization': 'Bearer $token'};
    late final StompClient client;
    client = StompClient(
      config: StompConfig(
        url: '${baseUrl.replaceFirst('http', 'ws')}/ws',
        stompConnectHeaders: auth,
        reconnectDelay: const Duration(seconds: 5),
        onConnect: (_) {
          client.subscribe(
            destination: '/user/queue/orders',
            callback: (f) => onOrder(jsonDecode(f.body!) as Map<String, dynamic>),
          );
          client.subscribe(
            destination: '/user/queue/tracking',
            callback: (f) => onTracking(jsonDecode(f.body!) as Map<String, dynamic>),
          );
          client.subscribe(
            destination: '/user/queue/notifications',
            callback: (_) => onNotification(),
          );
          // Les messages manqués ne sont pas rejoués : on recharge via REST.
          onConnected();
        },
      ),
    );
    _client = client..activate();
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
  }
}
