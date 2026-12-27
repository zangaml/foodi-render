import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'orders_screen.dart';
import 'payment_screen.dart';

/// Maquette « Page 8 » : suivi sur fond de Bamako, chronologie et livreur.
/// Aucune durée d'arrivée n'est affichée : l'API n'en calcule pas.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen(this.orderId, {super.key});

  final int orderId;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<int>>[];
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    for (final events in [state.orderEvents, state.trackingEvents]) {
      _subscriptions.add(events.listen((id) {
        if (id == 0 || id == widget.orderId) _changes.add(null);
      }));
    }
    // Filet de sécurité si la connexion temps réel est coupée.
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _changes.add(null));
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _poll?.cancel();
    _changes.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).api;
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi de votre commande')),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bamako_nuit.png'),
            fit: BoxFit.cover,
            onError: _ignoreMissingImage,
          ),
        ),
        child: Loader<(Order, Tracking)>(
          refreshOn: _changes.stream,
          load: () async {
            final order = await api.order(widget.orderId);
            return (order, await api.tracking(widget.orderId));
          },
          builder: (context, data, reload) => _body(context, data.$1, data.$2, reload),
        ),
      ),
    );
  }

  Widget _body(
      BuildContext context, Order order, Tracking tracking, Future<void> Function() reload) {
    const ranks = {
      'PENDING': -1,
      'CONFIRMED': 0,
      'PREPARING': 1,
      'READY': 1,
      'PICKED_UP': 2,
      'OUT_FOR_DELIVERY': 2,
      'DELIVERED': 3,
    };
    final rank = ranks[tracking.status] ?? -1;
    final pickup = order.deliveryMode == 'PICKUP';
    final steps = [
      ('Commande confirmée', 'step_confirmee', Icons.check),
      ('Préparation', 'step_preparation', Icons.restaurant),
      if (!pickup) ('Livraison en cours', 'step_livraison', Icons.delivery_dining),
      (pickup ? 'Retirée' : 'Livrée', 'step_livree', Icons.home),
    ];
    Widget panel(List<Widget> children) => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        );
    return ListView(
      padding: const EdgeInsets.all(24),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        panel([
          Text('${orderCode(order.id)} · ${order.restaurantName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text(statusLabel(tracking.status)),
          if (tracking.status != 'CANCELLED')
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Row(children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        rank >= (pickup && i == 2 ? 3 : i) ? AppColors.primary : AppColors.surface,
                    child: FigmaAsset(steps[i].$2,
                        icon: steps[i].$3, size: 26, color: AppColors.text),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Text(steps[i].$1, style: const TextStyle(fontSize: 17))),
                ]),
              ),
        ]),
        if (tracking.courierName != null)
          panel([
            Text('Votre livreur : ${tracking.courierName}'),
            SelectableText(tracking.courierPhone ?? ''),
            if (tracking.latitude != null)
              Text('Dernière position : ${tracking.latitude!.toStringAsFixed(5)}, '
                  '${tracking.longitude!.toStringAsFixed(5)}'
                  '${tracking.recordedAt == null ? '' : ' à ${TimeOfDay.fromDateTime(tracking.recordedAt!).format(context)}'}'),
          ]),
        panel([
          for (final line in order.items) Text('${line.quantity} × ${line.name}'),
          Text('Total : ${money(order.totalAmount)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          if (order.confirmationCode != null && !order.isDone)
            Text('Code à donner au livreur : ${order.confirmationCode}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
        if (order.needsPayment)
          FilledButton(
            onPressed: () async {
              await Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => PaymentScreen(order.id)));
              await reload();
            },
            child: const Text('Payer'),
          ),
        if (order.status == 'PENDING')
          TextButton(
            onPressed: () async {
              try {
                await AppScope.read(context).api.cancelOrder(order.id);
              } catch (e) {
                if (context.mounted) toast(context, e);
              }
              await reload();
            },
            child: const Text('Annuler la commande'),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const OrdersScreen())),
          child: const Text('Mes commandes'),
        ),
      ],
    );
  }
}

void _ignoreMissingImage(Object error, StackTrace? stack) {}
