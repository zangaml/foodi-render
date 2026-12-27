import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'tracking_screen.dart';

/// Le succès n'est affiché que si le serveur renvoie SUCCEEDED.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen(this.orderId, {super.key});

  final int orderId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phone.text = AppScope.read(context).user!.phone;
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: Loader<(Order, List<Payment>)>(
        refreshOn: state.orderEvents,
        load: () async {
          final order = await state.api.order(widget.orderId);
          return (order, await state.api.payments(widget.orderId));
        },
        builder: (context, data, reload) {
          final (order, payments) = data;
          final pending = payments.where((p) => p.status == 'PENDING').firstOrNull;
          final paid = order.paymentStatus == 'SUCCEEDED';
          return ListView(padding: const EdgeInsets.all(24), children: [
            Text(money(order.totalAmount),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            if (paid)
              const Text('Paiement confirmé.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.success))
            else if (pending != null) ...[
              const Text('Paiement en attente de confirmation.', textAlign: TextAlign.center),
              if (pending.sandbox)
                const Text('MODE TEST : aucun argent réel.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.danger)),
              if (pending.instructions != null) SelectableText(pending.instructions!),
              if (pending.paymentUrl != null) SelectableText(pending.paymentUrl!),
              SelectableText('Référence : ${pending.reference}'),
              const SizedBox(height: 24),
              SubmitButton('Vérifier le paiement', () async {
                await state.api.verifyPayment(pending.reference);
                await reload();
              }),
            ] else if (order.needsPayment) ...[
              if (payments.isNotEmpty && payments.first.failureReason != null)
                Text(payments.first.failureReason!,
                    style: const TextStyle(color: AppColors.danger)),
              TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Numéro à débiter')),
              const SizedBox(height: 24),
              SubmitButton('Payer', () async {
                await state.api.pay(order.id, order.paymentMethod, _phone.text.trim());
                await reload();
              }),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                  builder: (_) => TrackingScreen(order.id))),
              child: const Text('Suivre la commande'),
            ),
          ]);
        },
      ),
    );
  }
}
