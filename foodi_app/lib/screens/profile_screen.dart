import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'account_screen.dart';
import 'addresses_screen.dart';
import 'orders_screen.dart';

/// Maquette « Pages10 » : avatar, nom, email et raccourcis.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Widget _row(String asset, IconData icon, String label, VoidCallback onTap) => ListTile(
        minTileHeight: 72,
        leading: FigmaAsset(asset, icon: icon, size: 48),
        title: Text(label, style: const TextStyle(fontSize: 20)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user!;
    return Scaffold(
      appBar: AppBar(actions: [
        IconButton(
          tooltip: 'Mon compte',
          onPressed: () => _push(context, const AccountScreen()),
          icon: const FigmaAsset('icon_reglages', icon: Icons.settings, size: 40),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Center(child: FigmaAsset('avatar', icon: Icons.account_circle, size: 168)),
        const SizedBox(height: 16),
        Text(user.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
        Text(user.email,
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 40),
        _row('icon_commandes', Icons.receipt_long, 'Commandes',
            () => _push(context, const OrdersScreen())),
        _row('icon_adresses', Icons.location_on_outlined, 'Adresses',
            () => _push(context, const AddressesScreen())),
        _row(
            'icon_apropos',
            Icons.info_outline,
            'À propos',
            () => showAboutDialog(
                context: context,
                applicationName: 'FOODI',
                applicationVersion: '1.0.0',
                children: const [Text('Commande et livraison de repas.')])),
        const SizedBox(height: 24),
        TextButton(
          onPressed: AppScope.read(context).logout,
          child: const Text('Se déconnecter'),
        ),
      ]),
    );
  }
}
