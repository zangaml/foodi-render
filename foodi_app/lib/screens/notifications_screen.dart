import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'tracking_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Loader<List<AppNotification>>(
        refreshOn: state.orderEvents,
        load: () async {
          final list = await state.api.notifications();
          await state.api.markAllRead();
          await state.refreshUnread();
          return list;
        },
        builder: (context, list, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (list.isEmpty) const Message('Aucune notification.'),
            for (final n in list)
              ListTile(
                title: Text(n.title,
                    style: TextStyle(fontWeight: n.read ? FontWeight.w400 : FontWeight.w700)),
                subtitle: Text(n.message),
                onTap: n.orderId == null
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => TrackingScreen(n.orderId!))),
              ),
          ],
        ),
      ),
    );
  }
}
